import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/household/family_member_detail/domain/family_member_detail.dart';
import 'package:family_mobile/features/household/family_member_directory/domain/family_member_directory.dart';

final class CoreApiFamilyMemberDetailGateway
    implements FamilyMemberDetailGateway {
  const CoreApiFamilyMemberDetailGateway({required ApApiClient client})
    : _client = client;

  final ApApiClient _client;

  @override
  Future<FamilyMemberDetailLoadResult> load(
    FamilyMemberDetailLoadRequest request,
  ) async {
    if (!_validContext(request.context)) {
      return _loadFailure(
        request,
        FamilyMemberDetailFailureReason.malformedProjection,
        ApErrorCode.validation,
        'family-member-detail-context-invalid',
      );
    }
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.get,
        path: '/v1/families/${request.context.familyId}/members',
        correlationId: request.correlationId,
      ),
    );
    return switch (result) {
      ApSuccess<ApApiResponse<Object?>>(:final value) => _mapLoadResponse(
        request,
        value,
      ),
      ApFailed<ApApiResponse<Object?>>(:final failure) =>
        FamilyMemberDetailLoadFailed(
          reason: _clientReason(failure),
          failure: _withCorrelation(failure, request.correlationId),
        ),
    };
  }

  @override
  Future<FamilyMemberDetailUpdateResult> update(
    FamilyMemberDetailUpdateRequest request,
  ) async {
    if (!_validContext(request.context) ||
        request.expectedVersion < 1 ||
        request.role == FamilyMemberRole.accountOwner ||
        request.childProfileIds.toSet().length !=
            request.childProfileIds.length ||
        request.childProfileIds.any(
          (String value) => !_uuidPattern.hasMatch(value),
        )) {
      return _updateFailure(
        request,
        FamilyMemberDetailFailureReason.malformedProjection,
        ApErrorCode.validation,
        'family-member-detail-update-invalid',
      );
    }
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.patch,
        path:
            '/v1/families/${request.context.familyId}/members/'
            '${request.context.memberId}',
        correlationId: request.correlationId,
        idempotencyKey: request.idempotencyKey,
        body: <String, Object?>{
          'expected_version': request.expectedVersion,
          'role': _roleValue(request.role),
          'child_profile_ids': request.childProfileIds,
          if (request.context.stepUpIntentId case final String value)
            'step_up_intent_id': value,
        },
      ),
    );
    return switch (result) {
      ApSuccess<ApApiResponse<Object?>>(:final value) => _mapUpdateResponse(
        request,
        value,
      ),
      ApFailed<ApApiResponse<Object?>>(:final failure) =>
        FamilyMemberDetailUpdateFailed(
          reason: _clientReason(failure),
          failure: _withCorrelation(failure, request.correlationId),
        ),
    };
  }

  @override
  Future<FamilyMemberDetailRevokeResult> revoke(
    FamilyMemberDetailRevokeRequest request,
  ) async {
    if (!_validContext(request.context) ||
        request.expectedAuthorizationVersion < 1) {
      return _revokeFailure(
        request,
        FamilyMemberDetailFailureReason.malformedProjection,
        ApErrorCode.validation,
        'family-member-detail-revoke-invalid',
      );
    }
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.post,
        path:
            '/v1/families/${request.context.familyId}/members/'
            '${request.context.memberId}/revoke',
        correlationId: request.correlationId,
        idempotencyKey: request.idempotencyKey,
        body: <String, Object?>{
          'expected_authorization_version':
              request.expectedAuthorizationVersion,
          'reason_code': 'MEMBERSHIP_REVOKED',
          if (request.context.stepUpIntentId case final String value)
            'step_up_intent_id': value,
        },
      ),
    );
    return switch (result) {
      ApSuccess<ApApiResponse<Object?>>(:final value) => _mapRevokeResponse(
        request,
        value,
      ),
      ApFailed<ApApiResponse<Object?>>(:final failure) =>
        FamilyMemberDetailRevokeFailed(
          reason: _clientReason(failure),
          failure: _withCorrelation(failure, request.correlationId),
        ),
    };
  }

  FamilyMemberDetailLoadResult _mapLoadResponse(
    FamilyMemberDetailLoadRequest request,
    ApApiResponse<Object?> response,
  ) {
    if (response.statusCode == 200 && response.body is List) {
      final List<Map<String, Object?>> members = <Map<String, Object?>>[];
      for (final Object? row in response.body! as List) {
        final Map<String, Object?>? parsed = _strictObject(row, _memberFields);
        if (parsed == null) {
          return _loadFailure(
            request,
            FamilyMemberDetailFailureReason.malformedProjection,
            ApErrorCode.unknown,
            'family-member-detail-list-invalid',
          );
        }
        members.add(parsed);
      }
      Map<String, Object?>? actor;
      Map<String, Object?>? target;
      for (final Map<String, Object?> member in members) {
        if (member['account_id'] == request.context.currentAccountId) {
          actor = member;
        }
        if (member['member_id'] == request.context.memberId) {
          target = member;
        }
      }
      if (actor == null || target == null) {
        return _loadFailure(
          request,
          FamilyMemberDetailFailureReason.memberNotFound,
          ApErrorCode.authorization,
          'family-member-detail-unavailable',
        );
      }
      final FamilyMemberRole? actorRole = FamilyMemberRole.fromContractValue(
        actor['role'],
      );
      final FamilyMemberRole? targetRole = FamilyMemberRole.fromContractValue(
        target['role'],
      );
      final FamilyMemberDetailSnapshot? snapshot = _snapshot(
        target,
        request.context,
        canManage:
            actorRole == FamilyMemberRole.accountOwner &&
                targetRole != FamilyMemberRole.accountOwner ||
            actorRole == FamilyMemberRole.familyAdmin &&
                targetRole == FamilyMemberRole.caregiver,
      );
      if (snapshot != null) {
        return FamilyMemberDetailLoadSucceeded(snapshot);
      }
      return _loadFailure(
        request,
        FamilyMemberDetailFailureReason.malformedProjection,
        ApErrorCode.unknown,
        'family-member-detail-target-invalid',
      );
    }
    final _MemberMappedFailure mapped = _httpFailure(
      response.statusCode,
      _errorCode(response.body),
    );
    return _loadFailure(
      request,
      mapped.reason,
      mapped.code,
      _errorCode(response.body) ?? 'family-member-detail-load-rejected',
      retryable: mapped.retryable,
    );
  }

  FamilyMemberDetailUpdateResult _mapUpdateResponse(
    FamilyMemberDetailUpdateRequest request,
    ApApiResponse<Object?> response,
  ) {
    if (response.statusCode == 200) {
      final Map<String, Object?>? body = _strictObject(
        response.body,
        _memberFields,
      );
      final FamilyMemberDetailSnapshot? snapshot = body == null
          ? null
          : _snapshot(body, request.context, canManage: true);
      final List<String> requested = <String>[...request.childProfileIds]
        ..sort();
      final List<String>? returned = snapshot == null
          ? null
          : (<String>[...snapshot.childProfileIds]..sort());
      if (snapshot != null &&
          returned != null &&
          snapshot.role == request.role &&
          snapshot.version > request.expectedVersion &&
          _sameValues(requested, returned)) {
        return FamilyMemberDetailUpdateSucceeded(snapshot);
      }
      return _updateFailure(
        request,
        FamilyMemberDetailFailureReason.malformedProjection,
        ApErrorCode.unknown,
        'family-member-detail-update-response-invalid',
      );
    }
    final _MemberMappedFailure mapped = _httpFailure(
      response.statusCode,
      _errorCode(response.body),
    );
    return _updateFailure(
      request,
      mapped.reason,
      mapped.code,
      _errorCode(response.body) ?? 'family-member-detail-update-rejected',
      retryable: mapped.retryable,
    );
  }

  FamilyMemberDetailRevokeResult _mapRevokeResponse(
    FamilyMemberDetailRevokeRequest request,
    ApApiResponse<Object?> response,
  ) {
    if (response.statusCode == 200) {
      final Map<String, Object?>? body = _strictObject(
        response.body,
        _revokeFields,
      );
      final Object? resourceId = body?['resource_id'];
      final Object? version = body?['version'];
      final Object? authorizationVersion = body?['authorization_version'];
      if (resourceId == request.context.memberId &&
          version is int &&
          version >= 1 &&
          authorizationVersion is int &&
          authorizationVersion > request.expectedAuthorizationVersion) {
        return FamilyMemberDetailRevokeSucceeded(
          FamilyMemberDetailRevokeReceipt(
            memberId: resourceId! as String,
            version: version,
            authorizationVersion: authorizationVersion,
          ),
        );
      }
      return _revokeFailure(
        request,
        FamilyMemberDetailFailureReason.malformedProjection,
        ApErrorCode.unknown,
        'family-member-detail-revoke-response-invalid',
      );
    }
    final _MemberMappedFailure mapped = _httpFailure(
      response.statusCode,
      _errorCode(response.body),
    );
    return _revokeFailure(
      request,
      mapped.reason,
      mapped.code,
      _errorCode(response.body) ?? 'family-member-detail-revoke-rejected',
      retryable: mapped.retryable,
    );
  }

  static FamilyMemberDetailSnapshot? _snapshot(
    Map<String, Object?> body,
    FamilyMemberDetailContext context, {
    required bool canManage,
  }) {
    final Object? memberId = body['member_id'];
    final Object? familyId = body['family_id'];
    final Object? accountId = body['account_id'];
    final FamilyMemberRole? role = FamilyMemberRole.fromContractValue(
      body['role'],
    );
    final Object? status = body['status'];
    final Object? version = body['version'];
    final Object? authorizationVersion = body['authorization_version'];
    final Object? childIdsValue = body['child_profile_ids'];
    final List<String>? childIds = childIdsValue == null
        ? <String>[]
        : childIdsValue is List &&
              childIdsValue.every(
                (Object? value) =>
                    value is String && _uuidPattern.hasMatch(value),
              )
        ? childIdsValue.cast<String>()
        : null;
    if (memberId != context.memberId ||
        familyId != context.familyId ||
        accountId is! String ||
        !_uuidPattern.hasMatch(accountId) ||
        role == null ||
        status != 'ACTIVE' ||
        version is! int ||
        version < 1 ||
        authorizationVersion is! int ||
        authorizationVersion < 1 ||
        childIds == null ||
        childIds.toSet().length != childIds.length) {
      return null;
    }
    return FamilyMemberDetailSnapshot(
      familyId: familyId! as String,
      memberId: memberId! as String,
      accountId: accountId,
      role: role,
      childProfileIds: List<String>.unmodifiable(childIds),
      version: version,
      authorizationVersion: authorizationVersion,
      canManage:
          canManage &&
          role != FamilyMemberRole.accountOwner &&
          accountId != context.currentAccountId,
      isCurrentAccount: accountId == context.currentAccountId,
    );
  }

  static _MemberMappedFailure _httpFailure(int statusCode, String? errorCode) {
    if (errorCode == 'AUTH_RECENT_LOGIN_REQUIRED') {
      return const _MemberMappedFailure(
        FamilyMemberDetailFailureReason.recentAuthenticationRequired,
        ApErrorCode.authorization,
      );
    }
    if (statusCode == 401) {
      return const _MemberMappedFailure(
        FamilyMemberDetailFailureReason.sessionExpired,
        ApErrorCode.authorization,
      );
    }
    if (statusCode == 403 || errorCode == 'FAMILY_ACCESS_DENIED') {
      return const _MemberMappedFailure(
        FamilyMemberDetailFailureReason.accessDenied,
        ApErrorCode.authorization,
      );
    }
    if (errorCode == 'STALE_RESOURCE_VERSION') {
      return const _MemberMappedFailure(
        FamilyMemberDetailFailureReason.staleVersion,
        ApErrorCode.conflict,
        retryable: true,
      );
    }
    if (errorCode == 'FAMILY_LAST_OWNER_REQUIRED') {
      return const _MemberMappedFailure(
        FamilyMemberDetailFailureReason.lastOwnerRequired,
        ApErrorCode.conflict,
      );
    }
    if (errorCode == 'IDEMPOTENCY_KEY_REUSED') {
      return const _MemberMappedFailure(
        FamilyMemberDetailFailureReason.idempotencyConflict,
        ApErrorCode.conflict,
      );
    }
    if (errorCode == 'AUDIT_WRITE_FAILED') {
      return const _MemberMappedFailure(
        FamilyMemberDetailFailureReason.auditFailed,
        ApErrorCode.unavailable,
      );
    }
    if (statusCode == 408 ||
        statusCode == 425 ||
        statusCode == 502 ||
        statusCode == 504) {
      return const _MemberMappedFailure(
        FamilyMemberDetailFailureReason.timeout,
        ApErrorCode.timeout,
        retryable: true,
      );
    }
    if (statusCode >= 500) {
      return const _MemberMappedFailure(
        FamilyMemberDetailFailureReason.unavailable,
        ApErrorCode.unavailable,
        retryable: true,
      );
    }
    return const _MemberMappedFailure(
      FamilyMemberDetailFailureReason.unknown,
      ApErrorCode.unknown,
    );
  }

  static FamilyMemberDetailFailureReason _clientReason(ApFailure failure) =>
      switch (failure.code) {
        ApErrorCode.offline => FamilyMemberDetailFailureReason.offline,
        ApErrorCode.timeout => FamilyMemberDetailFailureReason.timeout,
        ApErrorCode.authorization =>
          FamilyMemberDetailFailureReason.sessionExpired,
        ApErrorCode.conflict => FamilyMemberDetailFailureReason.staleVersion,
        ApErrorCode.unavailable => FamilyMemberDetailFailureReason.unavailable,
        ApErrorCode.validation =>
          FamilyMemberDetailFailureReason.malformedProjection,
        ApErrorCode.unknown => FamilyMemberDetailFailureReason.unknown,
      };

  static String _roleValue(FamilyMemberRole role) => switch (role) {
    FamilyMemberRole.familyAdmin => 'FAMILY_ADMIN',
    FamilyMemberRole.caregiver => 'CAREGIVER',
    FamilyMemberRole.accountOwner => throw StateError('Owner is immutable'),
  };

  static bool _validContext(FamilyMemberDetailContext context) =>
      _uuidPattern.hasMatch(context.familyId) &&
      _uuidPattern.hasMatch(context.memberId) &&
      _uuidPattern.hasMatch(context.currentAccountId) &&
      (context.stepUpIntentId == null ||
          _uuidPattern.hasMatch(context.stepUpIntentId!));

  static bool _sameValues(List<String> left, List<String> right) {
    if (left.length != right.length) {
      return false;
    }
    for (var index = 0; index < left.length; index += 1) {
      if (left[index] != right[index]) {
        return false;
      }
    }
    return true;
  }

  static String? _errorCode(Object? value) {
    final Map<String, Object?>? body = _objectMap(value);
    return body?['code'] is String ? body!['code']! as String : null;
  }

  static Map<String, Object?>? _strictObject(
    Object? value,
    Set<String> allowed,
  ) {
    final Map<String, Object?>? body = _objectMap(value);
    if (body == null || body.keys.any((String key) => !allowed.contains(key))) {
      return null;
    }
    return body;
  }

  static Map<String, Object?>? _objectMap(Object? value) {
    if (value is! Map) {
      return null;
    }
    return <String, Object?>{
      for (final MapEntry<Object?, Object?> entry in value.entries)
        if (entry.key is String) entry.key as String: entry.value,
    };
  }

  static ApFailure _withCorrelation(
    ApFailure failure,
    ApCorrelationId correlationId,
  ) => ApFailure(
    code: failure.code,
    message: failure.message,
    retryable: failure.retryable,
    correlationId: failure.correlationId ?? correlationId,
  );

  static FamilyMemberDetailLoadFailed _loadFailure(
    FamilyMemberDetailLoadRequest request,
    FamilyMemberDetailFailureReason reason,
    ApErrorCode code,
    String message, {
    bool retryable = false,
  }) => FamilyMemberDetailLoadFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable: retryable,
      correlationId: request.correlationId,
    ),
  );

  static FamilyMemberDetailUpdateFailed _updateFailure(
    FamilyMemberDetailUpdateRequest request,
    FamilyMemberDetailFailureReason reason,
    ApErrorCode code,
    String message, {
    bool retryable = false,
  }) => FamilyMemberDetailUpdateFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable: retryable,
      correlationId: request.correlationId,
    ),
  );

  static FamilyMemberDetailRevokeFailed _revokeFailure(
    FamilyMemberDetailRevokeRequest request,
    FamilyMemberDetailFailureReason reason,
    ApErrorCode code,
    String message, {
    bool retryable = false,
  }) => FamilyMemberDetailRevokeFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable: retryable,
      correlationId: request.correlationId,
    ),
  );

  static const Set<String> _memberFields = <String>{
    'member_id',
    'family_id',
    'account_id',
    'role',
    'status',
    'child_profile_ids',
    'version',
    'authorization_version',
  };
  static const Set<String> _revokeFields = <String>{
    'resource_id',
    'version',
    'authorization_version',
  };
  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-'
    r'[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  );
}

final class RuntimeConfiguredFamilyMemberDetailGateway
    implements FamilyMemberDetailGateway {
  RuntimeConfiguredFamilyMemberDetailGateway({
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
  Future<CoreApiFamilyMemberDetailGateway>? _gateway;

  @override
  Future<FamilyMemberDetailLoadResult> load(
    FamilyMemberDetailLoadRequest request,
  ) async {
    try {
      return await (await (_gateway ??= _buildGateway())).load(request);
    } on Object {
      _gateway = null;
      return FamilyMemberDetailLoadFailed(
        reason: FamilyMemberDetailFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'family-member-detail-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }

  @override
  Future<FamilyMemberDetailUpdateResult> update(
    FamilyMemberDetailUpdateRequest request,
  ) async {
    try {
      return await (await (_gateway ??= _buildGateway())).update(request);
    } on Object {
      _gateway = null;
      return FamilyMemberDetailUpdateFailed(
        reason: FamilyMemberDetailFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'family-member-detail-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }

  @override
  Future<FamilyMemberDetailRevokeResult> revoke(
    FamilyMemberDetailRevokeRequest request,
  ) async {
    try {
      return await (await (_gateway ??= _buildGateway())).revoke(request);
    } on Object {
      _gateway = null;
      return FamilyMemberDetailRevokeFailed(
        reason: FamilyMemberDetailFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'family-member-detail-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }

  Future<CoreApiFamilyMemberDetailGateway> _buildGateway() async {
    final ApRuntimeConfig config = await _configLoader.load();
    _validator.validate(config);
    return CoreApiFamilyMemberDetailGateway(
      client: ApJsonApiClient(
        baseUrl: config.endpoint.apiBaseUrl,
        authInterceptor: ApBearerAuthInterceptor(_tokenProvider),
        transport: _transportFactory(),
      ),
    );
  }
}

final class SyntheticFamilyMemberDetailGateway
    implements FamilyMemberDetailGateway {
  const SyntheticFamilyMemberDetailGateway({
    this.latency = const Duration(milliseconds: 160),
  });

  final Duration latency;

  @override
  Future<FamilyMemberDetailLoadResult> load(
    FamilyMemberDetailLoadRequest request,
  ) async {
    await Future<void>.delayed(latency);
    return FamilyMemberDetailLoadSucceeded(
      FamilyMemberDetailSnapshot(
        familyId: request.context.familyId,
        memberId: request.context.memberId,
        accountId: '73000000-0000-4000-8000-000000000038',
        role: FamilyMemberRole.caregiver,
        childProfileIds: const <String>['71000000-0000-4000-8000-000000000040'],
        version: 3,
        authorizationVersion: 3,
        canManage: true,
        isCurrentAccount: false,
        displayName: 'Mai An',
      ),
    );
  }

  @override
  Future<FamilyMemberDetailUpdateResult> update(
    FamilyMemberDetailUpdateRequest request,
  ) async {
    await Future<void>.delayed(latency);
    return FamilyMemberDetailUpdateSucceeded(
      FamilyMemberDetailSnapshot(
        familyId: request.context.familyId,
        memberId: request.context.memberId,
        accountId: '73000000-0000-4000-8000-000000000038',
        role: request.role,
        childProfileIds: List<String>.unmodifiable(request.childProfileIds),
        version: request.expectedVersion + 1,
        authorizationVersion: request.expectedVersion + 1,
        canManage: true,
        isCurrentAccount: false,
        displayName: 'Mai An',
      ),
    );
  }

  @override
  Future<FamilyMemberDetailRevokeResult> revoke(
    FamilyMemberDetailRevokeRequest request,
  ) async {
    await Future<void>.delayed(latency);
    return FamilyMemberDetailRevokeSucceeded(
      FamilyMemberDetailRevokeReceipt(
        memberId: request.context.memberId,
        version: request.expectedAuthorizationVersion + 1,
        authorizationVersion: request.expectedAuthorizationVersion + 1,
      ),
    );
  }
}

final class _MemberMappedFailure {
  const _MemberMappedFailure(this.reason, this.code, {this.retryable = false});

  final FamilyMemberDetailFailureReason reason;
  final ApErrorCode code;
  final bool retryable;
}
