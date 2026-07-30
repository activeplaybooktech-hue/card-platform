import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/family_invitation/domain/family_invitation.dart';

enum InviteResponseDecision { accept, decline }

enum InviteResponseStep { review, confirmation, success }

enum InviteResponseState { pending, accepted, declined, revoked, expired }

final class InviteResponseContext {
  const InviteResponseContext({
    required this.inviteId,
    required this.inviteProof,
  });

  final String inviteId;

  /// Purpose-bound secret transported only in `X-Invite-Proof`.
  ///
  /// This value must never enter UI copy, route URLs, telemetry or logs.
  final String inviteProof;
}

final class InviteResponseSnapshot {
  const InviteResponseSnapshot({
    required this.inviteId,
    required this.familyId,
    required this.role,
    required this.childProfileIds,
    required this.state,
    required this.expiresAtUtc,
    required this.version,
  });

  final String inviteId;
  final String familyId;
  final FamilyInviteRole role;
  final List<String> childProfileIds;
  final InviteResponseState state;
  final DateTime expiresAtUtc;
  final int version;

  bool get canRespond => state == InviteResponseState.pending;
}

final class InviteResponseLoadRequest {
  const InviteResponseLoadRequest({
    required this.context,
    required this.correlationId,
  });

  final InviteResponseContext context;
  final ApCorrelationId correlationId;
}

final class InviteResponseCommandRequest {
  const InviteResponseCommandRequest({
    required this.context,
    required this.expectedFamilyId,
    required this.decision,
    required this.correlationId,
    required this.idempotencyKey,
  });

  final InviteResponseContext context;
  final String expectedFamilyId;
  final InviteResponseDecision decision;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

final class InviteResponseReceipt {
  const InviteResponseReceipt({
    required this.inviteId,
    required this.familyId,
    required this.decision,
    required this.version,
    required this.authorizationVersion,
  });

  final String inviteId;
  final String familyId;
  final InviteResponseDecision decision;
  final int version;
  final int? authorizationVersion;
}

enum InviteResponseFailureReason {
  expired,
  revoked,
  alreadyUsed,
  memberLimit,
  accessDenied,
  sessionExpired,
  idempotencyConflict,
  auditFailed,
  offline,
  timeout,
  unavailable,
  malformedProjection,
  unknown,
}

sealed class InviteResponseLoadResult {
  const InviteResponseLoadResult();
}

final class InviteResponseLoadSucceeded extends InviteResponseLoadResult {
  const InviteResponseLoadSucceeded(this.snapshot);

  final InviteResponseSnapshot snapshot;
}

final class InviteResponseLoadFailed extends InviteResponseLoadResult {
  const InviteResponseLoadFailed({required this.reason, required this.failure});

  final InviteResponseFailureReason reason;
  final ApFailure failure;
}

sealed class InviteResponseCommandResult {
  const InviteResponseCommandResult();
}

final class InviteResponseCommandSucceeded extends InviteResponseCommandResult {
  const InviteResponseCommandSucceeded(this.receipt);

  final InviteResponseReceipt receipt;
}

final class InviteResponseCommandFailed extends InviteResponseCommandResult {
  const InviteResponseCommandFailed({
    required this.reason,
    required this.failure,
  });

  final InviteResponseFailureReason reason;
  final ApFailure failure;
}

abstract interface class InviteResponseGateway {
  Future<InviteResponseLoadResult> load(InviteResponseLoadRequest request);

  Future<InviteResponseCommandResult> respond(
    InviteResponseCommandRequest request,
  );
}
