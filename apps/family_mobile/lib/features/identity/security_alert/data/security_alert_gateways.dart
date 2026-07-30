import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/identity/security_alert/domain/security_alert.dart';

/// Production-safe boundary while the alert projection, taxonomy, command
/// permission and delivery-channel contracts remain unapproved.
final class UnavailableSecurityAlertGateway implements SecurityAlertGateway {
  const UnavailableSecurityAlertGateway();

  @override
  Future<SecurityAlertLoadResult> load(
    SecurityAlertLoadRequest request,
  ) async => SecurityAlertLoadFailed(
    reason: SecurityAlertFailureReason.contractUnavailable,
    failure: ApFailure(
      code: ApErrorCode.unavailable,
      message: 'security-alert-contract-unavailable',
      correlationId: request.correlationId,
    ),
  );

  @override
  Future<AcknowledgeSecurityAlertResult> acknowledge(
    AcknowledgeSecurityAlertRequest request,
  ) async => AcknowledgeSecurityAlertFailed(
    reason: SecurityAlertFailureReason.contractUnavailable,
    failure: ApFailure(
      code: ApErrorCode.unavailable,
      message: 'security-alert-command-unavailable',
      correlationId: request.correlationId,
    ),
  );
}

final class CoreApiSecurityAlertGateway implements SecurityAlertGateway {
  const CoreApiSecurityAlertGateway({required ApApiClient client})
    : _client = client;

  final ApApiClient _client;

  @override
  Future<SecurityAlertLoadResult> load(SecurityAlertLoadRequest request) async {
    if (!isValidSecurityAlertReference(request.context.alertId)) {
      return _loadFailure(
        request,
        SecurityAlertFailureReason.invalidContext,
        ApErrorCode.validation,
        'security-alert-context-invalid',
      );
    }
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.get,
        path: '/v1/me/security-alerts/${request.context.alertId}',
        correlationId: request.correlationId,
      ),
    );
    if (result case ApFailed<ApApiResponse<Object?>>(:final failure)) {
      return SecurityAlertLoadFailed(
        reason: _transportReason(failure.code),
        failure: failure,
      );
    }
    final ApApiResponse<Object?> response =
        (result as ApSuccess<ApApiResponse<Object?>>).value;
    final SecurityAlertSnapshot? snapshot = _snapshot(response.body);
    if (response.statusCode == 200 && snapshot != null) {
      return SecurityAlertLoadSucceeded(snapshot);
    }
    return _loadFailureFromResponse(request, response);
  }

  @override
  Future<AcknowledgeSecurityAlertResult> acknowledge(
    AcknowledgeSecurityAlertRequest request,
  ) async {
    if (!isValidSecurityAlertReference(request.alertId) ||
        request.expectedVersion < 1) {
      return _ackFailure(
        request,
        SecurityAlertFailureReason.invalidContext,
        ApErrorCode.validation,
        'security-alert-command-invalid',
      );
    }
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.post,
        path: '/v1/me/security-alerts/${request.alertId}/acknowledge',
        correlationId: request.correlationId,
        idempotencyKey: request.idempotencyKey,
        body: <String, Object?>{'expected_version': request.expectedVersion},
      ),
    );
    if (result case ApFailed<ApApiResponse<Object?>>(:final failure)) {
      return AcknowledgeSecurityAlertFailed(
        reason: _transportReason(failure.code),
        failure: failure,
      );
    }
    final ApApiResponse<Object?> response =
        (result as ApSuccess<ApApiResponse<Object?>>).value;
    final SecurityAlertSnapshot? snapshot = _snapshot(response.body);
    if (response.statusCode == 200 &&
        snapshot != null &&
        snapshot.alertId == request.alertId &&
        snapshot.seenAtUtc != null &&
        snapshot.version > request.expectedVersion) {
      return AcknowledgeSecurityAlertSucceeded(
        SecurityAlertAcknowledgementReceipt(
          alertId: snapshot.alertId,
          version: snapshot.version,
          seenAtUtc: snapshot.seenAtUtc!,
        ),
      );
    }
    final Map<String, Object?>? body = _objectMap(response.body);
    final Object? codeValue = body?['code'];
    final String? code = codeValue is String ? codeValue : null;
    return _ackFailure(
      request,
      _responseReason(response.statusCode, code),
      _responseCode(response.statusCode),
      code ?? 'security-alert-command-rejected',
    );
  }

  static SecurityAlertSnapshot? _snapshot(Object? value) {
    final Map<String, Object?>? row = _objectMap(value);
    if (row == null) {
      return null;
    }
    final Object? alertId = row['alert_id'];
    final Object? deviceId = row['device_id'];
    final SecurityAlertDevicePlatform? platform =
        switch (row['device_platform']) {
          'ANDROID' => SecurityAlertDevicePlatform.android,
          'IOS' => SecurityAlertDevicePlatform.ios,
          'WEB' => SecurityAlertDevicePlatform.web,
          _ => null,
        };
    final Object? occurredAt = row['occurred_at'];
    final Object? observedAt = row['observed_at'];
    final Object? seenAt = row['seen_at'];
    final Object? version = row['version'];
    final SecurityAlertAccess? access = switch (row['access']) {
      'MANAGE' => SecurityAlertAccess.manage,
      'READ_ONLY' => SecurityAlertAccess.readOnly,
      _ => null,
    };
    final DateTime? occurred = occurredAt is String
        ? DateTime.tryParse(occurredAt)?.toUtc()
        : null;
    final DateTime? observed = observedAt is String
        ? DateTime.tryParse(observedAt)?.toUtc()
        : null;
    final DateTime? seen = seenAt == null
        ? null
        : seenAt is String
        ? DateTime.tryParse(seenAt)?.toUtc()
        : null;
    if (alertId is! String ||
        !isValidSecurityAlertReference(alertId) ||
        row['alert_type'] != 'NEW_DEVICE' ||
        row['channel'] != 'IN_APP' ||
        deviceId is! String ||
        !isValidSecurityAlertReference(deviceId) ||
        platform == null ||
        occurred == null ||
        observed == null ||
        (seenAt != null && seen == null) ||
        version is! int ||
        version < 1 ||
        access == null) {
      return null;
    }
    return SecurityAlertSnapshot(
      alertId: alertId,
      version: version,
      deviceId: deviceId,
      devicePlatform: platform,
      occurredAtUtc: occurred,
      observedAtUtc: observed,
      seenAtUtc: seen,
      access: access,
    );
  }

  static SecurityAlertLoadResult _loadFailureFromResponse(
    SecurityAlertLoadRequest request,
    ApApiResponse<Object?> response,
  ) {
    final Map<String, Object?>? body = _objectMap(response.body);
    final Object? codeValue = body?['code'];
    final String? code = codeValue is String ? codeValue : null;
    return _loadFailure(
      request,
      response.statusCode == 200
          ? SecurityAlertFailureReason.malformedProjection
          : _responseReason(response.statusCode, code),
      _responseCode(response.statusCode),
      code ?? 'security-alert-load-rejected',
    );
  }

  static SecurityAlertFailureReason _responseReason(
    int statusCode,
    String? code,
  ) {
    if (statusCode == 401) return SecurityAlertFailureReason.sessionExpired;
    if (statusCode == 403) return SecurityAlertFailureReason.accessDenied;
    if (statusCode == 404) return SecurityAlertFailureReason.notFound;
    if (code == 'IDEMPOTENCY_KEY_REUSED') {
      return SecurityAlertFailureReason.idempotencyConflict;
    }
    if (statusCode == 409) return SecurityAlertFailureReason.staleVersion;
    if (code == 'AUDIT_WRITE_FAILED') {
      return SecurityAlertFailureReason.auditFailed;
    }
    if (statusCode >= 500) return SecurityAlertFailureReason.unavailable;
    return SecurityAlertFailureReason.unknown;
  }

  static SecurityAlertFailureReason _transportReason(ApErrorCode code) =>
      switch (code) {
        ApErrorCode.offline => SecurityAlertFailureReason.offline,
        ApErrorCode.timeout => SecurityAlertFailureReason.timeout,
        ApErrorCode.authorization => SecurityAlertFailureReason.sessionExpired,
        ApErrorCode.unavailable => SecurityAlertFailureReason.unavailable,
        _ => SecurityAlertFailureReason.unknown,
      };

  static ApErrorCode _responseCode(int statusCode) =>
      statusCode == 401 || statusCode == 403
      ? ApErrorCode.authorization
      : statusCode == 409
      ? ApErrorCode.conflict
      : statusCode >= 500
      ? ApErrorCode.unavailable
      : ApErrorCode.unknown;

  static SecurityAlertLoadFailed _loadFailure(
    SecurityAlertLoadRequest request,
    SecurityAlertFailureReason reason,
    ApErrorCode code,
    String message,
  ) => SecurityAlertLoadFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable:
          reason == SecurityAlertFailureReason.timeout ||
          reason == SecurityAlertFailureReason.unavailable,
      correlationId: request.correlationId,
    ),
  );

  static AcknowledgeSecurityAlertFailed _ackFailure(
    AcknowledgeSecurityAlertRequest request,
    SecurityAlertFailureReason reason,
    ApErrorCode code,
    String message,
  ) => AcknowledgeSecurityAlertFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable:
          reason == SecurityAlertFailureReason.timeout ||
          reason == SecurityAlertFailureReason.unavailable,
      correlationId: request.correlationId,
    ),
  );

  static Map<String, Object?>? _objectMap(Object? value) {
    if (value is! Map) return null;
    return <String, Object?>{
      for (final MapEntry<Object?, Object?> entry in value.entries)
        if (entry.key is String) entry.key as String: entry.value,
    };
  }
}

final class RuntimeConfiguredSecurityAlertGateway
    implements SecurityAlertGateway {
  RuntimeConfiguredSecurityAlertGateway({
    required ApRuntimeConfigLoader configLoader,
    required ApBearerTokenProvider tokenProvider,
    ApRuntimeConfigValidator validator = const ApRuntimeConfigValidator(),
  }) : _configLoader = configLoader,
       _tokenProvider = tokenProvider,
       _validator = validator;

  final ApRuntimeConfigLoader _configLoader;
  final ApBearerTokenProvider _tokenProvider;
  final ApRuntimeConfigValidator _validator;
  Future<CoreApiSecurityAlertGateway>? _gateway;

  Future<CoreApiSecurityAlertGateway> _build() async {
    final ApRuntimeConfig config = await _configLoader.load();
    _validator.validate(config);
    return CoreApiSecurityAlertGateway(
      client: ApJsonApiClient(
        baseUrl: config.endpoint.apiBaseUrl,
        authInterceptor: ApBearerAuthInterceptor(_tokenProvider),
      ),
    );
  }

  @override
  Future<SecurityAlertLoadResult> load(SecurityAlertLoadRequest request) async {
    try {
      return await (await (_gateway ??= _build())).load(request);
    } on Object {
      _gateway = null;
      return SecurityAlertLoadFailed(
        reason: SecurityAlertFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'security-alert-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }

  @override
  Future<AcknowledgeSecurityAlertResult> acknowledge(
    AcknowledgeSecurityAlertRequest request,
  ) async {
    try {
      return await (await (_gateway ??= _build())).acknowledge(request);
    } on Object {
      _gateway = null;
      return AcknowledgeSecurityAlertFailed(
        reason: SecurityAlertFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'security-alert-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }
}

/// Deterministic development fixture. It does not represent a released alert
/// taxonomy, notification provider, production projection or delivery channel.
final class SyntheticSecurityAlertGateway implements SecurityAlertGateway {
  const SyntheticSecurityAlertGateway({
    this.latency = const Duration(milliseconds: 180),
  });

  final Duration latency;

  @override
  Future<SecurityAlertLoadResult> load(SecurityAlertLoadRequest request) async {
    await Future<void>.delayed(latency);
    if (!isValidSecurityAlertReference(request.context.alertId)) {
      return SecurityAlertLoadFailed(
        reason: SecurityAlertFailureReason.invalidContext,
        failure: ApFailure(
          code: ApErrorCode.validation,
          message: 'security-alert-context-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
    return SecurityAlertLoadSucceeded(
      SecurityAlertSnapshot(
        alertId: request.context.alertId,
        version: 4,
        deviceId: _deviceId,
        devicePlatform: SecurityAlertDevicePlatform.android,
        occurredAtUtc: _occurredAtUtc,
        observedAtUtc: _observedAtUtc,
        access: SecurityAlertAccess.manage,
      ),
    );
  }

  @override
  Future<AcknowledgeSecurityAlertResult> acknowledge(
    AcknowledgeSecurityAlertRequest request,
  ) async {
    await Future<void>.delayed(latency);
    if (!isValidSecurityAlertReference(request.alertId) ||
        request.expectedVersion != 4) {
      return AcknowledgeSecurityAlertFailed(
        reason: SecurityAlertFailureReason.staleVersion,
        failure: ApFailure(
          code: ApErrorCode.conflict,
          message: 'security-alert-synthetic-version-conflict',
          correlationId: request.correlationId,
        ),
      );
    }
    return AcknowledgeSecurityAlertSucceeded(
      SecurityAlertAcknowledgementReceipt(
        alertId: request.alertId,
        version: 5,
        seenAtUtc: _seenAtUtc,
      ),
    );
  }
}

const String _deviceId = '70000000-0000-4000-8000-000000000042';
final DateTime _occurredAtUtc = DateTime.utc(2026, 7, 28, 9, 42);
final DateTime _observedAtUtc = DateTime.utc(2026, 7, 28, 9, 45);
final DateTime _seenAtUtc = DateTime.utc(2026, 7, 28, 9, 46);
