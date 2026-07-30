import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/household/domain/child_profile_fields.dart';
import 'package:family_mobile/features/household/parent_home/domain/parent_home.dart';

final class CoreApiParentHomeGateway implements ParentHomeGateway {
  CoreApiParentHomeGateway({
    required ApApiClient client,
    DateTime Function()? clock,
  }) : _client = client,
       _clock = clock ?? _utcNow;

  final ApApiClient _client;
  final DateTime Function() _clock;

  @override
  Future<ParentHomeGatewayResult> load(ParentHomeRequest request) async {
    final _ResponseResult accountResult = await _get('/v1/me', request);
    if (accountResult.failure case final ParentHomeGatewayFailed failure) {
      return failure;
    }
    final _AdultProjection? account = _adult(accountResult.response!.body);
    if (account == null || account.status != 'ACTIVE') {
      return _failure(
        request,
        ParentHomeFailureReason.malformedProjection,
        ApErrorCode.unknown,
        'parent-home-account-projection-invalid',
      );
    }

    final _ResponseResult familiesResult = await _get(
      '/v1/me/families',
      request,
    );
    if (familiesResult.failure case final ParentHomeGatewayFailed failure) {
      return failure;
    }
    final List<_FamilyProjection>? families = _families(
      familiesResult.response!.body,
    );
    if (families == null) {
      return _failure(
        request,
        ParentHomeFailureReason.malformedProjection,
        ApErrorCode.unknown,
        'parent-home-family-projection-invalid',
      );
    }
    if (families.isEmpty) {
      return _failure(
        request,
        ParentHomeFailureReason.noHousehold,
        ApErrorCode.validation,
        'parent-home-household-missing',
      );
    }
    final _FamilyProjection? family = _selectFamily(
      families,
      request.preferredFamilyId,
    );
    if (family == null) {
      return _failure(
        request,
        ParentHomeFailureReason.familySelectionRequired,
        ApErrorCode.validation,
        'parent-home-family-selection-required',
      );
    }

    final _ResponseResult directoryResult = await _get(
      '/v1/families/${family.familyId}/directory',
      request,
    );
    if (directoryResult.failure case final ParentHomeGatewayFailed failure) {
      return failure;
    }
    final _DirectoryProjection? directory = _directory(
      directoryResult.response!.body,
      family.familyId,
    );
    if (directory == null) {
      return _failure(
        request,
        ParentHomeFailureReason.malformedProjection,
        ApErrorCode.unknown,
        'parent-home-directory-projection-invalid',
      );
    }

    final _ResponseResult childrenResult = await _get(
      '/v1/families/${family.familyId}/child-profiles',
      request,
    );
    if (childrenResult.failure case final ParentHomeGatewayFailed failure) {
      return failure;
    }
    final List<ParentHomeChildSummary>? children = _children(
      childrenResult.response!.body,
      family.familyId,
    );
    if (children == null) {
      return _failure(
        request,
        ParentHomeFailureReason.malformedProjection,
        ApErrorCode.unknown,
        'parent-home-child-projection-invalid',
      );
    }

    return ParentHomeGatewaySucceeded(
      ParentHomeSnapshot(
        accountId: account.accountId,
        familyId: family.familyId,
        familyDisplayName: family.displayName,
        role: family.role,
        memberCount: directory.memberCount,
        pendingInvitationCount: directory.pendingInvitationCount,
        children: List<ParentHomeChildSummary>.unmodifiable(children),
        canInvite: directory.canInvite,
        updatedAtUtc: _clock().toUtc(),
      ),
    );
  }

  Future<_ResponseResult> _get(String path, ParentHomeRequest request) async {
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.get,
        path: path,
        correlationId: request.correlationId,
      ),
    );
    return switch (result) {
      ApSuccess<ApApiResponse<Object?>>(:final value)
          when value.statusCode == 200 =>
        _ResponseResult(response: value),
      ApSuccess<ApApiResponse<Object?>>(:final value) => _ResponseResult(
        failure: _httpFailure(request, value),
      ),
      ApFailed<ApApiResponse<Object?>>(:final failure) => _ResponseResult(
        failure: _clientFailure(request, failure),
      ),
    };
  }

  ParentHomeGatewayFailed _httpFailure(
    ParentHomeRequest request,
    ApApiResponse<Object?> response,
  ) {
    final Object? rawErrorCode = _objectMap(response.body)?['code'];
    final String? errorCode = rawErrorCode is String ? rawErrorCode : null;
    if (response.statusCode == 401) {
      return _failure(
        request,
        ParentHomeFailureReason.sessionExpired,
        ApErrorCode.authorization,
        errorCode ?? 'parent-home-session-expired',
      );
    }
    if (response.statusCode == 403) {
      return _failure(
        request,
        ParentHomeFailureReason.accessDenied,
        ApErrorCode.authorization,
        errorCode ?? 'parent-home-access-denied',
      );
    }
    if (response.statusCode == 408 ||
        response.statusCode == 425 ||
        response.statusCode == 502 ||
        response.statusCode == 504) {
      return _failure(
        request,
        ParentHomeFailureReason.timeout,
        ApErrorCode.timeout,
        errorCode ?? 'parent-home-timeout',
        retryable: true,
      );
    }
    if (response.statusCode >= 500) {
      return _failure(
        request,
        ParentHomeFailureReason.unavailable,
        ApErrorCode.unavailable,
        errorCode ?? 'parent-home-unavailable',
        retryable: true,
      );
    }
    return _failure(
      request,
      ParentHomeFailureReason.unknown,
      ApErrorCode.unknown,
      errorCode ?? 'parent-home-rejected',
    );
  }

  ParentHomeGatewayFailed _clientFailure(
    ParentHomeRequest request,
    ApFailure failure,
  ) => ParentHomeGatewayFailed(
    reason: switch (failure.code) {
      ApErrorCode.offline => ParentHomeFailureReason.offline,
      ApErrorCode.timeout => ParentHomeFailureReason.timeout,
      ApErrorCode.authorization => ParentHomeFailureReason.sessionExpired,
      ApErrorCode.unavailable => ParentHomeFailureReason.unavailable,
      ApErrorCode.conflict ||
      ApErrorCode.validation ||
      ApErrorCode.unknown => ParentHomeFailureReason.unknown,
    },
    failure: ApFailure(
      code: failure.code,
      message: failure.message,
      retryable: failure.retryable,
      correlationId: failure.correlationId ?? request.correlationId,
    ),
  );

  ParentHomeGatewayFailed _failure(
    ParentHomeRequest request,
    ParentHomeFailureReason reason,
    ApErrorCode code,
    String message, {
    bool retryable = false,
  }) => ParentHomeGatewayFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable: retryable,
      correlationId: request.correlationId,
    ),
  );

  static _AdultProjection? _adult(Object? value) {
    final Map<String, Object?>? body = _objectMap(value);
    final Object? accountId = body?['account_id'];
    final Object? status = body?['status'];
    if (accountId is! String ||
        !_uuidPattern.hasMatch(accountId) ||
        status is! String) {
      return null;
    }
    return _AdultProjection(accountId: accountId, status: status);
  }

  static List<_FamilyProjection>? _families(Object? value) {
    if (value is! List || value.length > 5) {
      return null;
    }
    final List<_FamilyProjection> families = <_FamilyProjection>[];
    for (final Object? item in value) {
      final Map<String, Object?>? row = _objectMap(item);
      final Object? familyId = row?['family_id'];
      final Object? displayName = row?['display_name'];
      final ParentHomeRole? role = ParentHomeRole.fromContractValue(
        row?['role'],
      );
      final Object? version = row?['version'];
      final Object? authorizationVersion = row?['authorization_version'];
      if (familyId is! String ||
          !_uuidPattern.hasMatch(familyId) ||
          (displayName != null &&
              (displayName is! String || displayName.length > 120)) ||
          role == null ||
          version is! int ||
          version < 1 ||
          authorizationVersion is! int ||
          authorizationVersion < 1) {
        return null;
      }
      families.add(
        _FamilyProjection(
          familyId: familyId,
          displayName: displayName as String?,
          role: role,
        ),
      );
    }
    if (families
            .map((_FamilyProjection item) => item.familyId)
            .toSet()
            .length !=
        families.length) {
      return null;
    }
    return families;
  }

  static _FamilyProjection? _selectFamily(
    List<_FamilyProjection> families,
    String? preferredFamilyId,
  ) {
    if (preferredFamilyId != null) {
      for (final _FamilyProjection family in families) {
        if (family.familyId == preferredFamilyId) {
          return family;
        }
      }
      return null;
    }
    return families.length == 1 ? families.single : null;
  }

  static _DirectoryProjection? _directory(Object? value, String familyId) {
    final Map<String, Object?>? body = _objectMap(value);
    final Object? members = body?['members'];
    final Object? invitations = body?['pending_invitations'];
    final Object? canInvite = body?['can_invite'];
    if (body?['family_id'] != familyId ||
        members is! List ||
        members.isEmpty ||
        invitations is! List ||
        canInvite is! bool) {
      return null;
    }
    return _DirectoryProjection(
      memberCount: members.length,
      pendingInvitationCount: invitations.length,
      canInvite: canInvite,
    );
  }

  static List<ParentHomeChildSummary>? _children(
    Object? value,
    String familyId,
  ) {
    if (value is! List) {
      return null;
    }
    final List<ParentHomeChildSummary> children = <ParentHomeChildSummary>[];
    for (final Object? item in value) {
      final Map<String, Object?>? row = _objectMap(item);
      final Object? childProfileId = row?['child_profile_id'];
      final Object? nickname = row?['nickname'];
      final ChildAgeBand? ageBand = ChildAgeBand.fromContractValue(
        row?['age_band'],
      );
      final ChildLanguageMode? languageMode =
          ChildLanguageMode.fromContractValue(row?['language_mode']);
      final Object? version = row?['version'];
      if (row?['family_id'] != familyId ||
          row?['status'] != 'ACTIVE' ||
          childProfileId is! String ||
          !_uuidPattern.hasMatch(childProfileId) ||
          (nickname != null && (nickname is! String || nickname.length > 80)) ||
          ageBand == null ||
          languageMode == null ||
          version is! int ||
          version < 1) {
        if (row?['status'] == 'ARCHIVED') {
          continue;
        }
        return null;
      }
      children.add(
        ParentHomeChildSummary(
          childProfileId: childProfileId,
          nickname: nickname as String?,
          ageBand: ageBand,
          languageMode: languageMode,
          version: version,
        ),
      );
    }
    if (children
            .map((ParentHomeChildSummary item) => item.childProfileId)
            .toSet()
            .length !=
        children.length) {
      return null;
    }
    return children;
  }

  static Map<String, Object?>? _objectMap(Object? value) {
    if (value is! Map) {
      return null;
    }
    return <String, Object?>{
      for (final MapEntry<Object?, Object?> entry in value.entries)
        if (entry.key case final String key) key: entry.value,
    };
  }

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-'
    r'[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  );

  static DateTime _utcNow() => DateTime.now().toUtc();
}

final class RuntimeConfiguredParentHomeGateway implements ParentHomeGateway {
  RuntimeConfiguredParentHomeGateway({
    required ApRuntimeConfigLoader configLoader,
    required ApBearerTokenProvider tokenProvider,
    ApRuntimeConfigValidator validator = const ApRuntimeConfigValidator(),
    ApRawHttpTransport Function()? transportFactory,
  }) : _configLoader = configLoader,
       _tokenProvider = tokenProvider,
       _validator = validator,
       _transportFactory = transportFactory ?? createApPlatformHttpTransport;

  final ApRuntimeConfigLoader _configLoader;
  final ApBearerTokenProvider _tokenProvider;
  final ApRuntimeConfigValidator _validator;
  final ApRawHttpTransport Function() _transportFactory;
  Future<CoreApiParentHomeGateway>? _gateway;

  @override
  Future<ParentHomeGatewayResult> load(ParentHomeRequest request) async {
    try {
      final CoreApiParentHomeGateway gateway = await (_gateway ??=
          _buildGateway());
      return await gateway.load(request);
    } on Object {
      _gateway = null;
      return ParentHomeGatewayFailed(
        reason: ParentHomeFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'parent-home-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }

  Future<CoreApiParentHomeGateway> _buildGateway() async {
    final ApRuntimeConfig config = await _configLoader.load();
    _validator.validate(config);
    return CoreApiParentHomeGateway(
      client: ApJsonApiClient(
        baseUrl: config.endpoint.apiBaseUrl,
        authInterceptor: ApBearerAuthInterceptor(_tokenProvider),
        transport: _transportFactory(),
      ),
    );
  }
}

final class SyntheticParentHomeGateway implements ParentHomeGateway {
  const SyntheticParentHomeGateway({
    this.latency = const Duration(milliseconds: 180),
  });

  final Duration latency;

  @override
  Future<ParentHomeGatewayResult> load(ParentHomeRequest request) async {
    await Future<void>.delayed(latency);
    return ParentHomeGatewaySucceeded(
      ParentHomeSnapshot(
        accountId: '73000000-0000-4000-8000-000000000037',
        familyId:
            request.preferredFamilyId ?? '71000000-0000-4000-8000-000000000037',
        familyDisplayName: 'Nhà Mây',
        role: ParentHomeRole.accountOwner,
        memberCount: 2,
        pendingInvitationCount: 1,
        children: const <ParentHomeChildSummary>[
          ParentHomeChildSummary(
            childProfileId: '76000000-0000-4000-8000-000000000010',
            nickname: 'Bé Mây',
            ageBand: ChildAgeBand.fortyEightToFiftyNineMonths,
            languageMode: ChildLanguageMode.vietnamese,
            version: 1,
          ),
        ],
        canInvite: true,
        updatedAtUtc: DateTime.utc(2027, 7, 20, 10, 30),
      ),
    );
  }
}

final class _ResponseResult {
  const _ResponseResult({this.response, this.failure});

  final ApApiResponse<Object?>? response;
  final ParentHomeGatewayFailed? failure;
}

final class _AdultProjection {
  const _AdultProjection({required this.accountId, required this.status});

  final String accountId;
  final String status;
}

final class _FamilyProjection {
  const _FamilyProjection({
    required this.familyId,
    required this.displayName,
    required this.role,
  });

  final String familyId;
  final String? displayName;
  final ParentHomeRole role;
}

final class _DirectoryProjection {
  const _DirectoryProjection({
    required this.memberCount,
    required this.pendingInvitationCount,
    required this.canInvite,
  });

  final int memberCount;
  final int pendingInvitationCount;
  final bool canInvite;
}
