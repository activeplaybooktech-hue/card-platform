import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/household/child_profile_management/domain/child_profile_management.dart';
import 'package:family_mobile/features/household/domain/child_profile_fields.dart';

/// Strict adapter for the released OpenAPI 1.1 ChildProfile read, update and
/// archive operations. No family data is written directly through PostgREST.
final class CoreApiChildProfileManagementGateway
    implements ChildProfileManagementGateway {
  const CoreApiChildProfileManagementGateway({required ApApiClient client})
    : _client = client;

  final ApApiClient _client;

  @override
  Future<ChildProfileLoadResult> load(ChildProfileLoadRequest request) async {
    if (!_validIds(request.familyId, request.childProfileId)) {
      return _loadFailure(
        request,
        reason: ChildProfileManagementFailureReason.malformedProjection,
        code: ApErrorCode.validation,
        message: 'child-profile-route-invalid',
      );
    }
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.get,
        path:
            '/v1/families/${request.familyId}/child-profiles/'
            '${request.childProfileId}',
        correlationId: request.correlationId,
      ),
    );
    return switch (result) {
      ApSuccess<ApApiResponse<Object?>>(:final value) => _mapLoadResponse(
        request,
        value,
      ),
      ApFailed<ApApiResponse<Object?>>(:final failure) => _mapLoadClientFailure(
        request,
        failure,
      ),
    };
  }

  @override
  Future<ChildProfileMutationResult> update(
    ChildProfileUpdateRequest request,
  ) async {
    if (!_validIds(request.familyId, request.childProfileId) ||
        request.expectedVersion < 1) {
      return _mutationFailure(
        request.correlationId,
        reason: ChildProfileManagementFailureReason.malformedProjection,
        code: ApErrorCode.validation,
        message: 'child-profile-update-request-invalid',
      );
    }
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.patch,
        path:
            '/v1/families/${request.familyId}/child-profiles/'
            '${request.childProfileId}',
        correlationId: request.correlationId,
        idempotencyKey: request.idempotencyKey,
        body: <String, Object?>{
          'nickname': request.nickname,
          'age_band': request.ageBand.contractValue,
          'language_mode': request.languageMode.contractValue,
          'expected_version': request.expectedVersion,
        },
      ),
    );
    return switch (result) {
      ApSuccess<ApApiResponse<Object?>>(:final value) => _mapMutationResponse(
        familyId: request.familyId,
        childProfileId: request.childProfileId,
        expectedLifecycle: ChildProfileLifecycle.active,
        correlationId: request.correlationId,
        response: value,
      ),
      ApFailed<ApApiResponse<Object?>>(:final failure) =>
        _mapMutationClientFailure(request.correlationId, failure),
    };
  }

  @override
  Future<ChildProfileMutationResult> archive(
    ChildProfileArchiveRequest request,
  ) async {
    if (!_validIds(request.familyId, request.childProfileId) ||
        request.expectedVersion < 1) {
      return _mutationFailure(
        request.correlationId,
        reason: ChildProfileManagementFailureReason.malformedProjection,
        code: ApErrorCode.validation,
        message: 'child-profile-archive-request-invalid',
      );
    }
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.post,
        path:
            '/v1/families/${request.familyId}/child-profiles/'
            '${request.childProfileId}/archive',
        correlationId: request.correlationId,
        idempotencyKey: request.idempotencyKey,
        body: <String, Object?>{'expected_version': request.expectedVersion},
      ),
    );
    return switch (result) {
      ApSuccess<ApApiResponse<Object?>>(:final value) => _mapMutationResponse(
        familyId: request.familyId,
        childProfileId: request.childProfileId,
        expectedLifecycle: ChildProfileLifecycle.archived,
        correlationId: request.correlationId,
        response: value,
      ),
      ApFailed<ApApiResponse<Object?>>(:final failure) =>
        _mapMutationClientFailure(request.correlationId, failure),
    };
  }

  ChildProfileLoadResult _mapLoadResponse(
    ChildProfileLoadRequest request,
    ApApiResponse<Object?> response,
  ) {
    if (response.statusCode == 200) {
      final ChildProfileSnapshot? snapshot = _snapshot(response.body);
      if (snapshot != null &&
          snapshot.familyId == request.familyId &&
          snapshot.childProfileId == request.childProfileId) {
        return ChildProfileLoadSucceeded(snapshot);
      }
      return _loadFailure(
        request,
        reason: ChildProfileManagementFailureReason.malformedProjection,
        code: ApErrorCode.unknown,
        message: 'child-profile-read-response-invalid',
      );
    }
    final String? errorCode = _errorCode(response.body);
    final _MappedFailure mapped = _mapHttpFailure(
      response.statusCode,
      errorCode,
    );
    return _loadFailure(
      request,
      reason: mapped.reason,
      code: mapped.code,
      message: errorCode ?? 'child-profile-read-rejected',
      retryable: mapped.retryable,
    );
  }

  ChildProfileMutationResult _mapMutationResponse({
    required String familyId,
    required String childProfileId,
    required ChildProfileLifecycle expectedLifecycle,
    required ApCorrelationId correlationId,
    required ApApiResponse<Object?> response,
  }) {
    if (response.statusCode == 200) {
      final ChildProfileSnapshot? snapshot = _snapshot(response.body);
      if (snapshot != null &&
          snapshot.familyId == familyId &&
          snapshot.childProfileId == childProfileId &&
          snapshot.lifecycle == expectedLifecycle) {
        return ChildProfileMutationSucceeded(snapshot);
      }
      return _mutationFailure(
        correlationId,
        reason: ChildProfileManagementFailureReason.malformedProjection,
        code: ApErrorCode.unknown,
        message: 'child-profile-command-response-invalid',
      );
    }
    final String? errorCode = _errorCode(response.body);
    final _MappedFailure mapped = _mapHttpFailure(
      response.statusCode,
      errorCode,
    );
    return _mutationFailure(
      correlationId,
      reason: mapped.reason,
      code: mapped.code,
      message: errorCode ?? 'child-profile-command-rejected',
      retryable: mapped.retryable,
    );
  }

  ChildProfileLoadResult _mapLoadClientFailure(
    ChildProfileLoadRequest request,
    ApFailure failure,
  ) {
    final ChildProfileManagementFailureReason reason = _mapClientFailure(
      failure,
    );
    return ChildProfileLoadFailed(
      reason: reason,
      failure: ApFailure(
        code: failure.code,
        message: failure.message,
        retryable: failure.retryable,
        correlationId: failure.correlationId ?? request.correlationId,
      ),
    );
  }

  ChildProfileMutationResult _mapMutationClientFailure(
    ApCorrelationId correlationId,
    ApFailure failure,
  ) => ChildProfileMutationFailed(
    reason: _mapClientFailure(failure),
    failure: ApFailure(
      code: failure.code,
      message: failure.message,
      retryable: failure.retryable,
      correlationId: failure.correlationId ?? correlationId,
    ),
  );

  static ChildProfileManagementFailureReason _mapClientFailure(
    ApFailure failure,
  ) => switch (failure.code) {
    ApErrorCode.offline => ChildProfileManagementFailureReason.offline,
    ApErrorCode.timeout => ChildProfileManagementFailureReason.timeout,
    ApErrorCode.authorization =>
      ChildProfileManagementFailureReason.sessionExpired,
    ApErrorCode.conflict => ChildProfileManagementFailureReason.staleVersion,
    ApErrorCode.unavailable => ChildProfileManagementFailureReason.unavailable,
    ApErrorCode.validation => ChildProfileManagementFailureReason.minimumData,
    ApErrorCode.unknown => ChildProfileManagementFailureReason.unknown,
  };

  static _MappedFailure _mapHttpFailure(int statusCode, String? errorCode) {
    if (errorCode == 'AUTH_RECENT_LOGIN_REQUIRED') {
      return const _MappedFailure(
        ChildProfileManagementFailureReason.recentAuthenticationRequired,
        ApErrorCode.authorization,
      );
    }
    if (statusCode == 401) {
      return const _MappedFailure(
        ChildProfileManagementFailureReason.sessionExpired,
        ApErrorCode.authorization,
      );
    }
    if (statusCode == 403 || errorCode == 'FAMILY_ACCESS_DENIED') {
      return const _MappedFailure(
        ChildProfileManagementFailureReason.accessDenied,
        ApErrorCode.authorization,
      );
    }
    if (errorCode == 'CHILD_PROFILE_MINIMUM_DATA' ||
        statusCode == 400 ||
        statusCode == 422) {
      return const _MappedFailure(
        ChildProfileManagementFailureReason.minimumData,
        ApErrorCode.validation,
      );
    }
    if (errorCode == 'STALE_RESOURCE_VERSION') {
      return const _MappedFailure(
        ChildProfileManagementFailureReason.staleVersion,
        ApErrorCode.conflict,
        retryable: true,
      );
    }
    if (errorCode == 'IDEMPOTENCY_KEY_REUSED') {
      return const _MappedFailure(
        ChildProfileManagementFailureReason.idempotencyConflict,
        ApErrorCode.conflict,
      );
    }
    if (errorCode == 'AUDIT_WRITE_FAILED') {
      return const _MappedFailure(
        ChildProfileManagementFailureReason.auditFailed,
        ApErrorCode.unavailable,
      );
    }
    if (statusCode == 408 ||
        statusCode == 425 ||
        statusCode == 429 ||
        statusCode == 502 ||
        statusCode == 504) {
      return const _MappedFailure(
        ChildProfileManagementFailureReason.timeout,
        ApErrorCode.timeout,
        retryable: true,
      );
    }
    if (statusCode >= 500) {
      return const _MappedFailure(
        ChildProfileManagementFailureReason.unavailable,
        ApErrorCode.unavailable,
        retryable: true,
      );
    }
    return const _MappedFailure(
      ChildProfileManagementFailureReason.unknown,
      ApErrorCode.unknown,
    );
  }

  ChildProfileLoadFailed _loadFailure(
    ChildProfileLoadRequest request, {
    required ChildProfileManagementFailureReason reason,
    required ApErrorCode code,
    required String message,
    bool retryable = false,
  }) => ChildProfileLoadFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable: retryable,
      correlationId: request.correlationId,
    ),
  );

  ChildProfileMutationFailed _mutationFailure(
    ApCorrelationId correlationId, {
    required ChildProfileManagementFailureReason reason,
    required ApErrorCode code,
    required String message,
    bool retryable = false,
  }) => ChildProfileMutationFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable: retryable,
      correlationId: correlationId,
    ),
  );

  static ChildProfileSnapshot? _snapshot(Object? value) {
    final Map<String, Object?>? body = _objectMap(value);
    if (body == null) {
      return null;
    }
    final Object? childProfileId = body['child_profile_id'];
    final Object? familyId = body['family_id'];
    final Object? nicknameValue = body['nickname'];
    final ChildAgeBand? ageBand = ChildAgeBand.fromContractValue(
      body['age_band'],
    );
    final ChildLanguageMode? languageMode = ChildLanguageMode.fromContractValue(
      body['language_mode'],
    );
    final ChildProfileLifecycle? lifecycle =
        ChildProfileLifecycle.fromContractValue(body['status']);
    final Object? version = body['version'];
    final String? nickname = nicknameValue is String
        ? nicknameValue
        : nicknameValue == null
        ? null
        : '';
    if (childProfileId is! String ||
        !_uuidPattern.hasMatch(childProfileId) ||
        familyId is! String ||
        !_uuidPattern.hasMatch(familyId) ||
        nickname == '' ||
        (nickname?.length ?? 0) > 80 ||
        ageBand == null ||
        languageMode == null ||
        lifecycle == null ||
        version is! int ||
        version < 1) {
      return null;
    }
    return ChildProfileSnapshot(
      childProfileId: childProfileId,
      familyId: familyId,
      nickname: nickname,
      ageBand: ageBand,
      languageMode: languageMode,
      lifecycle: lifecycle,
      version: version,
    );
  }

  static String? _errorCode(Object? value) {
    final Object? code = _objectMap(value)?['code'];
    return code is String ? code : null;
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

  static bool _validIds(String familyId, String childProfileId) =>
      _uuidPattern.hasMatch(familyId) && _uuidPattern.hasMatch(childProfileId);

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-'
    r'[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  );
}

final class _MappedFailure {
  const _MappedFailure(this.reason, this.code, {this.retryable = false});

  final ChildProfileManagementFailureReason reason;
  final ApErrorCode code;
  final bool retryable;
}

final class RuntimeConfiguredChildProfileManagementGateway
    implements ChildProfileManagementGateway {
  RuntimeConfiguredChildProfileManagementGateway({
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
  Future<CoreApiChildProfileManagementGateway>? _gateway;

  @override
  Future<ChildProfileLoadResult> load(ChildProfileLoadRequest request) async {
    try {
      return await (await _resolve()).load(request);
    } on Object {
      _gateway = null;
      return ChildProfileLoadFailed(
        reason: ChildProfileManagementFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'child-profile-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }

  @override
  Future<ChildProfileMutationResult> update(
    ChildProfileUpdateRequest request,
  ) async {
    try {
      return await (await _resolve()).update(request);
    } on Object {
      _gateway = null;
      return _runtimeMutationFailure(request.correlationId);
    }
  }

  @override
  Future<ChildProfileMutationResult> archive(
    ChildProfileArchiveRequest request,
  ) async {
    try {
      return await (await _resolve()).archive(request);
    } on Object {
      _gateway = null;
      return _runtimeMutationFailure(request.correlationId);
    }
  }

  Future<CoreApiChildProfileManagementGateway> _resolve() =>
      _gateway ??= _buildGateway();

  Future<CoreApiChildProfileManagementGateway> _buildGateway() async {
    final ApRuntimeConfig config = await _configLoader.load();
    _validator.validate(config);
    return CoreApiChildProfileManagementGateway(
      client: ApJsonApiClient(
        baseUrl: config.endpoint.apiBaseUrl,
        authInterceptor: ApBearerAuthInterceptor(_tokenProvider),
        transport: _transportFactory(),
      ),
    );
  }

  static ChildProfileMutationFailed _runtimeMutationFailure(
    ApCorrelationId correlationId,
  ) => ChildProfileMutationFailed(
    reason: ChildProfileManagementFailureReason.unavailable,
    failure: ApFailure(
      code: ApErrorCode.unavailable,
      message: 'child-profile-runtime-composition-invalid',
      correlationId: correlationId,
    ),
  );
}

/// Deterministic development/test seam. It persists nothing and never calls a
/// provider or production endpoint.
final class SyntheticChildProfileManagementGateway
    implements ChildProfileManagementGateway {
  const SyntheticChildProfileManagementGateway({
    this.latency = const Duration(milliseconds: 180),
  });

  final Duration latency;

  @override
  Future<ChildProfileLoadResult> load(ChildProfileLoadRequest request) async {
    await Future<void>.delayed(latency);
    return ChildProfileLoadSucceeded(_snapshotFor(request));
  }

  @override
  Future<ChildProfileMutationResult> update(
    ChildProfileUpdateRequest request,
  ) async {
    await Future<void>.delayed(latency);
    return ChildProfileMutationSucceeded(
      ChildProfileSnapshot(
        childProfileId: request.childProfileId,
        familyId: request.familyId,
        nickname: request.nickname,
        ageBand: request.ageBand,
        languageMode: request.languageMode,
        lifecycle: ChildProfileLifecycle.active,
        version: request.expectedVersion + 1,
      ),
    );
  }

  @override
  Future<ChildProfileMutationResult> archive(
    ChildProfileArchiveRequest request,
  ) async {
    await Future<void>.delayed(latency);
    final ChildProfileSnapshot current = _snapshotFor(
      ChildProfileLoadRequest(
        familyId: request.familyId,
        childProfileId: request.childProfileId,
        correlationId: request.correlationId,
      ),
    );
    return ChildProfileMutationSucceeded(
      ChildProfileSnapshot(
        childProfileId: current.childProfileId,
        familyId: current.familyId,
        nickname: current.nickname,
        ageBand: current.ageBand,
        languageMode: current.languageMode,
        lifecycle: ChildProfileLifecycle.archived,
        version: request.expectedVersion + 1,
      ),
    );
  }

  static ChildProfileSnapshot _snapshotFor(ChildProfileLoadRequest request) =>
      ChildProfileSnapshot(
        childProfileId: request.childProfileId,
        familyId: request.familyId,
        nickname: 'Mây',
        ageBand: ChildAgeBand.thirtySixToFortySevenMonths,
        languageMode: ChildLanguageMode.vietnamese,
        lifecycle: ChildProfileLifecycle.active,
        version: 3,
      );
}
