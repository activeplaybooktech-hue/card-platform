import 'package:ap_foundation/ap_foundation.dart';

enum AdultDevicePlatform {
  ios,
  android,
  web;

  static AdultDevicePlatform? fromContractValue(Object? value) =>
      switch (value) {
        'IOS' => AdultDevicePlatform.ios,
        'ANDROID' => AdultDevicePlatform.android,
        'WEB' => AdultDevicePlatform.web,
        _ => null,
      };
}

enum AdultDeviceTrustState {
  untrusted,
  trustPending,
  trusted,
  revoked;

  static AdultDeviceTrustState? fromContractValue(Object? value) =>
      switch (value) {
        'UNTRUSTED' => AdultDeviceTrustState.untrusted,
        'TRUST_PENDING' => AdultDeviceTrustState.trustPending,
        'TRUSTED' => AdultDeviceTrustState.trusted,
        'REVOKED' => AdultDeviceTrustState.revoked,
        _ => null,
      };
}

final class DeviceListContext {
  const DeviceListContext({this.currentDeviceId, this.canManageDevices = true});

  /// Supplied by the authenticated installation boundary when available.
  ///
  /// OpenAPI 1.1 does not publish a current-device marker, so the list adapter
  /// must never infer this value from a name, platform, IP address, or location.
  final String? currentDeviceId;
  final bool canManageDevices;
}

final class AdultDeviceSummary {
  const AdultDeviceSummary({
    required this.deviceId,
    required this.platform,
    required this.trustState,
    required this.version,
    required this.authorizationVersion,
    required this.isCurrentDevice,
    this.displayName,
    this.appVersion,
    this.lastSeenAtUtc,
  });

  final String deviceId;
  final String? displayName;
  final AdultDevicePlatform platform;
  final String? appVersion;
  final AdultDeviceTrustState trustState;
  final DateTime? lastSeenAtUtc;
  final int version;
  final int authorizationVersion;
  final bool isCurrentDevice;

  bool get isRevoked => trustState == AdultDeviceTrustState.revoked;
  bool get needsReview =>
      trustState == AdultDeviceTrustState.untrusted ||
      trustState == AdultDeviceTrustState.trustPending;
}

final class DeviceListSnapshot {
  const DeviceListSnapshot({
    required this.devices,
    required this.updatedAtUtc,
    required this.canManageDevices,
  });

  final List<AdultDeviceSummary> devices;
  final DateTime updatedAtUtc;
  final bool canManageDevices;

  AdultDeviceSummary? get currentDevice {
    for (final AdultDeviceSummary device in devices) {
      if (device.isCurrentDevice) {
        return device;
      }
    }
    return null;
  }

  AdultDeviceSummary? get firstDeviceNeedingReview {
    for (final AdultDeviceSummary device in devices) {
      if (!device.isCurrentDevice && !device.isRevoked && device.needsReview) {
        return device;
      }
    }
    for (final AdultDeviceSummary device in devices) {
      if (!device.isCurrentDevice && !device.isRevoked) {
        return device;
      }
    }
    return currentDevice;
  }

  int get activeDeviceCount =>
      devices.where((AdultDeviceSummary device) => !device.isRevoked).length;
}

final class DeviceListRequest {
  const DeviceListRequest({required this.context, required this.correlationId});

  final DeviceListContext context;
  final ApCorrelationId correlationId;
}

enum DeviceListFailureReason {
  accessDenied,
  sessionExpired,
  offline,
  timeout,
  unavailable,
  malformedProjection,
  unknown,
}

sealed class DeviceListGatewayResult {
  const DeviceListGatewayResult();
}

final class DeviceListGatewaySucceeded extends DeviceListGatewayResult {
  const DeviceListGatewaySucceeded(this.snapshot);

  final DeviceListSnapshot snapshot;
}

final class DeviceListGatewayFailed extends DeviceListGatewayResult {
  const DeviceListGatewayFailed({required this.reason, required this.failure});

  final DeviceListFailureReason reason;
  final ApFailure failure;
}

abstract interface class DeviceListGateway {
  Future<DeviceListGatewayResult> load(DeviceListRequest request);
}
