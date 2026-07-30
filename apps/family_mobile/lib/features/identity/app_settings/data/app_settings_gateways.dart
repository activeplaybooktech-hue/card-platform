import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/identity/app_settings/domain/app_settings.dart';

/// Production-safe boundary while preference persistence, synchronization,
/// analytics consent and notification permission contracts are unresolved.
final class UnavailableAppSettingsGateway implements AppSettingsGateway {
  const UnavailableAppSettingsGateway();

  @override
  Future<AppSettingsLoadResult> load(AppSettingsLoadRequest request) async =>
      AppSettingsLoadFailed(
        reason: AppSettingsFailureReason.contractUnavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'app-settings-contract-unavailable',
          correlationId: request.correlationId,
        ),
      );

  @override
  Future<SaveAppSettingsResult> save(SaveAppSettingsRequest request) async =>
      SaveAppSettingsFailed(
        reason: AppSettingsFailureReason.contractUnavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'app-settings-command-unavailable',
          correlationId: request.correlationId,
        ),
      );
}

final class CoreApiAppSettingsGateway implements AppSettingsGateway {
  const CoreApiAppSettingsGateway({required ApApiClient client})
    : _client = client;

  final ApApiClient _client;

  @override
  Future<AppSettingsLoadResult> load(AppSettingsLoadRequest request) async {
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.get,
        path: '/v1/me/preferences',
        correlationId: request.correlationId,
      ),
    );
    if (result case ApFailed<ApApiResponse<Object?>>(:final failure)) {
      return AppSettingsLoadFailed(
        reason: _transportReason(failure.code),
        failure: failure,
      );
    }
    final ApApiResponse<Object?> response =
        (result as ApSuccess<ApApiResponse<Object?>>).value;
    final AppSettingsSnapshot? snapshot = _snapshot(response.body);
    if (response.statusCode == 200 && snapshot != null) {
      return AppSettingsLoadSucceeded(snapshot);
    }
    return _loadFailure(request, response);
  }

  @override
  Future<SaveAppSettingsResult> save(SaveAppSettingsRequest request) async {
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.post,
        path: '/v1/me/preferences',
        correlationId: request.correlationId,
        idempotencyKey: request.idempotencyKey,
        body: <String, Object?>{
          'text_size':
              request.preferences.textSize == AppTextSizePreference.large
              ? 'LARGE'
              : 'STANDARD',
          'reduce_motion': request.preferences.reduceMotion,
          'captions': request.preferences.captions,
          'language':
              request.preferences.language == AppLanguagePreference.english
              ? 'EN'
              : 'VI',
          'data_saver': request.preferences.dataSaver,
          'expected_version': request.expectedVersion,
        },
      ),
    );
    if (result case ApFailed<ApApiResponse<Object?>>(:final failure)) {
      return SaveAppSettingsFailed(
        reason: _transportReason(failure.code),
        failure: failure,
      );
    }
    final ApApiResponse<Object?> response =
        (result as ApSuccess<ApApiResponse<Object?>>).value;
    final AppSettingsSnapshot? serverSnapshot = _snapshot(response.body);
    if (response.statusCode == 200 &&
        serverSnapshot != null &&
        serverSnapshot.version > request.expectedVersion) {
      return SaveAppSettingsSucceeded(
        AppSettingsSaveReceipt(
          snapshot: serverSnapshot.copyWith(
            preferences: serverSnapshot.preferences.copyWith(
              deviceNotifications: request.preferences.deviceNotifications,
            ),
          ),
        ),
      );
    }
    final Map<String, Object?>? body = _objectMap(response.body);
    final Object? codeValue = body?['code'];
    final String? code = codeValue is String ? codeValue : null;
    return SaveAppSettingsFailed(
      reason: _responseReason(response.statusCode, code),
      failure: ApFailure(
        code: _responseCode(response.statusCode),
        message: code ?? 'app-settings-save-rejected',
        retryable: response.statusCode >= 500,
        correlationId: request.correlationId,
      ),
    );
  }

  static AppSettingsSnapshot? _snapshot(Object? value) {
    final Map<String, Object?>? row = _objectMap(value);
    if (row == null) return null;
    final AppTextSizePreference? textSize = switch (row['text_size']) {
      'STANDARD' => AppTextSizePreference.standard,
      'LARGE' => AppTextSizePreference.large,
      _ => null,
    };
    final AppLanguagePreference? language = switch (row['language']) {
      'VI' => AppLanguagePreference.vietnamese,
      'EN' => AppLanguagePreference.english,
      _ => null,
    };
    final AppSettingsAccess? access = switch (row['access']) {
      'MANAGE' => AppSettingsAccess.manage,
      'READ_ONLY' => AppSettingsAccess.readOnly,
      _ => null,
    };
    final Object? reduceMotion = row['reduce_motion'];
    final Object? captions = row['captions'];
    final Object? dataSaver = row['data_saver'];
    final Object? version = row['version'];
    if (textSize == null ||
        language == null ||
        access == null ||
        reduceMotion is! bool ||
        captions is! bool ||
        dataSaver is! bool ||
        version is! int ||
        version < 1) {
      return null;
    }
    return AppSettingsSnapshot(
      version: version,
      access: access,
      preferences: AppSettingsPreferences(
        textSize: textSize,
        reduceMotion: reduceMotion,
        captions: captions,
        language: language,
        dataSaver: dataSaver,
        deviceNotifications: false,
      ),
      notificationPermission: DeviceNotificationPermission.notDetermined,
    );
  }

  static AppSettingsLoadFailed _loadFailure(
    AppSettingsLoadRequest request,
    ApApiResponse<Object?> response,
  ) {
    final Map<String, Object?>? body = _objectMap(response.body);
    final Object? codeValue = body?['code'];
    final String? code = codeValue is String ? codeValue : null;
    return AppSettingsLoadFailed(
      reason: response.statusCode == 200
          ? AppSettingsFailureReason.malformedProjection
          : _responseReason(response.statusCode, code),
      failure: ApFailure(
        code: _responseCode(response.statusCode),
        message: code ?? 'app-settings-load-rejected',
        retryable: response.statusCode >= 500,
        correlationId: request.correlationId,
      ),
    );
  }

  static AppSettingsFailureReason _responseReason(
    int statusCode,
    String? code,
  ) {
    if (statusCode == 401) return AppSettingsFailureReason.sessionExpired;
    if (statusCode == 403) return AppSettingsFailureReason.accessDenied;
    if (code == 'IDEMPOTENCY_KEY_REUSED') {
      return AppSettingsFailureReason.idempotencyConflict;
    }
    if (statusCode == 409) return AppSettingsFailureReason.staleVersion;
    if (code == 'AUDIT_WRITE_FAILED') {
      return AppSettingsFailureReason.auditFailed;
    }
    if (statusCode >= 500) return AppSettingsFailureReason.unavailable;
    return AppSettingsFailureReason.unknown;
  }

  static AppSettingsFailureReason _transportReason(ApErrorCode code) =>
      switch (code) {
        ApErrorCode.offline => AppSettingsFailureReason.offline,
        ApErrorCode.timeout => AppSettingsFailureReason.timeout,
        ApErrorCode.authorization => AppSettingsFailureReason.sessionExpired,
        ApErrorCode.unavailable => AppSettingsFailureReason.unavailable,
        _ => AppSettingsFailureReason.unknown,
      };

  static ApErrorCode _responseCode(int statusCode) =>
      statusCode == 401 || statusCode == 403
      ? ApErrorCode.authorization
      : statusCode == 409
      ? ApErrorCode.conflict
      : statusCode >= 500
      ? ApErrorCode.unavailable
      : ApErrorCode.unknown;

  static Map<String, Object?>? _objectMap(Object? value) {
    if (value is! Map) return null;
    return <String, Object?>{
      for (final MapEntry<Object?, Object?> entry in value.entries)
        if (entry.key is String) entry.key as String: entry.value,
    };
  }
}

final class RuntimeConfiguredAppSettingsGateway implements AppSettingsGateway {
  RuntimeConfiguredAppSettingsGateway({
    required ApRuntimeConfigLoader configLoader,
    required ApBearerTokenProvider tokenProvider,
    ApRuntimeConfigValidator validator = const ApRuntimeConfigValidator(),
  }) : _configLoader = configLoader,
       _tokenProvider = tokenProvider,
       _validator = validator;

  final ApRuntimeConfigLoader _configLoader;
  final ApBearerTokenProvider _tokenProvider;
  final ApRuntimeConfigValidator _validator;
  Future<CoreApiAppSettingsGateway>? _gateway;

  Future<CoreApiAppSettingsGateway> _build() async {
    final ApRuntimeConfig config = await _configLoader.load();
    _validator.validate(config);
    return CoreApiAppSettingsGateway(
      client: ApJsonApiClient(
        baseUrl: config.endpoint.apiBaseUrl,
        authInterceptor: ApBearerAuthInterceptor(_tokenProvider),
      ),
    );
  }

  @override
  Future<AppSettingsLoadResult> load(AppSettingsLoadRequest request) async {
    try {
      return await (await (_gateway ??= _build())).load(request);
    } on Object {
      _gateway = null;
      return AppSettingsLoadFailed(
        reason: AppSettingsFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'app-settings-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }

  @override
  Future<SaveAppSettingsResult> save(SaveAppSettingsRequest request) async {
    try {
      return await (await (_gateway ??= _build())).save(request);
    } on Object {
      _gateway = null;
      return SaveAppSettingsFailed(
        reason: AppSettingsFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'app-settings-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }
}

final class UnavailableDeviceNotificationPermissionGateway
    implements DeviceNotificationPermissionGateway {
  const UnavailableDeviceNotificationPermissionGateway();

  @override
  Future<DeviceNotificationPermissionResult> request() async =>
      const DeviceNotificationPermissionFailed(
        ApFailure(
          code: ApErrorCode.unavailable,
          message: 'device-notification-permission-unavailable',
        ),
      );
}

/// Mutable, in-memory development fixture. It never writes production data,
/// calls a notification provider or represents an approved synchronization
/// contract.
final class SyntheticAppSettingsGateway implements AppSettingsGateway {
  SyntheticAppSettingsGateway({
    this.latency = const Duration(milliseconds: 180),
    AppSettingsSnapshot initial = syntheticAppSettingsSnapshot,
  }) : _snapshot = initial;

  final Duration latency;
  AppSettingsSnapshot _snapshot;

  @override
  Future<AppSettingsLoadResult> load(AppSettingsLoadRequest request) async {
    await Future<void>.delayed(latency);
    return AppSettingsLoadSucceeded(_snapshot);
  }

  @override
  Future<SaveAppSettingsResult> save(SaveAppSettingsRequest request) async {
    await Future<void>.delayed(latency);
    if (request.expectedVersion != _snapshot.version) {
      return SaveAppSettingsFailed(
        reason: AppSettingsFailureReason.staleVersion,
        failure: ApFailure(
          code: ApErrorCode.conflict,
          message: 'app-settings-synthetic-version-conflict',
          correlationId: request.correlationId,
        ),
      );
    }
    _snapshot = _snapshot.copyWith(
      version: _snapshot.version + 1,
      preferences: request.preferences,
    );
    return SaveAppSettingsSucceeded(
      AppSettingsSaveReceipt(snapshot: _snapshot),
    );
  }
}

final class SyntheticDeviceNotificationPermissionGateway
    implements DeviceNotificationPermissionGateway {
  const SyntheticDeviceNotificationPermissionGateway({
    this.result = DeviceNotificationPermission.granted,
  });

  final DeviceNotificationPermission result;

  @override
  Future<DeviceNotificationPermissionResult> request() async =>
      DeviceNotificationPermissionResolved(result);
}
