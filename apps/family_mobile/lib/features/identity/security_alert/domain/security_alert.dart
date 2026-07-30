import 'package:ap_foundation/ap_foundation.dart';

enum SecurityAlertAccess { manage, readOnly }

enum SecurityAlertDevicePlatform { android, ios, web }

final class SecurityAlertContext {
  const SecurityAlertContext({required this.alertId});

  final String alertId;
}

final class SecurityAlertSnapshot {
  const SecurityAlertSnapshot({
    required this.alertId,
    required this.version,
    required this.deviceId,
    required this.devicePlatform,
    required this.occurredAtUtc,
    required this.observedAtUtc,
    required this.access,
    this.seenAtUtc,
  });

  /// Opaque references are retained only for command and navigation binding.
  /// They must never be displayed or recorded in telemetry.
  final String alertId;
  final int version;
  final String deviceId;
  final SecurityAlertDevicePlatform devicePlatform;
  final DateTime occurredAtUtc;
  final DateTime observedAtUtc;
  final DateTime? seenAtUtc;
  final SecurityAlertAccess access;

  bool get isSeen => seenAtUtc != null;
  bool get canOpenDevice => access == SecurityAlertAccess.manage;
  bool get canAcknowledge =>
      access == SecurityAlertAccess.manage && seenAtUtc == null;

  SecurityAlertSnapshot markSeen({
    required int nextVersion,
    required DateTime seenAtUtc,
  }) => SecurityAlertSnapshot(
    alertId: alertId,
    version: nextVersion,
    deviceId: deviceId,
    devicePlatform: devicePlatform,
    occurredAtUtc: occurredAtUtc,
    observedAtUtc: observedAtUtc,
    seenAtUtc: seenAtUtc,
    access: access,
  );
}

final class SecurityAlertLoadRequest {
  const SecurityAlertLoadRequest({
    required this.context,
    required this.correlationId,
  });

  final SecurityAlertContext context;
  final ApCorrelationId correlationId;
}

final class AcknowledgeSecurityAlertRequest {
  const AcknowledgeSecurityAlertRequest({
    required this.alertId,
    required this.expectedVersion,
    required this.correlationId,
    required this.idempotencyKey,
  });

  final String alertId;
  final int expectedVersion;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

final class SecurityAlertAcknowledgementReceipt {
  const SecurityAlertAcknowledgementReceipt({
    required this.alertId,
    required this.version,
    required this.seenAtUtc,
  });

  final String alertId;
  final int version;
  final DateTime seenAtUtc;
}

enum SecurityAlertFailureReason {
  invalidContext,
  malformedProjection,
  contractUnavailable,
  accessDenied,
  sessionExpired,
  notFound,
  staleVersion,
  idempotencyConflict,
  auditFailed,
  offline,
  timeout,
  unavailable,
  unknown,
}

sealed class SecurityAlertLoadResult {
  const SecurityAlertLoadResult();
}

final class SecurityAlertLoadSucceeded extends SecurityAlertLoadResult {
  const SecurityAlertLoadSucceeded(this.snapshot);

  final SecurityAlertSnapshot? snapshot;
}

final class SecurityAlertLoadFailed extends SecurityAlertLoadResult {
  const SecurityAlertLoadFailed({required this.reason, required this.failure});

  final SecurityAlertFailureReason reason;
  final ApFailure failure;
}

sealed class AcknowledgeSecurityAlertResult {
  const AcknowledgeSecurityAlertResult();
}

final class AcknowledgeSecurityAlertSucceeded
    extends AcknowledgeSecurityAlertResult {
  const AcknowledgeSecurityAlertSucceeded(this.receipt);

  final SecurityAlertAcknowledgementReceipt receipt;
}

final class AcknowledgeSecurityAlertFailed
    extends AcknowledgeSecurityAlertResult {
  const AcknowledgeSecurityAlertFailed({
    required this.reason,
    required this.failure,
  });

  final SecurityAlertFailureReason reason;
  final ApFailure failure;
}

abstract interface class SecurityAlertGateway {
  Future<SecurityAlertLoadResult> load(SecurityAlertLoadRequest request);

  Future<AcknowledgeSecurityAlertResult> acknowledge(
    AcknowledgeSecurityAlertRequest request,
  );
}

bool isValidSecurityAlertReference(String value) =>
    _uuidPattern.hasMatch(value);

final RegExp _uuidPattern = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-'
  r'[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
);
