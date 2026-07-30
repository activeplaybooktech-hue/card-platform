import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/identity/device_list/domain/device_list.dart';

final class CoreApiDeviceListGateway implements DeviceListGateway {
  const CoreApiDeviceListGateway({
    required ApApiClient client,
    DateTime Function()? clock,
  }) : _client = client,
       _clock = clock ?? _utcNow;

  final ApApiClient _client;
  final DateTime Function() _clock;

  @override
  Future<DeviceListGatewayResult> load(DeviceListRequest request) async {
    final String? currentDeviceId = request.context.currentDeviceId;
    if (currentDeviceId != null && !_uuidPattern.hasMatch(currentDeviceId)) {
      return _failure(
        request,
        reason: DeviceListFailureReason.malformedProjection,
        code: ApErrorCode.validation,
        message: 'device-list-context-invalid',
      );
    }
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.get,
        path: '/v1/me/devices',
        correlationId: request.correlationId,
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

  DeviceListGatewayResult _mapResponse(
    DeviceListRequest request,
    ApApiResponse<Object?> response,
  ) {
    final Map<String, Object?>? error = _objectMap(response.body);
    final String? errorCode = error?['code'] is String
        ? error!['code']! as String
        : null;
    if (response.statusCode == 200) {
      final List<AdultDeviceSummary>? devices = _devices(
        response.body,
        request.context.currentDeviceId,
      );
      if (devices == null) {
        return _failure(
          request,
          reason: DeviceListFailureReason.malformedProjection,
          code: ApErrorCode.unknown,
          message: 'device-list-response-invalid',
        );
      }
      return DeviceListGatewaySucceeded(
        DeviceListSnapshot(
          devices: List<AdultDeviceSummary>.unmodifiable(devices),
          updatedAtUtc: _clock().toUtc(),
          canManageDevices: request.context.canManageDevices,
        ),
      );
    }
    if (response.statusCode == 401) {
      return _failure(
        request,
        reason: DeviceListFailureReason.sessionExpired,
        code: ApErrorCode.authorization,
        message: errorCode ?? 'device-list-session-expired',
      );
    }
    if (response.statusCode == 403) {
      return _failure(
        request,
        reason: DeviceListFailureReason.accessDenied,
        code: ApErrorCode.authorization,
        message: errorCode ?? 'device-list-access-denied',
      );
    }
    if (response.statusCode == 408 ||
        response.statusCode == 425 ||
        response.statusCode == 502 ||
        response.statusCode == 504) {
      return _failure(
        request,
        reason: DeviceListFailureReason.timeout,
        code: ApErrorCode.timeout,
        message: errorCode ?? 'device-list-timeout',
        retryable: true,
      );
    }
    if (response.statusCode >= 500) {
      return _failure(
        request,
        reason: DeviceListFailureReason.unavailable,
        code: ApErrorCode.unavailable,
        message: errorCode ?? 'device-list-unavailable',
        retryable: true,
      );
    }
    return _failure(
      request,
      reason: DeviceListFailureReason.unknown,
      code: ApErrorCode.unknown,
      message: errorCode ?? 'device-list-rejected',
    );
  }

  DeviceListGatewayResult _mapClientFailure(
    DeviceListRequest request,
    ApFailure failure,
  ) => DeviceListGatewayFailed(
    reason: switch (failure.code) {
      ApErrorCode.offline => DeviceListFailureReason.offline,
      ApErrorCode.timeout => DeviceListFailureReason.timeout,
      ApErrorCode.authorization => DeviceListFailureReason.sessionExpired,
      ApErrorCode.unavailable => DeviceListFailureReason.unavailable,
      ApErrorCode.conflict ||
      ApErrorCode.validation ||
      ApErrorCode.unknown => DeviceListFailureReason.unknown,
    },
    failure: ApFailure(
      code: failure.code,
      message: failure.message,
      retryable: failure.retryable,
      correlationId: failure.correlationId ?? request.correlationId,
    ),
  );

  List<AdultDeviceSummary>? _devices(Object? body, String? currentDeviceId) {
    if (body is! List) {
      return null;
    }
    final List<AdultDeviceSummary> devices = <AdultDeviceSummary>[];
    for (final Object? value in body) {
      final Map<String, Object?>? row = _objectMap(value);
      if (row == null ||
          row.keys.any((String key) => !_deviceFields.contains(key))) {
        return null;
      }
      final Object? deviceId = row['device_id'];
      final Object? displayName = row['display_name'];
      final AdultDevicePlatform? platform =
          AdultDevicePlatform.fromContractValue(row['platform']);
      final Object? appVersion = row['app_version'];
      final AdultDeviceTrustState? trustState =
          AdultDeviceTrustState.fromContractValue(row['trust_state']);
      final Object? lastSeenAt = row['last_seen_at'];
      final Object? version = row['version'];
      final Object? authorizationVersion = row['authorization_version'];
      final DateTime? parsedLastSeenAt = lastSeenAt == null
          ? null
          : lastSeenAt is String
          ? DateTime.tryParse(lastSeenAt)?.toUtc()
          : null;
      if (deviceId is! String ||
          !_uuidPattern.hasMatch(deviceId) ||
          (displayName != null &&
              (displayName is! String || displayName.length > 80)) ||
          platform == null ||
          (appVersion != null &&
              (appVersion is! String || appVersion.length > 40)) ||
          trustState == null ||
          (lastSeenAt != null || row.containsKey('last_seen_at')) &&
              lastSeenAt != null &&
              parsedLastSeenAt == null ||
          version is! int ||
          version < 1 ||
          authorizationVersion is! int ||
          authorizationVersion < 1) {
        return null;
      }
      devices.add(
        AdultDeviceSummary(
          deviceId: deviceId,
          displayName: displayName as String?,
          platform: platform,
          appVersion: appVersion as String?,
          trustState: trustState,
          lastSeenAtUtc: parsedLastSeenAt,
          version: version,
          authorizationVersion: authorizationVersion,
          isCurrentDevice: deviceId == currentDeviceId,
        ),
      );
    }
    if (devices
            .map((AdultDeviceSummary device) => device.deviceId)
            .toSet()
            .length !=
        devices.length) {
      return null;
    }
    devices.sort((AdultDeviceSummary left, AdultDeviceSummary right) {
      if (left.isCurrentDevice != right.isCurrentDevice) {
        return left.isCurrentDevice ? -1 : 1;
      }
      if (left.isRevoked != right.isRevoked) {
        return left.isRevoked ? 1 : -1;
      }
      final DateTime leftSeen =
          left.lastSeenAtUtc ?? DateTime.fromMillisecondsSinceEpoch(0);
      final DateTime rightSeen =
          right.lastSeenAtUtc ?? DateTime.fromMillisecondsSinceEpoch(0);
      final int recentFirst = rightSeen.compareTo(leftSeen);
      return recentFirst != 0
          ? recentFirst
          : left.deviceId.compareTo(right.deviceId);
    });
    return devices;
  }

  DeviceListGatewayFailed _failure(
    DeviceListRequest request, {
    required DeviceListFailureReason reason,
    required ApErrorCode code,
    required String message,
    bool retryable = false,
  }) => DeviceListGatewayFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable: retryable,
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

  static const Set<String> _deviceFields = <String>{
    'device_id',
    'display_name',
    'platform',
    'app_version',
    'trust_state',
    'last_seen_at',
    'version',
    'authorization_version',
  };
  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-'
    r'[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  );

  static DateTime _utcNow() => DateTime.now().toUtc();
}

final class RuntimeConfiguredDeviceListGateway implements DeviceListGateway {
  RuntimeConfiguredDeviceListGateway({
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
  Future<CoreApiDeviceListGateway>? _gateway;

  @override
  Future<DeviceListGatewayResult> load(DeviceListRequest request) async {
    try {
      final CoreApiDeviceListGateway gateway = await (_gateway ??=
          _buildGateway());
      return await gateway.load(request);
    } on Object {
      _gateway = null;
      return DeviceListGatewayFailed(
        reason: DeviceListFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'device-list-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }

  Future<CoreApiDeviceListGateway> _buildGateway() async {
    final ApRuntimeConfig config = await _configLoader.load();
    _validator.validate(config);
    return CoreApiDeviceListGateway(
      client: ApJsonApiClient(
        baseUrl: config.endpoint.apiBaseUrl,
        authInterceptor: ApBearerAuthInterceptor(_tokenProvider),
        transport: _transportFactory(),
      ),
    );
  }
}

final class SyntheticDeviceListGateway implements DeviceListGateway {
  const SyntheticDeviceListGateway({
    this.latency = const Duration(milliseconds: 180),
  });

  final Duration latency;

  @override
  Future<DeviceListGatewayResult> load(DeviceListRequest request) async {
    await Future<void>.delayed(latency);
    return DeviceListGatewaySucceeded(
      DeviceListSnapshot(
        devices: <AdultDeviceSummary>[
          AdultDeviceSummary(
            deviceId:
                request.context.currentDeviceId ??
                '70000000-0000-4000-8000-000000000041',
            displayName: 'Điện thoại của An',
            platform: AdultDevicePlatform.android,
            appVersion: '1.1.0',
            trustState: AdultDeviceTrustState.trusted,
            lastSeenAtUtc: _currentLastSeen,
            version: 3,
            authorizationVersion: 3,
            isCurrentDevice: request.context.currentDeviceId != null,
          ),
          AdultDeviceSummary(
            deviceId: '70000000-0000-4000-8000-000000000042',
            displayName: 'Máy tính gia đình',
            platform: AdultDevicePlatform.web,
            appVersion: '1.1.0',
            trustState: AdultDeviceTrustState.untrusted,
            lastSeenAtUtc: _otherLastSeen,
            version: 1,
            authorizationVersion: 1,
            isCurrentDevice: false,
          ),
          AdultDeviceSummary(
            deviceId: '70000000-0000-4000-8000-000000000043',
            displayName: 'Máy tính bảng',
            platform: AdultDevicePlatform.ios,
            appVersion: '1.1.0',
            trustState: AdultDeviceTrustState.trusted,
            lastSeenAtUtc: _tabletLastSeen,
            version: 2,
            authorizationVersion: 2,
            isCurrentDevice: false,
          ),
        ],
        updatedAtUtc: _updatedAt,
        canManageDevices: request.context.canManageDevices,
      ),
    );
  }

  static final DateTime _currentLastSeen = DateTime.utc(2027, 7, 20, 1, 42);
  static final DateTime _otherLastSeen = DateTime.utc(2027, 7, 19, 14, 15);
  static final DateTime _tabletLastSeen = DateTime.utc(2027, 7, 14, 11, 20);
  static final DateTime _updatedAt = DateTime.utc(2027, 7, 20, 1, 42);
}
