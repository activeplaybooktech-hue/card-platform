import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/household/caregiver_child_access/domain/caregiver_child_access.dart';

final class CoreApiCaregiverChildAccessGateway
    implements CaregiverChildAccessGateway {
  const CoreApiCaregiverChildAccessGateway({required ApApiClient client})
    : _client = client;

  final ApApiClient _client;

  @override
  Future<CaregiverChildAccessLoadResult> load(
    CaregiverChildAccessLoadRequest request,
  ) async {
    if (!_uuidPattern.hasMatch(request.familyId) ||
        !_uuidPattern.hasMatch(request.memberId)) {
      return _loadFailure(
        request,
        CaregiverChildAccessFailureReason.malformedProjection,
        ApErrorCode.validation,
        'caregiver-child-access-context-invalid',
      );
    }
    final ApResult<ApApiResponse<Object?>> directoryResult = await _client
        .send<Object?>(
          ApApiRequest(
            method: ApHttpMethod.get,
            path: '/v1/families/${request.familyId}/directory',
            correlationId: request.correlationId,
          ),
        );
    if (directoryResult case ApFailed<ApApiResponse<Object?>>(:final failure)) {
      return CaregiverChildAccessLoadFailed(
        reason: _loadTransportReason(failure.code),
        failure: failure,
      );
    }
    final ApApiResponse<Object?> directoryResponse =
        (directoryResult as ApSuccess<ApApiResponse<Object?>>).value;
    if (directoryResponse.statusCode != 200) {
      return _loadResponseFailure(request, directoryResponse);
    }
    final Map<String, Object?>? directory = _objectMap(directoryResponse.body);
    final Map<String, Object?>? member = _member(
      directory?['members'],
      request.memberId,
    );
    if (directory?['family_id'] != request.familyId || member == null) {
      return _loadFailure(
        request,
        CaregiverChildAccessFailureReason.malformedProjection,
        ApErrorCode.unknown,
        'caregiver-child-access-member-invalid',
      );
    }
    final ApResult<ApApiResponse<Object?>> childrenResult = await _client
        .send<Object?>(
          ApApiRequest(
            method: ApHttpMethod.get,
            path: '/v1/families/${request.familyId}/child-profiles',
            correlationId: request.correlationId,
          ),
        );
    if (childrenResult case ApFailed<ApApiResponse<Object?>>(:final failure)) {
      return CaregiverChildAccessLoadFailed(
        reason: _loadTransportReason(failure.code),
        failure: failure,
      );
    }
    final ApApiResponse<Object?> childrenResponse =
        (childrenResult as ApSuccess<ApApiResponse<Object?>>).value;
    if (childrenResponse.statusCode != 200) {
      return _loadResponseFailure(request, childrenResponse);
    }
    final List<CaregiverChildOption>? options = _childOptions(
      childrenResponse.body,
    );
    final List<String>? selected = _uuidList(member['child_profile_ids']);
    final Object? displayName = member['display_name'];
    final Object? version = member['version'];
    final Object? authorizationVersion = member['authorization_version'];
    if (options == null ||
        selected == null ||
        displayName is! String ||
        displayName.isEmpty ||
        version is! int ||
        version < 1 ||
        authorizationVersion is! int ||
        authorizationVersion < 1) {
      return _loadFailure(
        request,
        CaregiverChildAccessFailureReason.malformedProjection,
        ApErrorCode.unknown,
        'caregiver-child-access-projection-invalid',
      );
    }
    final Set<String> availableIds = options
        .map((CaregiverChildOption child) => child.childProfileId)
        .toSet();
    if (selected.any((String childId) => !availableIds.contains(childId))) {
      return _loadFailure(
        request,
        CaregiverChildAccessFailureReason.malformedProjection,
        ApErrorCode.unknown,
        'caregiver-child-access-scope-invalid',
      );
    }
    return CaregiverChildAccessLoadSucceeded(
      CaregiverChildAccessSnapshot(
        familyId: request.familyId,
        memberId: request.memberId,
        caregiverDisplayName: displayName,
        memberVersion: version,
        authorizationVersion: authorizationVersion,
        childOptions: List<CaregiverChildOption>.unmodifiable(options),
        selectedChildProfileIds: Set<String>.unmodifiable(selected),
        updatedAtUtc: DateTime.now().toUtc(),
        canManage: directory?['can_invite'] == true,
        completeness: CaregiverChildAccessCompleteness.complete,
      ),
    );
  }

  @override
  Future<CaregiverChildAccessUpdateResult> update(
    CaregiverChildAccessUpdateRequest request,
  ) async {
    if (!_uuidPattern.hasMatch(request.familyId) ||
        !_uuidPattern.hasMatch(request.memberId) ||
        request.expectedVersion < 1 ||
        request.childProfileIds.toSet().length !=
            request.childProfileIds.length ||
        request.childProfileIds.any(
          (String childId) => !_uuidPattern.hasMatch(childId),
        )) {
      return _failure(
        request,
        reason: CaregiverChildAccessFailureReason.childScopeInvalid,
        code: ApErrorCode.validation,
        message: 'caregiver-child-access-request-invalid',
      );
    }
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.patch,
        path: '/v1/families/${request.familyId}/members/${request.memberId}',
        correlationId: request.correlationId,
        idempotencyKey: request.idempotencyKey,
        body: <String, Object?>{
          'expected_version': request.expectedVersion,
          'role': 'CAREGIVER',
          'child_profile_ids': request.childProfileIds,
          if (request.stepUpIntentId case final String value)
            'step_up_intent_id': value,
        },
      ),
    );
    return switch (result) {
      ApSuccess<ApApiResponse<Object?>>(:final value) => _mapResponse(
        request,
        value,
      ),
      ApFailed<ApApiResponse<Object?>>(:final failure) => _mapClientFailure(
        request,
        failure,
      ),
    };
  }

  CaregiverChildAccessUpdateResult _mapResponse(
    CaregiverChildAccessUpdateRequest request,
    ApApiResponse<Object?> response,
  ) {
    final Map<String, Object?>? body = _objectMap(response.body);
    if (response.statusCode == 200) {
      final CaregiverChildAccessReceipt? receipt = _receipt(body);
      final List<String> requestedIds = <String>[...request.childProfileIds]
        ..sort();
      final List<String>? returnedIds = receipt == null
          ? null
          : (<String>[...receipt.childProfileIds]..sort());
      if (receipt != null &&
          returnedIds != null &&
          receipt.familyId == request.familyId &&
          receipt.memberId == request.memberId &&
          receipt.version > request.expectedVersion &&
          _sameValues(requestedIds, returnedIds)) {
        return CaregiverChildAccessUpdateSucceeded(receipt);
      }
      return _failure(
        request,
        reason: CaregiverChildAccessFailureReason.malformedProjection,
        code: ApErrorCode.unknown,
        message: 'caregiver-child-access-response-invalid',
      );
    }

    final Object? codeValue = body?['code'];
    final String? errorCode = codeValue is String ? codeValue : null;
    if (response.statusCode == 401) {
      return _failure(
        request,
        reason: CaregiverChildAccessFailureReason.sessionExpired,
        code: ApErrorCode.authorization,
        message: errorCode ?? 'caregiver-child-access-session-expired',
      );
    }
    if (errorCode == 'AUTH_RECENT_LOGIN_REQUIRED') {
      return _failure(
        request,
        reason: CaregiverChildAccessFailureReason.recentAuthenticationRequired,
        code: ApErrorCode.authorization,
        message: errorCode!,
      );
    }
    if (response.statusCode == 403 || errorCode == 'FAMILY_ACCESS_DENIED') {
      return _failure(
        request,
        reason: CaregiverChildAccessFailureReason.accessDenied,
        code: ApErrorCode.authorization,
        message: errorCode ?? 'caregiver-child-access-denied',
      );
    }
    if (errorCode == 'FAMILY_CHILD_SCOPE_INVALID' ||
        response.statusCode == 422) {
      return _failure(
        request,
        reason: CaregiverChildAccessFailureReason.childScopeInvalid,
        code: ApErrorCode.validation,
        message: errorCode ?? 'caregiver-child-access-scope-invalid',
      );
    }
    if (errorCode == 'IDEMPOTENCY_KEY_REUSED') {
      return _failure(
        request,
        reason: CaregiverChildAccessFailureReason.idempotencyConflict,
        code: ApErrorCode.conflict,
        message: errorCode!,
      );
    }
    if (errorCode == 'STALE_RESOURCE_VERSION' || response.statusCode == 409) {
      return _failure(
        request,
        reason: CaregiverChildAccessFailureReason.staleVersion,
        code: ApErrorCode.conflict,
        message: errorCode ?? 'caregiver-child-access-version-conflict',
        retryable: true,
      );
    }
    if (errorCode == 'AUDIT_WRITE_FAILED') {
      return _failure(
        request,
        reason: CaregiverChildAccessFailureReason.auditFailed,
        code: ApErrorCode.unavailable,
        message: errorCode!,
      );
    }
    if (response.statusCode == 408 ||
        response.statusCode == 425 ||
        response.statusCode == 502 ||
        response.statusCode == 504) {
      return _failure(
        request,
        reason: CaregiverChildAccessFailureReason.timeout,
        code: ApErrorCode.timeout,
        message: errorCode ?? 'caregiver-child-access-result-unconfirmed',
        retryable: true,
      );
    }
    if (response.statusCode >= 500) {
      return _failure(
        request,
        reason: CaregiverChildAccessFailureReason.unavailable,
        code: ApErrorCode.unavailable,
        message: errorCode ?? 'caregiver-child-access-unavailable',
        retryable: true,
      );
    }
    return _failure(
      request,
      reason: CaregiverChildAccessFailureReason.unknown,
      code: ApErrorCode.unknown,
      message: errorCode ?? 'caregiver-child-access-rejected',
    );
  }

  CaregiverChildAccessUpdateResult _mapClientFailure(
    CaregiverChildAccessUpdateRequest request,
    ApFailure failure,
  ) => CaregiverChildAccessUpdateFailed(
    reason: switch (failure.code) {
      ApErrorCode.offline => CaregiverChildAccessFailureReason.offline,
      ApErrorCode.timeout => CaregiverChildAccessFailureReason.timeout,
      ApErrorCode.authorization =>
        CaregiverChildAccessFailureReason.sessionExpired,
      ApErrorCode.conflict => CaregiverChildAccessFailureReason.staleVersion,
      ApErrorCode.unavailable => CaregiverChildAccessFailureReason.unavailable,
      ApErrorCode.validation =>
        CaregiverChildAccessFailureReason.childScopeInvalid,
      ApErrorCode.unknown => CaregiverChildAccessFailureReason.unknown,
    },
    failure: ApFailure(
      code: failure.code,
      message: failure.message,
      retryable: failure.retryable,
      correlationId: failure.correlationId ?? request.correlationId,
    ),
  );

  CaregiverChildAccessUpdateFailed _failure(
    CaregiverChildAccessUpdateRequest request, {
    required CaregiverChildAccessFailureReason reason,
    required ApErrorCode code,
    required String message,
    bool retryable = false,
  }) => CaregiverChildAccessUpdateFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable: retryable,
      correlationId: request.correlationId,
    ),
  );

  static Map<String, Object?>? _member(Object? value, String memberId) {
    if (value is! List) return null;
    for (final Object? item in value) {
      final Map<String, Object?>? row = _objectMap(item);
      if (row?['member_id'] == memberId &&
          row?['role'] == 'CAREGIVER' &&
          row?['status'] == 'ACTIVE') {
        return row;
      }
    }
    return null;
  }

  static List<CaregiverChildOption>? _childOptions(Object? value) {
    if (value is! List) return null;
    final List<CaregiverChildOption> options = <CaregiverChildOption>[];
    for (final Object? item in value) {
      final Map<String, Object?>? row = _objectMap(item);
      final Object? childId = row?['child_profile_id'];
      final Object? nickname = row?['nickname'];
      final CaregiverChildAgeBand? ageBand = switch (row?['age_band']) {
        '0_5_MONTHS' => CaregiverChildAgeBand.zeroToFiveMonths,
        '6_11_MONTHS' => CaregiverChildAgeBand.sixToElevenMonths,
        '12_17_MONTHS' => CaregiverChildAgeBand.twelveToSeventeenMonths,
        '18_23_MONTHS' => CaregiverChildAgeBand.eighteenToTwentyThreeMonths,
        '24_35_MONTHS' => CaregiverChildAgeBand.twentyFourToThirtyFiveMonths,
        '36_47_MONTHS' => CaregiverChildAgeBand.thirtySixToFortySevenMonths,
        '48_59_MONTHS' => CaregiverChildAgeBand.fortyEightToFiftyNineMonths,
        _ => null,
      };
      final CaregiverChildLanguageMode? language =
          switch (row?['language_mode']) {
            'VI' => CaregiverChildLanguageMode.vietnamese,
            'BRIDGE_VI_EN' =>
              CaregiverChildLanguageMode.bridgeVietnameseEnglish,
            'EN' => CaregiverChildLanguageMode.english,
            _ => null,
          };
      final Object? version = row?['version'];
      if (childId is! String ||
          !_uuidPattern.hasMatch(childId) ||
          (nickname != null && nickname is! String) ||
          ageBand == null ||
          language == null ||
          row?['status'] != 'ACTIVE' ||
          version is! int ||
          version < 1) {
        return null;
      }
      options.add(
        CaregiverChildOption(
          childProfileId: childId,
          nickname: nickname as String?,
          ageBand: ageBand,
          languageMode: language,
          version: version,
        ),
      );
    }
    return options;
  }

  static List<String>? _uuidList(Object? value) {
    if (value is! List ||
        !value.every(
          (Object? item) => item is String && _uuidPattern.hasMatch(item),
        )) {
      return null;
    }
    return value.cast<String>();
  }

  static CaregiverChildAccessLoadFailed _loadResponseFailure(
    CaregiverChildAccessLoadRequest request,
    ApApiResponse<Object?> response,
  ) {
    final Map<String, Object?>? body = _objectMap(response.body);
    final Object? codeValue = body?['code'];
    final String? code = codeValue is String ? codeValue : null;
    final CaregiverChildAccessFailureReason reason = response.statusCode == 401
        ? CaregiverChildAccessFailureReason.sessionExpired
        : response.statusCode == 403
        ? CaregiverChildAccessFailureReason.accessDenied
        : response.statusCode >= 500
        ? CaregiverChildAccessFailureReason.unavailable
        : CaregiverChildAccessFailureReason.unknown;
    return _loadFailure(
      request,
      reason,
      response.statusCode == 401 || response.statusCode == 403
          ? ApErrorCode.authorization
          : response.statusCode >= 500
          ? ApErrorCode.unavailable
          : ApErrorCode.unknown,
      code ?? 'caregiver-child-access-load-rejected',
    );
  }

  static CaregiverChildAccessFailureReason _loadTransportReason(
    ApErrorCode code,
  ) => switch (code) {
    ApErrorCode.offline => CaregiverChildAccessFailureReason.offline,
    ApErrorCode.timeout => CaregiverChildAccessFailureReason.timeout,
    ApErrorCode.authorization =>
      CaregiverChildAccessFailureReason.sessionExpired,
    ApErrorCode.unavailable => CaregiverChildAccessFailureReason.unavailable,
    _ => CaregiverChildAccessFailureReason.unknown,
  };

  static CaregiverChildAccessLoadFailed _loadFailure(
    CaregiverChildAccessLoadRequest request,
    CaregiverChildAccessFailureReason reason,
    ApErrorCode code,
    String message,
  ) => CaregiverChildAccessLoadFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable:
          reason == CaregiverChildAccessFailureReason.timeout ||
          reason == CaregiverChildAccessFailureReason.unavailable,
      correlationId: request.correlationId,
    ),
  );

  static CaregiverChildAccessReceipt? _receipt(Map<String, Object?>? body) {
    if (body == null) {
      return null;
    }
    final Object? memberId = body['member_id'];
    final Object? familyId = body['family_id'];
    final Object? accountId = body['account_id'];
    final Object? role = body['role'];
    final Object? status = body['status'];
    final Object? version = body['version'];
    final Object? authorizationVersion = body['authorization_version'];
    final Object? childIdsValue = body['child_profile_ids'];
    final List<String>? childIds =
        childIdsValue is List &&
            childIdsValue.every(
              (Object? value) =>
                  value is String && _uuidPattern.hasMatch(value),
            )
        ? childIdsValue.cast<String>()
        : null;
    if (memberId is! String ||
        !_uuidPattern.hasMatch(memberId) ||
        familyId is! String ||
        !_uuidPattern.hasMatch(familyId) ||
        accountId is! String ||
        !_uuidPattern.hasMatch(accountId) ||
        role != 'CAREGIVER' ||
        status != 'ACTIVE' ||
        version is! int ||
        version < 1 ||
        authorizationVersion is! int ||
        authorizationVersion < 1 ||
        childIds == null ||
        childIds.toSet().length != childIds.length) {
      return null;
    }
    return CaregiverChildAccessReceipt(
      familyId: familyId,
      memberId: memberId,
      childProfileIds: List<String>.unmodifiable(childIds),
      version: version,
      authorizationVersion: authorizationVersion,
    );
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

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-'
    r'[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  );
}

final class RuntimeConfiguredCaregiverChildAccessGateway
    implements CaregiverChildAccessGateway {
  RuntimeConfiguredCaregiverChildAccessGateway({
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
  Future<CoreApiCaregiverChildAccessGateway>? _gateway;

  @override
  Future<CaregiverChildAccessLoadResult> load(
    CaregiverChildAccessLoadRequest request,
  ) async {
    try {
      final CoreApiCaregiverChildAccessGateway gateway = await (_gateway ??=
          _buildGateway());
      return await gateway.load(request);
    } on Object {
      _gateway = null;
      return CaregiverChildAccessLoadFailed(
        reason: CaregiverChildAccessFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'caregiver-child-access-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }

  @override
  Future<CaregiverChildAccessUpdateResult> update(
    CaregiverChildAccessUpdateRequest request,
  ) async {
    try {
      final CoreApiCaregiverChildAccessGateway gateway = await (_gateway ??=
          _buildGateway());
      return await gateway.update(request);
    } on Object {
      _gateway = null;
      return CaregiverChildAccessUpdateFailed(
        reason: CaregiverChildAccessFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'caregiver-child-access-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }

  Future<CoreApiCaregiverChildAccessGateway> _buildGateway() async {
    final ApRuntimeConfig config = await _configLoader.load();
    _validator.validate(config);
    return CoreApiCaregiverChildAccessGateway(
      client: ApJsonApiClient(
        baseUrl: config.endpoint.apiBaseUrl,
        authInterceptor: ApBearerAuthInterceptor(_tokenProvider),
        transport: _transportFactory(),
      ),
    );
  }
}

final class SyntheticCaregiverChildAccessGateway
    implements CaregiverChildAccessGateway {
  const SyntheticCaregiverChildAccessGateway({
    this.latency = const Duration(milliseconds: 180),
  });

  final Duration latency;

  @override
  Future<CaregiverChildAccessLoadResult> load(
    CaregiverChildAccessLoadRequest request,
  ) async {
    await Future<void>.delayed(latency);
    return CaregiverChildAccessLoadSucceeded(
      CaregiverChildAccessSnapshot(
        familyId: request.familyId,
        memberId: request.memberId,
        caregiverDisplayName: 'Mai An',
        memberVersion: 3,
        authorizationVersion: 3,
        childOptions: _children,
        selectedChildProfileIds: const <String>{_childMay},
        updatedAtUtc: DateTime.utc(2027, 7, 20, 10, 30),
        canManage: true,
        completeness: CaregiverChildAccessCompleteness.complete,
      ),
    );
  }

  @override
  Future<CaregiverChildAccessUpdateResult> update(
    CaregiverChildAccessUpdateRequest request,
  ) async {
    await Future<void>.delayed(latency);
    return CaregiverChildAccessUpdateSucceeded(
      CaregiverChildAccessReceipt(
        familyId: request.familyId,
        memberId: request.memberId,
        childProfileIds: List<String>.unmodifiable(request.childProfileIds),
        version: request.expectedVersion + 1,
        authorizationVersion: request.expectedVersion + 1,
      ),
    );
  }

  static const String _childMay = '71000000-0000-4000-8000-000000000040';
  static const String _childNang = '71000000-0000-4000-8000-000000000041';
  static const String _childSoc = '71000000-0000-4000-8000-000000000042';

  static const List<CaregiverChildOption> _children = <CaregiverChildOption>[
    CaregiverChildOption(
      childProfileId: _childMay,
      nickname: 'Bé Mây',
      ageBand: CaregiverChildAgeBand.thirtySixToFortySevenMonths,
      languageMode: CaregiverChildLanguageMode.vietnamese,
      version: 2,
    ),
    CaregiverChildOption(
      childProfileId: _childNang,
      nickname: 'Bé Nắng',
      ageBand: CaregiverChildAgeBand.fortyEightToFiftyNineMonths,
      languageMode: CaregiverChildLanguageMode.vietnamese,
      version: 1,
    ),
    CaregiverChildOption(
      childProfileId: _childSoc,
      nickname: 'Bé Sóc',
      ageBand: CaregiverChildAgeBand.twentyFourToThirtyFiveMonths,
      languageMode: CaregiverChildLanguageMode.vietnamese,
      version: 1,
    ),
  ];
}
