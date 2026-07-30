import 'package:ap_foundation/ap_foundation.dart';

enum FamilyInviteRole {
  familyAdmin,
  caregiver;

  String get contractValue => switch (this) {
    FamilyInviteRole.familyAdmin => 'FAMILY_ADMIN',
    FamilyInviteRole.caregiver => 'CAREGIVER',
  };
}

final class FamilyInviteChildOption {
  const FamilyInviteChildOption({required this.id, required this.label});

  final String id;
  final String label;
}

/// Explicit launch data supplied by the owning Household/member projection.
///
/// F-038 does not invent a production Household, child projection or expiry
/// default. The development route supplies a deterministic synthetic context.
final class FamilyInvitationContext {
  const FamilyInvitationContext({
    required this.familyId,
    required this.initialRecipient,
    required this.initialRole,
    required this.childOptions,
    required this.initialChildProfileIds,
    required this.expiresInHours,
    required this.previewExpiresAtUtc,
    this.stepUpIntentId,
  });

  final String familyId;
  final String initialRecipient;
  final FamilyInviteRole initialRole;
  final List<FamilyInviteChildOption> childOptions;
  final Set<String> initialChildProfileIds;
  final int expiresInHours;
  final DateTime previewExpiresAtUtc;
  final String? stepUpIntentId;
}

final class FamilyInvitationDraft {
  const FamilyInvitationDraft({
    required this.recipient,
    required this.role,
    required this.childProfileIds,
    required this.expiresInHours,
    required this.previewExpiresAtUtc,
  });

  final String recipient;
  final FamilyInviteRole role;
  final Set<String> childProfileIds;
  final int expiresInHours;
  final DateTime previewExpiresAtUtc;

  FamilyInvitationDraft copyWith({
    String? recipient,
    FamilyInviteRole? role,
    Set<String>? childProfileIds,
  }) => FamilyInvitationDraft(
    recipient: recipient ?? this.recipient,
    role: role ?? this.role,
    childProfileIds: childProfileIds ?? this.childProfileIds,
    expiresInHours: expiresInHours,
    previewExpiresAtUtc: previewExpiresAtUtc,
  );
}

final class FamilyInvitationRequest {
  const FamilyInvitationRequest({
    required this.familyId,
    required this.recipient,
    required this.role,
    required this.childProfileIds,
    required this.expiresInHours,
    required this.correlationId,
    required this.idempotencyKey,
    this.stepUpIntentId,
  });

  final String familyId;
  final String recipient;
  final FamilyInviteRole role;
  final List<String> childProfileIds;
  final int expiresInHours;
  final String? stepUpIntentId;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

final class FamilyInvitationReceipt {
  const FamilyInvitationReceipt({
    required this.inviteId,
    required this.familyId,
    required this.role,
    required this.childProfileIds,
    required this.expiresAtUtc,
    required this.version,
  });

  final String inviteId;
  final String familyId;
  final FamilyInviteRole role;
  final List<String> childProfileIds;
  final DateTime expiresAtUtc;
  final int version;
}

enum FamilyInvitationFailureReason {
  duplicateUnconfirmed,
  idempotencyConflict,
  alreadyMember,
  memberLimit,
  childScopeInvalid,
  accessDenied,
  recentAuthenticationRequired,
  auditFailed,
  rateLimited,
  offline,
  sessionExpired,
  timeout,
  unavailable,
  unknown,
}

sealed class FamilyInvitationGatewayResult {
  const FamilyInvitationGatewayResult();
}

final class FamilyInvitationGatewaySucceeded
    extends FamilyInvitationGatewayResult {
  const FamilyInvitationGatewaySucceeded(this.receipt);

  final FamilyInvitationReceipt receipt;
}

final class FamilyInvitationGatewayFailed
    extends FamilyInvitationGatewayResult {
  const FamilyInvitationGatewayFailed({
    required this.reason,
    required this.failure,
  });

  final FamilyInvitationFailureReason reason;
  final ApFailure failure;
}

abstract interface class FamilyInvitationGateway {
  Future<FamilyInvitationGatewayResult> create(FamilyInvitationRequest request);
}

String maskInvitationRecipient(String recipient) {
  final int separator = recipient.lastIndexOf('@');
  if (separator <= 0 || separator == recipient.length - 1) {
    return recipient;
  }
  final String local = recipient.substring(0, separator);
  final String domain = recipient.substring(separator + 1);
  final int visibleLength = local.length.clamp(1, 3).toInt();
  return '${local.substring(0, visibleLength)}***@$domain';
}
