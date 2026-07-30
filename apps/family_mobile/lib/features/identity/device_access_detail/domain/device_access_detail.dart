import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/identity/device_list/domain/device_list.dart';

enum DeviceAccessTargetKind { device, session }

enum AdultSessionState {
  active,
  revoked,
  expired;

  static AdultSessionState? fromContractValue(Object? value) => switch (value) {
    'ACTIVE' => AdultSessionState.active,
    'REVOKED' => AdultSessionState.revoked,
    'EXPIRED' => AdultSessionState.expired,
    _ => null,
  };
}

final class DeviceAccessDetailContext {
  const DeviceAccessDetailContext({
    required this.targetKind,
    required this.targetId,
    this.currentDeviceId,
    this.currentSessionId,
    this.canRevoke = true,
    this.stepUpIntentId,
  });

  final DeviceAccessTargetKind targetKind;
  final String targetId;
  final String? currentDeviceId;
  final String? currentSessionId;
  final bool canRevoke;
  final String? stepUpIntentId;

  DeviceAccessDetailContext copyWithStepUpIntent(String intentId) =>
      DeviceAccessDetailContext(
        targetKind: targetKind,
        targetId: targetId,
        currentDeviceId: currentDeviceId,
        currentSessionId: currentSessionId,
        canRevoke: canRevoke,
        stepUpIntentId: intentId,
      );
}

final class AdultSessionSummary {
  const AdultSessionSummary({
    required this.sessionId,
    required this.deviceId,
    required this.state,
    required this.issuedAtUtc,
    required this.lastSeenAtUtc,
    required this.expiresAtUtc,
    required this.authorizationVersion,
    required this.version,
    required this.isCurrentSession,
  });

  final String sessionId;
  final String? deviceId;
  final AdultSessionState state;
  final DateTime issuedAtUtc;
  final DateTime? lastSeenAtUtc;
  final DateTime expiresAtUtc;
  final int authorizationVersion;
  final int version;
  final bool isCurrentSession;

  bool get isActive => state == AdultSessionState.active;
  bool get isTerminal => state != AdultSessionState.active;
}

final class DeviceAccessDetailSnapshot {
  const DeviceAccessDetailSnapshot({
    required this.context,
    required this.device,
    required this.session,
    required this.linkedSessions,
    required this.updatedAtUtc,
  });

  final DeviceAccessDetailContext context;
  final AdultDeviceSummary? device;
  final AdultSessionSummary? session;
  final List<AdultSessionSummary> linkedSessions;
  final DateTime updatedAtUtc;

  bool get isDeviceTarget =>
      context.targetKind == DeviceAccessTargetKind.device;

  bool get isCurrentTarget => isDeviceTarget
      ? device?.isCurrentDevice ?? false
      : session?.isCurrentSession ?? false;

  bool get isTerminal =>
      isDeviceTarget ? device?.isRevoked ?? true : session?.isTerminal ?? true;

  bool get canRevoke => context.canRevoke && !isTerminal;

  int get authorizationVersion => isDeviceTarget
      ? device!.authorizationVersion
      : session!.authorizationVersion;

  String? get displayName => device?.displayName;

  AdultDevicePlatform? get platform => device?.platform;

  DateTime? get lastSeenAtUtc =>
      isDeviceTarget ? device?.lastSeenAtUtc : session?.lastSeenAtUtc;

  String? get appVersion => device?.appVersion;
}

final class DeviceAccessDetailLoadRequest {
  const DeviceAccessDetailLoadRequest({
    required this.context,
    required this.correlationId,
  });

  final DeviceAccessDetailContext context;
  final ApCorrelationId correlationId;
}

final class DeviceAccessRevokeRequest {
  const DeviceAccessRevokeRequest({
    required this.context,
    required this.expectedAuthorizationVersion,
    required this.reasonCode,
    required this.correlationId,
    required this.idempotencyKey,
  });

  final DeviceAccessDetailContext context;
  final int expectedAuthorizationVersion;
  final String reasonCode;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

final class DeviceAccessRevokeReceipt {
  const DeviceAccessRevokeReceipt({
    required this.targetKind,
    required this.resourceId,
    required this.version,
    required this.authorizationVersion,
    required this.wasCurrentTarget,
  });

  final DeviceAccessTargetKind targetKind;
  final String resourceId;
  final int version;
  final int authorizationVersion;
  final bool wasCurrentTarget;
}

enum DeviceAccessDetailFailureReason {
  invalidContext,
  malformedProjection,
  accessDenied,
  recentAuthenticationRequired,
  sessionExpired,
  alreadyRevoked,
  staleVersion,
  idempotencyConflict,
  auditFailed,
  offline,
  timeout,
  unavailable,
  unknown,
}

sealed class DeviceAccessDetailLoadResult {
  const DeviceAccessDetailLoadResult();
}

final class DeviceAccessDetailLoadSucceeded
    extends DeviceAccessDetailLoadResult {
  const DeviceAccessDetailLoadSucceeded(this.snapshot);

  final DeviceAccessDetailSnapshot snapshot;
}

final class DeviceAccessDetailLoadFailed extends DeviceAccessDetailLoadResult {
  const DeviceAccessDetailLoadFailed({
    required this.reason,
    required this.failure,
  });

  final DeviceAccessDetailFailureReason reason;
  final ApFailure failure;
}

sealed class DeviceAccessRevokeResult {
  const DeviceAccessRevokeResult();
}

final class DeviceAccessRevokeSucceeded extends DeviceAccessRevokeResult {
  const DeviceAccessRevokeSucceeded(this.receipt);

  final DeviceAccessRevokeReceipt receipt;
}

final class DeviceAccessRevokeFailed extends DeviceAccessRevokeResult {
  const DeviceAccessRevokeFailed({required this.reason, required this.failure});

  final DeviceAccessDetailFailureReason reason;
  final ApFailure failure;
}

abstract interface class DeviceAccessDetailGateway {
  Future<DeviceAccessDetailLoadResult> load(
    DeviceAccessDetailLoadRequest request,
  );

  Future<DeviceAccessRevokeResult> revoke(DeviceAccessRevokeRequest request);
}
