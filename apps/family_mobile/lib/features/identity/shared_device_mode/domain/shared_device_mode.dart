import 'package:ap_foundation/ap_foundation.dart';

enum SharedDeviceModeState { adultReady, parentMode, disabled, revoked }

enum SharedDeviceModeAccess { configure, use, readOnly }

enum SharedDeviceModeTransition { enable, enterParent, exitParent, disable }

final class SharedDeviceModeContext {
  const SharedDeviceModeContext({
    required this.familyId,
    required this.deviceId,
    this.stepUpIntentId,
  });

  final String familyId;
  final String deviceId;

  /// Purpose-bound reference returned by F-053. It is never displayed or
  /// recorded in telemetry.
  final String? stepUpIntentId;

  SharedDeviceModeContext resumeWithStepUp(String intentId) =>
      SharedDeviceModeContext(
        familyId: familyId,
        deviceId: deviceId,
        stepUpIntentId: intentId,
      );
}

final class SharedDeviceModeSnapshot {
  const SharedDeviceModeSnapshot({
    required this.modeId,
    required this.familyId,
    required this.deviceId,
    required this.state,
    required this.parentInactivitySeconds,
    required this.access,
    required this.version,
    required this.authorizationVersion,
    required this.offlineAuthorizationAvailable,
    this.parentModeExpiresAtUtc,
    this.localSafeExitOnly = false,
  });

  final String modeId;
  final String familyId;
  final String deviceId;
  final SharedDeviceModeState state;
  final DateTime? parentModeExpiresAtUtc;
  final int parentInactivitySeconds;
  final SharedDeviceModeAccess access;
  final int version;
  final int authorizationVersion;

  /// The mobile v1 runtime never persists or consumes the opaque artifact.
  /// Presence is retained only to make fail-closed behavior explicit.
  final bool offlineAuthorizationAvailable;
  final bool localSafeExitOnly;

  bool get canConfigure => access == SharedDeviceModeAccess.configure;
  bool get canUse =>
      access == SharedDeviceModeAccess.configure ||
      access == SharedDeviceModeAccess.use;

  SharedDeviceModeSnapshot copyWith({
    SharedDeviceModeState? state,
    DateTime? parentModeExpiresAtUtc,
    bool clearParentModeExpiry = false,
    SharedDeviceModeAccess? access,
    int? version,
    int? authorizationVersion,
    bool? offlineAuthorizationAvailable,
    bool? localSafeExitOnly,
  }) => SharedDeviceModeSnapshot(
    modeId: modeId,
    familyId: familyId,
    deviceId: deviceId,
    state: state ?? this.state,
    parentModeExpiresAtUtc: clearParentModeExpiry
        ? null
        : parentModeExpiresAtUtc ?? this.parentModeExpiresAtUtc,
    parentInactivitySeconds: parentInactivitySeconds,
    access: access ?? this.access,
    version: version ?? this.version,
    authorizationVersion: authorizationVersion ?? this.authorizationVersion,
    offlineAuthorizationAvailable:
        offlineAuthorizationAvailable ?? this.offlineAuthorizationAvailable,
    localSafeExitOnly: localSafeExitOnly ?? this.localSafeExitOnly,
  );

  SharedDeviceModeSnapshot lockLocally() => SharedDeviceModeSnapshot(
    modeId: modeId,
    familyId: familyId,
    deviceId: deviceId,
    state: SharedDeviceModeState.adultReady,
    parentInactivitySeconds: parentInactivitySeconds,
    access: access,
    version: version,
    authorizationVersion: authorizationVersion,
    offlineAuthorizationAvailable: false,
    localSafeExitOnly: true,
  );
}

final class SharedDeviceModeLoadRequest {
  const SharedDeviceModeLoadRequest({
    required this.context,
    required this.correlationId,
  });

  final SharedDeviceModeContext context;
  final ApCorrelationId correlationId;
}

final class SharedDeviceModeCommandRequest {
  const SharedDeviceModeCommandRequest({
    required this.context,
    required this.transition,
    required this.correlationId,
    required this.idempotencyKey,
    this.expectedVersion,
  });

  final SharedDeviceModeContext context;
  final SharedDeviceModeTransition transition;
  final int? expectedVersion;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

final class SharedDeviceModeReceipt {
  const SharedDeviceModeReceipt({
    required this.transition,
    required this.snapshot,
  });

  final SharedDeviceModeTransition transition;
  final SharedDeviceModeSnapshot snapshot;
}

enum SharedDeviceModeFailureReason {
  invalidContext,
  malformedProjection,
  contractUnavailable,
  accessDenied,
  sessionExpired,
  recentAuthenticationRequired,
  notFound,
  noEligibleAdult,
  policyDenied,
  modeDisabled,
  stateConflict,
  staleVersion,
  idempotencyConflict,
  auditFailed,
  offline,
  timeout,
  unavailable,
  unknown,
}

sealed class SharedDeviceModeLoadResult {
  const SharedDeviceModeLoadResult();
}

final class SharedDeviceModeLoadSucceeded extends SharedDeviceModeLoadResult {
  const SharedDeviceModeLoadSucceeded(this.snapshot);

  final SharedDeviceModeSnapshot? snapshot;
}

final class SharedDeviceModeLoadFailed extends SharedDeviceModeLoadResult {
  const SharedDeviceModeLoadFailed({
    required this.reason,
    required this.failure,
  });

  final SharedDeviceModeFailureReason reason;
  final ApFailure failure;
}

sealed class SharedDeviceModeCommandResult {
  const SharedDeviceModeCommandResult();
}

final class SharedDeviceModeCommandSucceeded
    extends SharedDeviceModeCommandResult {
  const SharedDeviceModeCommandSucceeded(this.receipt);

  final SharedDeviceModeReceipt receipt;
}

final class SharedDeviceModeCommandFailed
    extends SharedDeviceModeCommandResult {
  const SharedDeviceModeCommandFailed({
    required this.reason,
    required this.failure,
  });

  final SharedDeviceModeFailureReason reason;
  final ApFailure failure;
}

abstract interface class SharedDeviceModeGateway {
  Future<SharedDeviceModeLoadResult> load(SharedDeviceModeLoadRequest request);

  Future<SharedDeviceModeCommandResult> submit(
    SharedDeviceModeCommandRequest request,
  );
}

bool isValidSharedDeviceReference(String value) => _uuidPattern.hasMatch(value);

final RegExp _uuidPattern = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-'
  r'[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
);

const SharedDeviceModeContext syntheticSharedDeviceModeContext =
    SharedDeviceModeContext(
      familyId: '40000000-0000-4000-8000-000000000055',
      deviceId: '70000000-0000-4000-8000-000000000055',
    );

final SharedDeviceModeSnapshot syntheticSharedDeviceModeSnapshot =
    SharedDeviceModeSnapshot(
      modeId: '80000000-0000-4000-8000-000000000055',
      familyId: syntheticSharedDeviceModeContext.familyId,
      deviceId: syntheticSharedDeviceModeContext.deviceId,
      state: SharedDeviceModeState.adultReady,
      parentInactivitySeconds: 300,
      access: SharedDeviceModeAccess.configure,
      version: 3,
      authorizationVersion: 7,
      offlineAuthorizationAvailable: false,
    );
