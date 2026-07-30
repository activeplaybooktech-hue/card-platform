import 'package:ap_foundation/ap_foundation.dart';

enum FamilyMemberRole {
  accountOwner,
  familyAdmin,
  caregiver;

  static FamilyMemberRole? fromContractValue(Object? value) => switch (value) {
    'ACCOUNT_OWNER' => FamilyMemberRole.accountOwner,
    'FAMILY_ADMIN' => FamilyMemberRole.familyAdmin,
    'CAREGIVER' => FamilyMemberRole.caregiver,
    _ => null,
  };
}

enum FamilyMemberDirectoryCompleteness { complete, membersOnly }

enum FamilyMemberDirectoryReturnState { standard, invitationCreated }

final class FamilyMemberDirectoryContext {
  const FamilyMemberDirectoryContext({
    required this.familyId,
    required this.currentAccountId,
  });

  final String familyId;
  final String currentAccountId;
}

final class FamilyMemberSummary {
  const FamilyMemberSummary({
    required this.memberId,
    required this.accountId,
    required this.role,
    required this.version,
    required this.authorizationVersion,
    required this.isCurrentAccount,
    this.displayName,
  });

  final String memberId;
  final String accountId;
  final FamilyMemberRole role;
  final int version;
  final int authorizationVersion;
  final bool isCurrentAccount;
  final String? displayName;
}

final class PendingFamilyInvitationSummary {
  const PendingFamilyInvitationSummary({
    required this.inviteId,
    required this.maskedRecipient,
    required this.role,
    required this.expiresAtUtc,
    required this.version,
  });

  final String inviteId;
  final String maskedRecipient;
  final FamilyMemberRole role;
  final DateTime expiresAtUtc;
  final int version;
}

final class FamilyMemberDirectorySnapshot {
  const FamilyMemberDirectorySnapshot({
    required this.familyId,
    required this.members,
    required this.pendingInvitations,
    required this.updatedAtUtc,
    required this.canInvite,
    required this.selfOnly,
    required this.completeness,
  });

  final String familyId;
  final List<FamilyMemberSummary> members;
  final List<PendingFamilyInvitationSummary> pendingInvitations;
  final DateTime updatedAtUtc;
  final bool canInvite;
  final bool selfOnly;
  final FamilyMemberDirectoryCompleteness completeness;
}

final class FamilyMemberDirectoryRequest {
  const FamilyMemberDirectoryRequest({
    required this.familyId,
    required this.currentAccountId,
    required this.correlationId,
  });

  final String familyId;
  final String currentAccountId;
  final ApCorrelationId correlationId;
}

enum FamilyMemberDirectoryFailureReason {
  accessDenied,
  sessionExpired,
  offline,
  timeout,
  unavailable,
  malformedProjection,
  incompleteProjection,
  unknown,
}

sealed class FamilyMemberDirectoryGatewayResult {
  const FamilyMemberDirectoryGatewayResult();
}

final class FamilyMemberDirectoryGatewaySucceeded
    extends FamilyMemberDirectoryGatewayResult {
  const FamilyMemberDirectoryGatewaySucceeded(this.snapshot);

  final FamilyMemberDirectorySnapshot snapshot;
}

final class FamilyMemberDirectoryGatewayFailed
    extends FamilyMemberDirectoryGatewayResult {
  const FamilyMemberDirectoryGatewayFailed({
    required this.reason,
    required this.failure,
  });

  final FamilyMemberDirectoryFailureReason reason;
  final ApFailure failure;
}

abstract interface class FamilyMemberDirectoryGateway {
  Future<FamilyMemberDirectoryGatewayResult> load(
    FamilyMemberDirectoryRequest request,
  );
}
