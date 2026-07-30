import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/identity/device_access_detail/domain/device_access_detail.dart';
import 'package:family_mobile/features/identity/device_list/data/device_list_gateways.dart';
import 'package:family_mobile/features/identity/device_list/domain/device_list.dart';

final class CoreApiDeviceAccessDetailGateway
    implements DeviceAccessDetailGateway {
  CoreApiDeviceAccessDetailGateway({
    required ApApiClient client,
    DeviceListGateway? deviceListGateway,
    DateTime Function()? clock,
  }) : _client = client,
       _deviceListGateway =
           deviceListGateway ?? CoreApiDeviceListGateway(client: client),
       _clock = clock ?? _utcNow;

  final ApApiClient _client;
  final DeviceListGateway _deviceListGateway;
  final DateTime Function() _clock;

  @override
  Future<DeviceAccessDetailLoadResult> load(
    DeviceAccessDetailLoadRequest request,
  ) async {
    if (!_validContext(request.context)) {
      return _loadFailure(
        request,
        DeviceAccessDetailFailureReason.invalidContext,
        ApErrorCode.validation,
        'device-access-route-invalid',
      );
    }
    final DeviceListGatewayResult deviceResult = await _deviceListGateway.load(
      DeviceListRequest(
        context: DeviceListContext(
          currentDeviceId: request.context.currentDeviceId,
          canManageDevices: request.context.canRevoke,
        ),
        correlationId: request.correlationId,
      ),
    );
    final DeviceListSnapshot devices;
    switch (deviceResult) {
      case DeviceListGatewaySucceeded(:final snapshot):
        devices = snapshot;
      case DeviceListGatewayFailed(:final reason, :final failure):
        return DeviceAccessDetailLoadFailed(
          reason: _fromDeviceListFailure(reason),
          failure: failure,
        );
    }

    final ApResult<ApApiResponse<Object?>> sessionResult = await _client
        .send<Object?>(
          ApApiRequest(
            method: ApHttpMethod.get,
            path: '/v1/me/sessions',
            correlationId: request.correlationId,
          ),
        );
    final List<AdultSessionSummary> sessions;
    switch (sessionResult) {
      case ApSuccess<ApApiResponse<Object?>>(:final value):
        if (value.statusCode != 200) {
          final _MappedFailure mapped = _mapHttpFailure(
            value.statusCode,
            _errorCode(value.body),
          );
          return _loadFailure(
            request,
            mapped.reason,
            mapped.code,
            _errorCode(value.body) ?? 'device-access-sessions-rejected',
            retryable: mapped.retryable,
          );
        }
        final List<AdultSessionSummary>? parsed = _sessions(
          value.body,
          request.context.currentSessionId,
        );
        if (parsed == null) {
          return _loadFailure(
            request,
            DeviceAccessDetailFailureReason.malformedProjection,
            ApErrorCode.unknown,
            'device-access-sessions-invalid',
          );
        }
        sessions = parsed;
      case ApFailed<ApApiResponse<Object?>>(:final failure):
        return DeviceAccessDetailLoadFailed(
          reason: _mapClientFailure(failure),
          failure: _withCorrelation(failure, request.correlationId),
        );
    }

    final AdultDeviceSummary? targetDevice =
        request.context.targetKind == DeviceAccessTargetKind.device
        ? _deviceById(devices.devices, request.context.targetId)
        : _deviceForSession(
            devices.devices,
            sessions,
            request.context.targetId,
          );
    final AdultSessionSummary? targetSession =
        request.context.targetKind == DeviceAccessTargetKind.session
        ? _sessionById(sessions, request.context.targetId)
        : null;
    if ((request.context.targetKind == DeviceAccessTargetKind.device &&
            targetDevice == null) ||
        (request.context.targetKind == DeviceAccessTargetKind.session &&
            targetSession == null)) {
      return _loadFailure(
        request,
        DeviceAccessDetailFailureReason.accessDenied,
        ApErrorCode.authorization,
        'device-access-target-unavailable',
      );
    }
    return DeviceAccessDetailLoadSucceeded(
      DeviceAccessDetailSnapshot(
        context: request.context,
        device: targetDevice,
        session: targetSession,
        linkedSessions: List<AdultSessionSummary>.unmodifiable(
          request.context.targetKind == DeviceAccessTargetKind.device
              ? sessions.where(
                  (AdultSessionSummary session) =>
                      session.deviceId == request.context.targetId,
                )
              : <AdultSessionSummary>[targetSession!],
        ),
        updatedAtUtc: _clock().toUtc(),
      ),
    );
  }

  @override
  Future<DeviceAccessRevokeResult> revoke(
    DeviceAccessRevokeRequest request,
  ) async {
    if (!_validContext(request.context) ||
        request.expectedAuthorizationVersion < 1 ||
        request.reasonCode != 'USER_REQUEST') {
      return _revokeFailure(
        request,
        DeviceAccessDetailFailureReason.invalidContext,
        ApErrorCode.validation,
        'device-access-revoke-invalid',
      );
    }
    final String segment =
        request.context.targetKind == DeviceAccessTargetKind.device
        ? 'devices'
        : 'sessions';
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.post,
        path: '/v1/me/$segment/${request.context.targetId}/revoke',
        correlationId: request.correlationId,
        idempotencyKey: request.idempotencyKey,
        body: <String, Object?>{
          'expected_authorization_version':
              request.expectedAuthorizationVersion,
          'reason_code': request.reasonCode,
          if (request.context.stepUpIntentId case final String intentId)
            'step_up_intent_id': intentId,
        },
      ),
    );
    return switch (result) {
      ApSuccess<ApApiResponse<Object?>>(:final value) => _mapRevokeResponse(
        request,
        value,
      ),
      ApFailed<ApApiResponse<Object?>>(:final failure) =>
        DeviceAccessRevokeFailed(
          reason: _mapClientFailure(failure),
          failure: _withCorrelation(failure, request.correlationId),
        ),
    };
  }

  DeviceAccessRevokeResult _mapRevokeResponse(
    DeviceAccessRevokeRequest request,
    ApApiResponse<Object?> response,
  ) {
    if (response.statusCode == 200) {
      final Map<String, Object?>? body = _strictObject(
        response.body,
        _revokeResultFields,
      );
      final Object? resourceId = body?['resource_id'];
      final Object? version = body?['version'];
      final Object? authorizationVersion = body?['authorization_version'];
      if (resourceId is String &&
          resourceId == request.context.targetId &&
          version is int &&
          version >= 1 &&
          authorizationVersion is int &&
          authorizationVersion > request.expectedAuthorizationVersion) {
        return DeviceAccessRevokeSucceeded(
          DeviceAccessRevokeReceipt(
            targetKind: request.context.targetKind,
            resourceId: resourceId,
            version: version,
            authorizationVersion: authorizationVersion,
            wasCurrentTarget:
                request.context.targetKind == DeviceAccessTargetKind.device
                ? resourceId == request.context.currentDeviceId
                : resourceId == request.context.currentSessionId,
          ),
        );
      }
      return _revokeFailure(
        request,
        DeviceAccessDetailFailureReason.malformedProjection,
        ApErrorCode.unknown,
        'device-access-revoke-response-invalid',
      );
    }
    final String? errorCode = _errorCode(response.body);
    final _MappedFailure mapped = _mapHttpFailure(
      response.statusCode,
      errorCode,
    );
    return _revokeFailure(
      request,
      mapped.reason,
      mapped.code,
      errorCode ?? 'device-access-revoke-rejected',
      retryable: mapped.retryable,
    );
  }

  static List<AdultSessionSummary>? _sessions(
    Object? body,
    String? currentSessionId,
  ) {
    if (body is! List) {
      return null;
    }
    final List<AdultSessionSummary> sessions = <AdultSessionSummary>[];
    for (final Object? value in body) {
      final Map<String, Object?>? row = _strictObject(value, _sessionFields);
      if (row == null) {
        return null;
      }
      final Object? sessionId = row['session_id'];
      final Object? deviceId = row['device_id'];
      final AdultSessionState? state = AdultSessionState.fromContractValue(
        row['state'],
      );
      final DateTime? issuedAt = _date(row['issued_at']);
      final Object? lastSeenValue = row['last_seen_at'];
      final DateTime? lastSeenAt = lastSeenValue == null
          ? null
          : _date(lastSeenValue);
      final DateTime? expiresAt = _date(row['expires_at']);
      final Object? authorizationVersion = row['authorization_version'];
      final Object? version = row['version'];
      if (sessionId is! String ||
          !_uuidPattern.hasMatch(sessionId) ||
          (deviceId != null &&
              (deviceId is! String || !_uuidPattern.hasMatch(deviceId))) ||
          state == null ||
          issuedAt == null ||
          (lastSeenValue != null && lastSeenAt == null) ||
          expiresAt == null ||
          authorizationVersion is! int ||
          authorizationVersion < 1 ||
          version is! int ||
          version < 1 ||
          expiresAt.isBefore(issuedAt)) {
        return null;
      }
      sessions.add(
        AdultSessionSummary(
          sessionId: sessionId,
          deviceId: deviceId as String?,
          state: state,
          issuedAtUtc: issuedAt,
          lastSeenAtUtc: lastSeenAt,
          expiresAtUtc: expiresAt,
          authorizationVersion: authorizationVersion,
          version: version,
          isCurrentSession: sessionId == currentSessionId,
        ),
      );
    }
    if (sessions
            .map((AdultSessionSummary session) => session.sessionId)
            .toSet()
            .length !=
        sessions.length) {
      return null;
    }
    sessions.sort((AdultSessionSummary left, AdultSessionSummary right) {
      if (left.isCurrentSession != right.isCurrentSession) {
        return left.isCurrentSession ? -1 : 1;
      }
      final DateTime leftSeen = left.lastSeenAtUtc ?? left.issuedAtUtc;
      final DateTime rightSeen = right.lastSeenAtUtc ?? right.issuedAtUtc;
      return rightSeen.compareTo(leftSeen);
    });
    return sessions;
  }

  static _MappedFailure _mapHttpFailure(int statusCode, String? errorCode) {
    if (errorCode == 'AUTH_RECENT_LOGIN_REQUIRED') {
      return const _MappedFailure(
        DeviceAccessDetailFailureReason.recentAuthenticationRequired,
        ApErrorCode.authorization,
      );
    }
    if (statusCode == 401 || errorCode == 'SESSION_REVOKED') {
      return const _MappedFailure(
        DeviceAccessDetailFailureReason.sessionExpired,
        ApErrorCode.authorization,
      );
    }
    if (statusCode == 403 || errorCode == 'SERVICE_PERMISSION_DENIED') {
      return const _MappedFailure(
        DeviceAccessDetailFailureReason.accessDenied,
        ApErrorCode.authorization,
      );
    }
    if (errorCode == 'DEVICE_ALREADY_REVOKED' ||
        errorCode == 'SESSION_ALREADY_REVOKED') {
      return const _MappedFailure(
        DeviceAccessDetailFailureReason.alreadyRevoked,
        ApErrorCode.conflict,
      );
    }
    if (errorCode == 'STALE_RESOURCE_VERSION') {
      return const _MappedFailure(
        DeviceAccessDetailFailureReason.staleVersion,
        ApErrorCode.conflict,
        retryable: true,
      );
    }
    if (errorCode == 'IDEMPOTENCY_KEY_REUSED') {
      return const _MappedFailure(
        DeviceAccessDetailFailureReason.idempotencyConflict,
        ApErrorCode.conflict,
      );
    }
    if (errorCode == 'AUDIT_WRITE_FAILED') {
      return const _MappedFailure(
        DeviceAccessDetailFailureReason.auditFailed,
        ApErrorCode.unavailable,
        retryable: true,
      );
    }
    if (statusCode == 408 ||
        statusCode == 425 ||
        statusCode == 429 ||
        statusCode == 502 ||
        statusCode == 504) {
      return const _MappedFailure(
        DeviceAccessDetailFailureReason.timeout,
        ApErrorCode.timeout,
        retryable: true,
      );
    }
    if (statusCode >= 500) {
      return const _MappedFailure(
        DeviceAccessDetailFailureReason.unavailable,
        ApErrorCode.unavailable,
        retryable: true,
      );
    }
    if (statusCode == 400 || statusCode == 422) {
      return const _MappedFailure(
        DeviceAccessDetailFailureReason.malformedProjection,
        ApErrorCode.validation,
      );
    }
    return const _MappedFailure(
      DeviceAccessDetailFailureReason.unknown,
      ApErrorCode.unknown,
    );
  }

  static DeviceAccessDetailFailureReason _mapClientFailure(ApFailure failure) =>
      switch (failure.code) {
        ApErrorCode.offline => DeviceAccessDetailFailureReason.offline,
        ApErrorCode.timeout => DeviceAccessDetailFailureReason.timeout,
        ApErrorCode.authorization =>
          DeviceAccessDetailFailureReason.sessionExpired,
        ApErrorCode.conflict => DeviceAccessDetailFailureReason.staleVersion,
        ApErrorCode.unavailable => DeviceAccessDetailFailureReason.unavailable,
        ApErrorCode.validation =>
          DeviceAccessDetailFailureReason.malformedProjection,
        ApErrorCode.unknown => DeviceAccessDetailFailureReason.unknown,
      };

  static DeviceAccessDetailFailureReason _fromDeviceListFailure(
    DeviceListFailureReason reason,
  ) => switch (reason) {
    DeviceListFailureReason.malformedProjection =>
      DeviceAccessDetailFailureReason.malformedProjection,
    DeviceListFailureReason.accessDenied =>
      DeviceAccessDetailFailureReason.accessDenied,
    DeviceListFailureReason.sessionExpired =>
      DeviceAccessDetailFailureReason.sessionExpired,
    DeviceListFailureReason.offline => DeviceAccessDetailFailureReason.offline,
    DeviceListFailureReason.timeout => DeviceAccessDetailFailureReason.timeout,
    DeviceListFailureReason.unavailable =>
      DeviceAccessDetailFailureReason.unavailable,
    DeviceListFailureReason.unknown => DeviceAccessDetailFailureReason.unknown,
  };

  static AdultDeviceSummary? _deviceById(
    List<AdultDeviceSummary> devices,
    String deviceId,
  ) {
    for (final AdultDeviceSummary device in devices) {
      if (device.deviceId == deviceId) {
        return device;
      }
    }
    return null;
  }

  static AdultSessionSummary? _sessionById(
    List<AdultSessionSummary> sessions,
    String sessionId,
  ) {
    for (final AdultSessionSummary session in sessions) {
      if (session.sessionId == sessionId) {
        return session;
      }
    }
    return null;
  }

  static AdultDeviceSummary? _deviceForSession(
    List<AdultDeviceSummary> devices,
    List<AdultSessionSummary> sessions,
    String sessionId,
  ) {
    final AdultSessionSummary? session = _sessionById(sessions, sessionId);
    final String? deviceId = session?.deviceId;
    return deviceId == null ? null : _deviceById(devices, deviceId);
  }

  static bool _validContext(DeviceAccessDetailContext context) =>
      _uuidPattern.hasMatch(context.targetId) &&
      (context.currentDeviceId == null ||
          _uuidPattern.hasMatch(context.currentDeviceId!)) &&
      (context.currentSessionId == null ||
          _uuidPattern.hasMatch(context.currentSessionId!)) &&
      (context.stepUpIntentId == null ||
          _uuidPattern.hasMatch(context.stepUpIntentId!));

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toUtc() : null;

  static Map<String, Object?>? _strictObject(
    Object? value,
    Set<String> fields,
  ) {
    if (value is! Map ||
        value.keys.any((Object? key) => key is! String) ||
        value.keys.cast<String>().any((String key) => !fields.contains(key))) {
      return null;
    }
    return <String, Object?>{
      for (final MapEntry<Object?, Object?> entry in value.entries)
        entry.key as String: entry.value,
    };
  }

  static String? _errorCode(Object? value) {
    if (value is! Map ||
        value.keys.any((Object? key) => key is! String) ||
        value['code'] is! String) {
      return null;
    }
    return value['code']! as String;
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

  static DeviceAccessDetailLoadFailed _loadFailure(
    DeviceAccessDetailLoadRequest request,
    DeviceAccessDetailFailureReason reason,
    ApErrorCode code,
    String message, {
    bool retryable = false,
  }) => DeviceAccessDetailLoadFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable: retryable,
      correlationId: request.correlationId,
    ),
  );

  static DeviceAccessRevokeFailed _revokeFailure(
    DeviceAccessRevokeRequest request,
    DeviceAccessDetailFailureReason reason,
    ApErrorCode code,
    String message, {
    bool retryable = false,
  }) => DeviceAccessRevokeFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable: retryable,
      correlationId: request.correlationId,
    ),
  );

  static const Set<String> _sessionFields = <String>{
    'session_id',
    'device_id',
    'state',
    'issued_at',
    'last_seen_at',
    'expires_at',
    'authorization_version',
    'version',
  };
  static const Set<String> _revokeResultFields = <String>{
    'resource_id',
    'version',
    'authorization_version',
  };
  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-'
    r'[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  );

  static DateTime _utcNow() => DateTime.now().toUtc();
}

final class RuntimeConfiguredDeviceAccessDetailGateway
    implements DeviceAccessDetailGateway {
  RuntimeConfiguredDeviceAccessDetailGateway({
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
  Future<CoreApiDeviceAccessDetailGateway>? _gateway;

  @override
  Future<DeviceAccessDetailLoadResult> load(
    DeviceAccessDetailLoadRequest request,
  ) async {
    try {
      return await (await _gatewayValue()).load(request);
    } on Object {
      _gateway = null;
      return DeviceAccessDetailLoadFailed(
        reason: DeviceAccessDetailFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'device-access-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }

  @override
  Future<DeviceAccessRevokeResult> revoke(
    DeviceAccessRevokeRequest request,
  ) async {
    try {
      return await (await _gatewayValue()).revoke(request);
    } on Object {
      _gateway = null;
      return DeviceAccessRevokeFailed(
        reason: DeviceAccessDetailFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'device-access-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }

  Future<CoreApiDeviceAccessDetailGateway> _gatewayValue() =>
      _gateway ??= _buildGateway();

  Future<CoreApiDeviceAccessDetailGateway> _buildGateway() async {
    final ApRuntimeConfig config = await _configLoader.load();
    _validator.validate(config);
    return CoreApiDeviceAccessDetailGateway(
      client: ApJsonApiClient(
        baseUrl: config.endpoint.apiBaseUrl,
        authInterceptor: ApBearerAuthInterceptor(_tokenProvider),
        transport: _transportFactory(),
      ),
    );
  }
}

final class SyntheticDeviceAccessDetailGateway
    implements DeviceAccessDetailGateway {
  const SyntheticDeviceAccessDetailGateway({
    this.latency = const Duration(milliseconds: 180),
  });

  final Duration latency;

  @override
  Future<DeviceAccessDetailLoadResult> load(
    DeviceAccessDetailLoadRequest request,
  ) async {
    await Future<void>.delayed(latency);
    if (!CoreApiDeviceAccessDetailGateway._validContext(request.context)) {
      return DeviceAccessDetailLoadFailed(
        reason: DeviceAccessDetailFailureReason.invalidContext,
        failure: ApFailure(
          code: ApErrorCode.validation,
          message: 'device-access-route-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
    final DeviceListGatewayResult deviceResult =
        await const SyntheticDeviceListGateway(latency: Duration.zero).load(
          DeviceListRequest(
            context: DeviceListContext(
              currentDeviceId: request.context.currentDeviceId,
              canManageDevices: request.context.canRevoke,
            ),
            correlationId: request.correlationId,
          ),
        );
    final DeviceListSnapshot devices =
        (deviceResult as DeviceListGatewaySucceeded).snapshot;
    final List<AdultSessionSummary> sessions = _syntheticSessions(
      request.context.currentSessionId,
    );
    final AdultDeviceSummary? device =
        request.context.targetKind == DeviceAccessTargetKind.device
        ? CoreApiDeviceAccessDetailGateway._deviceById(
            devices.devices,
            request.context.targetId,
          )
        : CoreApiDeviceAccessDetailGateway._deviceForSession(
            devices.devices,
            sessions,
            request.context.targetId,
          );
    final AdultSessionSummary? session =
        request.context.targetKind == DeviceAccessTargetKind.session
        ? CoreApiDeviceAccessDetailGateway._sessionById(
            sessions,
            request.context.targetId,
          )
        : null;
    if ((request.context.targetKind == DeviceAccessTargetKind.device &&
            device == null) ||
        (request.context.targetKind == DeviceAccessTargetKind.session &&
            session == null)) {
      return DeviceAccessDetailLoadFailed(
        reason: DeviceAccessDetailFailureReason.accessDenied,
        failure: ApFailure(
          code: ApErrorCode.authorization,
          message: 'device-access-target-unavailable',
          correlationId: request.correlationId,
        ),
      );
    }
    return DeviceAccessDetailLoadSucceeded(
      DeviceAccessDetailSnapshot(
        context: request.context,
        device: device,
        session: session,
        linkedSessions: List<AdultSessionSummary>.unmodifiable(
          request.context.targetKind == DeviceAccessTargetKind.device
              ? sessions.where(
                  (AdultSessionSummary item) =>
                      item.deviceId == request.context.targetId,
                )
              : <AdultSessionSummary>[session!],
        ),
        updatedAtUtc: _updatedAt,
      ),
    );
  }

  @override
  Future<DeviceAccessRevokeResult> revoke(
    DeviceAccessRevokeRequest request,
  ) async {
    await Future<void>.delayed(latency);
    return DeviceAccessRevokeSucceeded(
      DeviceAccessRevokeReceipt(
        targetKind: request.context.targetKind,
        resourceId: request.context.targetId,
        version: 2,
        authorizationVersion: request.expectedAuthorizationVersion + 1,
        wasCurrentTarget:
            request.context.targetKind == DeviceAccessTargetKind.device
            ? request.context.targetId == request.context.currentDeviceId
            : request.context.targetId == request.context.currentSessionId,
      ),
    );
  }

  static List<AdultSessionSummary> _syntheticSessions(
    String? currentSessionId,
  ) => <AdultSessionSummary>[
    AdultSessionSummary(
      sessionId: currentSessionId ?? '72000000-0000-4000-8000-000000000041',
      deviceId: '70000000-0000-4000-8000-000000000041',
      state: AdultSessionState.active,
      issuedAtUtc: DateTime.utc(2027, 7, 18, 1, 42),
      lastSeenAtUtc: DateTime.utc(2027, 7, 20, 1, 42),
      expiresAtUtc: DateTime.utc(2027, 8, 18, 1, 42),
      authorizationVersion: 3,
      version: 3,
      isCurrentSession: currentSessionId != null,
    ),
    AdultSessionSummary(
      sessionId: '72000000-0000-4000-8000-000000000042',
      deviceId: '70000000-0000-4000-8000-000000000042',
      state: AdultSessionState.active,
      issuedAtUtc: DateTime.utc(2027, 7, 10, 14, 15),
      lastSeenAtUtc: DateTime.utc(2027, 7, 19, 14, 15),
      expiresAtUtc: DateTime.utc(2027, 8, 10, 14, 15),
      authorizationVersion: 1,
      version: 1,
      isCurrentSession: false,
    ),
  ];

  static final DateTime _updatedAt = DateTime.utc(2027, 7, 20, 1, 42);
}

final class _MappedFailure {
  const _MappedFailure(this.reason, this.code, {this.retryable = false});

  final DeviceAccessDetailFailureReason reason;
  final ApErrorCode code;
  final bool retryable;
}
