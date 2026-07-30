import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/identity/shared_device_mode/domain/shared_device_mode.dart';

final class CoreApiSharedDeviceModeGateway implements SharedDeviceModeGateway {
  const CoreApiSharedDeviceModeGateway({required ApApiClient client})
    : _client = client;

  final ApApiClient _client;

  @override
  Future<SharedDeviceModeLoadResult> load(
    SharedDeviceModeLoadRequest request,
  ) async {
    if (!_validContext(request.context)) {
      return _loadFailure(
        request,
        SharedDeviceModeFailureReason.invalidContext,
        ApErrorCode.validation,
        'shared-device-context-invalid',
      );
    }
    final String familyId = Uri.encodeComponent(request.context.familyId);
    final String deviceId = Uri.encodeQueryComponent(request.context.deviceId);
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.get,
        path: '/v1/families/$familyId/shared-device-mode?device_id=$deviceId',
        correlationId: request.correlationId,
      ),
    );
    if (result case ApFailed<ApApiResponse<Object?>>(:final failure)) {
      return SharedDeviceModeLoadFailed(
        reason: _transportReason(failure.code),
        failure: failure,
      );
    }
    final ApApiResponse<Object?> response =
        (result as ApSuccess<ApApiResponse<Object?>>).value;
    final String? code = _errorCode(response.body);
    if (response.statusCode == 404 && code == 'RESOURCE_NOT_FOUND') {
      return const SharedDeviceModeLoadSucceeded(null);
    }
    final SharedDeviceModeSnapshot? snapshot = _snapshot(response.body);
    if (response.statusCode == 200 &&
        snapshot != null &&
        _matchesContext(snapshot, request.context)) {
      return SharedDeviceModeLoadSucceeded(snapshot);
    }
    return _loadFailure(
      request,
      response.statusCode == 200
          ? SharedDeviceModeFailureReason.malformedProjection
          : _responseReason(response.statusCode, code),
      _responseCode(response.statusCode),
      code ?? 'shared-device-load-rejected',
    );
  }

  @override
  Future<SharedDeviceModeCommandResult> submit(
    SharedDeviceModeCommandRequest request,
  ) async {
    if (!_validCommand(request)) {
      return _commandFailure(
        request,
        SharedDeviceModeFailureReason.invalidContext,
        ApErrorCode.validation,
        'shared-device-command-invalid',
      );
    }
    final String familyId = Uri.encodeComponent(request.context.familyId);
    final String suffix = switch (request.transition) {
      SharedDeviceModeTransition.enable => 'enable',
      SharedDeviceModeTransition.enterParent => 'enter-parent-mode',
      SharedDeviceModeTransition.exitParent => 'exit-parent-mode',
      SharedDeviceModeTransition.disable => 'disable',
    };
    final Map<String, Object?> body = <String, Object?>{
      'device_id': request.context.deviceId,
      if (request.expectedVersion != null)
        'expected_version': request.expectedVersion,
      if (request.transition == SharedDeviceModeTransition.disable)
        'step_up_intent_id': request.context.stepUpIntentId,
    };
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.post,
        path: '/v1/families/$familyId/shared-device-mode/$suffix',
        correlationId: request.correlationId,
        idempotencyKey: request.idempotencyKey,
        body: body,
      ),
    );
    if (result case ApFailed<ApApiResponse<Object?>>(:final failure)) {
      return SharedDeviceModeCommandFailed(
        reason: _transportReason(failure.code),
        failure: failure,
      );
    }
    final ApApiResponse<Object?> response =
        (result as ApSuccess<ApApiResponse<Object?>>).value;
    final SharedDeviceModeSnapshot? snapshot = _snapshot(response.body);
    final int expectedStatus =
        request.transition == SharedDeviceModeTransition.enable ? 201 : 200;
    if (response.statusCode == expectedStatus &&
        snapshot != null &&
        _matchesContext(snapshot, request.context) &&
        _matchesTransition(snapshot, request)) {
      return SharedDeviceModeCommandSucceeded(
        SharedDeviceModeReceipt(
          transition: request.transition,
          snapshot: snapshot,
        ),
      );
    }
    final String? code = _errorCode(response.body);
    return _commandFailure(
      request,
      response.statusCode == expectedStatus
          ? SharedDeviceModeFailureReason.malformedProjection
          : _responseReason(response.statusCode, code),
      _responseCode(response.statusCode),
      code ?? 'shared-device-command-rejected',
    );
  }

  static bool _validContext(SharedDeviceModeContext context) =>
      isValidSharedDeviceReference(context.familyId) &&
      isValidSharedDeviceReference(context.deviceId) &&
      (context.stepUpIntentId == null ||
          isValidSharedDeviceReference(context.stepUpIntentId!));

  static bool _validCommand(SharedDeviceModeCommandRequest request) {
    if (!_validContext(request.context)) {
      return false;
    }
    final bool enable = request.transition == SharedDeviceModeTransition.enable;
    if (enable != (request.expectedVersion == null) ||
        (request.expectedVersion != null && request.expectedVersion! < 1)) {
      return false;
    }
    return request.transition != SharedDeviceModeTransition.disable ||
        request.context.stepUpIntentId != null;
  }

  static bool _matchesContext(
    SharedDeviceModeSnapshot snapshot,
    SharedDeviceModeContext context,
  ) =>
      snapshot.familyId == context.familyId &&
      snapshot.deviceId == context.deviceId;

  static bool _matchesTransition(
    SharedDeviceModeSnapshot snapshot,
    SharedDeviceModeCommandRequest request,
  ) {
    final SharedDeviceModeState expectedState = switch (request.transition) {
      SharedDeviceModeTransition.enable ||
      SharedDeviceModeTransition.exitParent => SharedDeviceModeState.adultReady,
      SharedDeviceModeTransition.enterParent =>
        SharedDeviceModeState.parentMode,
      SharedDeviceModeTransition.disable => SharedDeviceModeState.disabled,
    };
    return snapshot.state == expectedState &&
        (request.expectedVersion == null ||
            snapshot.version > request.expectedVersion!);
  }

  static SharedDeviceModeSnapshot? _snapshot(Object? value) {
    final Map<String, Object?>? row = _objectMap(value);
    if (row == null) {
      return null;
    }
    final Object? modeId = row['mode_id'];
    final Object? familyId = row['family_id'];
    final Object? deviceId = row['device_id'];
    final SharedDeviceModeState? state = switch (row['state']) {
      'ADULT_READY' => SharedDeviceModeState.adultReady,
      'PARENT_MODE' => SharedDeviceModeState.parentMode,
      'DISABLED' => SharedDeviceModeState.disabled,
      'REVOKED' => SharedDeviceModeState.revoked,
      _ => null,
    };
    final SharedDeviceModeAccess? access = switch (row['access']) {
      'CONFIGURE' => SharedDeviceModeAccess.configure,
      'USE' => SharedDeviceModeAccess.use,
      'READ_ONLY' => SharedDeviceModeAccess.readOnly,
      _ => null,
    };
    final Object? expiresAt = row['parent_mode_expires_at'];
    final DateTime? parsedExpiry = expiresAt is String
        ? DateTime.tryParse(expiresAt)?.toUtc()
        : null;
    final Object? offlineAuthorization = row['offline_authorization'];
    final bool offlineValid =
        offlineAuthorization == null ||
        _validOfflineAuthorization(offlineAuthorization);
    final int? inactivity = row['parent_inactivity_seconds'] is int
        ? row['parent_inactivity_seconds']! as int
        : null;
    final Object? version = row['version'];
    final Object? authorizationVersion = row['authorization_version'];
    if (modeId is! String ||
        !isValidSharedDeviceReference(modeId) ||
        familyId is! String ||
        !isValidSharedDeviceReference(familyId) ||
        deviceId is! String ||
        !isValidSharedDeviceReference(deviceId) ||
        state == null ||
        access == null ||
        inactivity != 300 ||
        version is! int ||
        version < 1 ||
        authorizationVersion is! int ||
        authorizationVersion < 1 ||
        !offlineValid ||
        (expiresAt != null && parsedExpiry == null) ||
        (state == SharedDeviceModeState.parentMode && parsedExpiry == null) ||
        (state != SharedDeviceModeState.parentMode && parsedExpiry != null)) {
      return null;
    }
    return SharedDeviceModeSnapshot(
      modeId: modeId,
      familyId: familyId,
      deviceId: deviceId,
      state: state,
      parentModeExpiresAtUtc: parsedExpiry,
      parentInactivitySeconds: inactivity!,
      access: access,
      version: version,
      authorizationVersion: authorizationVersion,
      offlineAuthorizationAvailable: offlineAuthorization != null,
    );
  }

  static bool _validOfflineAuthorization(Object? value) {
    final Map<String, Object?>? row = _objectMap(value);
    final Object? token = row?['token'];
    final Object? expiresAt = row?['expires_at'];
    return row?.length == 2 &&
        token is String &&
        token.length >= 32 &&
        token.length <= 2048 &&
        expiresAt is String &&
        DateTime.tryParse(expiresAt) != null;
  }

  static String? _errorCode(Object? value) {
    final Object? code = _objectMap(value)?['code'];
    return code is String ? code : null;
  }

  static SharedDeviceModeFailureReason _responseReason(
    int statusCode,
    String? code,
  ) {
    if (statusCode == 401) {
      return SharedDeviceModeFailureReason.sessionExpired;
    }
    if (code == 'AUTH_RECENT_LOGIN_REQUIRED') {
      return SharedDeviceModeFailureReason.recentAuthenticationRequired;
    }
    if (code == 'SHARED_DEVICE_NO_ELIGIBLE_ADULT') {
      return SharedDeviceModeFailureReason.noEligibleAdult;
    }
    if (code == 'SHARED_DEVICE_MODE_POLICY_DENIED') {
      return SharedDeviceModeFailureReason.policyDenied;
    }
    if (code == 'SHARED_DEVICE_MODE_DISABLED') {
      return SharedDeviceModeFailureReason.modeDisabled;
    }
    if (code == 'SHARED_DEVICE_STATE_CONFLICT') {
      return SharedDeviceModeFailureReason.stateConflict;
    }
    if (code == 'STALE_RESOURCE_VERSION') {
      return SharedDeviceModeFailureReason.staleVersion;
    }
    if (code == 'IDEMPOTENCY_KEY_REUSED') {
      return SharedDeviceModeFailureReason.idempotencyConflict;
    }
    if (code == 'AUDIT_WRITE_FAILED') {
      return SharedDeviceModeFailureReason.auditFailed;
    }
    if (statusCode == 403) {
      return SharedDeviceModeFailureReason.accessDenied;
    }
    if (statusCode == 404) {
      return SharedDeviceModeFailureReason.notFound;
    }
    if (statusCode >= 500) {
      return SharedDeviceModeFailureReason.unavailable;
    }
    return SharedDeviceModeFailureReason.unknown;
  }

  static SharedDeviceModeFailureReason _transportReason(ApErrorCode code) =>
      switch (code) {
        ApErrorCode.offline => SharedDeviceModeFailureReason.offline,
        ApErrorCode.timeout => SharedDeviceModeFailureReason.timeout,
        ApErrorCode.authorization =>
          SharedDeviceModeFailureReason.sessionExpired,
        ApErrorCode.unavailable => SharedDeviceModeFailureReason.unavailable,
        _ => SharedDeviceModeFailureReason.unknown,
      };

  static ApErrorCode _responseCode(int statusCode) =>
      statusCode == 401 || statusCode == 403
      ? ApErrorCode.authorization
      : statusCode == 409
      ? ApErrorCode.conflict
      : statusCode >= 500
      ? ApErrorCode.unavailable
      : statusCode == 400
      ? ApErrorCode.validation
      : ApErrorCode.unknown;

  static SharedDeviceModeLoadFailed _loadFailure(
    SharedDeviceModeLoadRequest request,
    SharedDeviceModeFailureReason reason,
    ApErrorCode code,
    String message,
  ) => SharedDeviceModeLoadFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable:
          reason == SharedDeviceModeFailureReason.timeout ||
          reason == SharedDeviceModeFailureReason.unavailable,
      correlationId: request.correlationId,
    ),
  );

  static SharedDeviceModeCommandFailed _commandFailure(
    SharedDeviceModeCommandRequest request,
    SharedDeviceModeFailureReason reason,
    ApErrorCode code,
    String message,
  ) => SharedDeviceModeCommandFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable:
          reason == SharedDeviceModeFailureReason.timeout ||
          reason == SharedDeviceModeFailureReason.unavailable,
      correlationId: request.correlationId,
    ),
  );

  static Map<String, Object?>? _objectMap(Object? value) {
    if (value is! Map) {
      return null;
    }
    return <String, Object?>{
      for (final MapEntry<Object?, Object?> entry in value.entries)
        if (entry.key is String) entry.key as String: entry.value,
    };
  }
}

final class RuntimeConfiguredSharedDeviceModeGateway
    implements SharedDeviceModeGateway {
  RuntimeConfiguredSharedDeviceModeGateway({
    required ApRuntimeConfigLoader configLoader,
    required ApBearerTokenProvider tokenProvider,
    ApRuntimeConfigValidator validator = const ApRuntimeConfigValidator(),
  }) : _configLoader = configLoader,
       _tokenProvider = tokenProvider,
       _validator = validator;

  final ApRuntimeConfigLoader _configLoader;
  final ApBearerTokenProvider _tokenProvider;
  final ApRuntimeConfigValidator _validator;
  Future<CoreApiSharedDeviceModeGateway>? _gateway;

  Future<CoreApiSharedDeviceModeGateway> _build() async {
    final ApRuntimeConfig config = await _configLoader.load();
    _validator.validate(config);
    return CoreApiSharedDeviceModeGateway(
      client: ApJsonApiClient(
        baseUrl: config.endpoint.apiBaseUrl,
        authInterceptor: ApBearerAuthInterceptor(_tokenProvider),
      ),
    );
  }

  @override
  Future<SharedDeviceModeLoadResult> load(
    SharedDeviceModeLoadRequest request,
  ) async {
    try {
      return await (await (_gateway ??= _build())).load(request);
    } on Object {
      _gateway = null;
      return SharedDeviceModeLoadFailed(
        reason: SharedDeviceModeFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'shared-device-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }

  @override
  Future<SharedDeviceModeCommandResult> submit(
    SharedDeviceModeCommandRequest request,
  ) async {
    try {
      return await (await (_gateway ??= _build())).submit(request);
    } on Object {
      _gateway = null;
      return SharedDeviceModeCommandFailed(
        reason: SharedDeviceModeFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'shared-device-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }
}

final class SyntheticSharedDeviceModeGateway
    implements SharedDeviceModeGateway {
  SyntheticSharedDeviceModeGateway({
    this.latency = const Duration(milliseconds: 160),
    SharedDeviceModeSnapshot? initialSnapshot,
  }) : _snapshot = initialSnapshot;

  final Duration latency;
  SharedDeviceModeSnapshot? _snapshot;
  final Map<String, SharedDeviceModeReceipt> _receipts =
      <String, SharedDeviceModeReceipt>{};

  @override
  Future<SharedDeviceModeLoadResult> load(
    SharedDeviceModeLoadRequest request,
  ) async {
    await Future<void>.delayed(latency);
    if (!CoreApiSharedDeviceModeGateway._validContext(request.context)) {
      return SharedDeviceModeLoadFailed(
        reason: SharedDeviceModeFailureReason.invalidContext,
        failure: ApFailure(
          code: ApErrorCode.validation,
          message: 'shared-device-context-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
    return SharedDeviceModeLoadSucceeded(_snapshot);
  }

  @override
  Future<SharedDeviceModeCommandResult> submit(
    SharedDeviceModeCommandRequest request,
  ) async {
    await Future<void>.delayed(latency);
    final SharedDeviceModeReceipt? replay =
        _receipts[request.idempotencyKey.value];
    if (replay != null) {
      return SharedDeviceModeCommandSucceeded(replay);
    }
    if (!CoreApiSharedDeviceModeGateway._validCommand(request)) {
      return SharedDeviceModeCommandFailed(
        reason: SharedDeviceModeFailureReason.invalidContext,
        failure: ApFailure(
          code: ApErrorCode.validation,
          message: 'shared-device-command-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
    final SharedDeviceModeSnapshot? current = _snapshot;
    if (request.transition != SharedDeviceModeTransition.enable &&
        (current == null || current.version != request.expectedVersion)) {
      return SharedDeviceModeCommandFailed(
        reason: SharedDeviceModeFailureReason.staleVersion,
        failure: ApFailure(
          code: ApErrorCode.conflict,
          message: 'shared-device-version-stale',
          correlationId: request.correlationId,
        ),
      );
    }
    final SharedDeviceModeState nextState = switch (request.transition) {
      SharedDeviceModeTransition.enable ||
      SharedDeviceModeTransition.exitParent => SharedDeviceModeState.adultReady,
      SharedDeviceModeTransition.enterParent =>
        SharedDeviceModeState.parentMode,
      SharedDeviceModeTransition.disable => SharedDeviceModeState.disabled,
    };
    final int nextVersion = (current?.version ?? 0) + 1;
    final SharedDeviceModeSnapshot next = SharedDeviceModeSnapshot(
      modeId: current?.modeId ?? '80000000-0000-4000-8000-000000000055',
      familyId: request.context.familyId,
      deviceId: request.context.deviceId,
      state: nextState,
      parentModeExpiresAtUtc: nextState == SharedDeviceModeState.parentMode
          ? DateTime.now().toUtc().add(const Duration(minutes: 5))
          : null,
      parentInactivitySeconds: 300,
      access: current?.access ?? SharedDeviceModeAccess.configure,
      version: nextVersion,
      authorizationVersion: (current?.authorizationVersion ?? 6) + 1,
      offlineAuthorizationAvailable: false,
    );
    _snapshot = next;
    final SharedDeviceModeReceipt receipt = SharedDeviceModeReceipt(
      transition: request.transition,
      snapshot: next,
    );
    _receipts[request.idempotencyKey.value] = receipt;
    return SharedDeviceModeCommandSucceeded(receipt);
  }
}
