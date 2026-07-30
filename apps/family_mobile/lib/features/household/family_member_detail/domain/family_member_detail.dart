import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/family_member_directory/domain/family_member_directory.dart';

enum FamilyMemberDetailStep {
  edit,
  confirmation,
  destructiveConfirmation,
  success,
}

enum FamilyMemberDetailOperation { update, revoke }

final class FamilyMemberDetailContext {
  const FamilyMemberDetailContext({
    required this.familyId,
    required this.memberId,
    required this.currentAccountId,
    this.stepUpIntentId,
  });

  final String familyId;
  final String memberId;
  final String currentAccountId;
  final String? stepUpIntentId;

  FamilyMemberDetailContext resumeWithStepUp(String intentId) =>
      FamilyMemberDetailContext(
        familyId: familyId,
        memberId: memberId,
        currentAccountId: currentAccountId,
        stepUpIntentId: intentId,
      );
}

final class FamilyMemberDetailSnapshot {
  const FamilyMemberDetailSnapshot({
    required this.familyId,
    required this.memberId,
    required this.accountId,
    required this.role,
    required this.childProfileIds,
    required this.version,
    required this.authorizationVersion,
    required this.canManage,
    required this.isCurrentAccount,
    this.displayName,
  });

  final String familyId;
  final String memberId;
  final String accountId;
  final FamilyMemberRole role;
  final List<String> childProfileIds;
  final int version;
  final int authorizationVersion;
  final bool canManage;
  final bool isCurrentAccount;
  final String? displayName;

  FamilyMemberDetailSnapshot copyWith({
    FamilyMemberRole? role,
    List<String>? childProfileIds,
    int? version,
    int? authorizationVersion,
    bool? canManage,
  }) => FamilyMemberDetailSnapshot(
    familyId: familyId,
    memberId: memberId,
    accountId: accountId,
    role: role ?? this.role,
    childProfileIds: childProfileIds ?? this.childProfileIds,
    version: version ?? this.version,
    authorizationVersion: authorizationVersion ?? this.authorizationVersion,
    canManage: canManage ?? this.canManage,
    isCurrentAccount: isCurrentAccount,
    displayName: displayName,
  );
}

final class FamilyMemberDetailLoadRequest {
  const FamilyMemberDetailLoadRequest({
    required this.context,
    required this.correlationId,
  });

  final FamilyMemberDetailContext context;
  final ApCorrelationId correlationId;
}

final class FamilyMemberDetailUpdateRequest {
  const FamilyMemberDetailUpdateRequest({
    required this.context,
    required this.expectedVersion,
    required this.role,
    required this.childProfileIds,
    required this.correlationId,
    required this.idempotencyKey,
  });

  final FamilyMemberDetailContext context;
  final int expectedVersion;
  final FamilyMemberRole role;
  final List<String> childProfileIds;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

final class FamilyMemberDetailRevokeRequest {
  const FamilyMemberDetailRevokeRequest({
    required this.context,
    required this.expectedAuthorizationVersion,
    required this.correlationId,
    required this.idempotencyKey,
  });

  final FamilyMemberDetailContext context;
  final int expectedAuthorizationVersion;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

final class FamilyMemberDetailRevokeReceipt {
  const FamilyMemberDetailRevokeReceipt({
    required this.memberId,
    required this.version,
    required this.authorizationVersion,
  });

  final String memberId;
  final int version;
  final int authorizationVersion;
}

enum FamilyMemberDetailFailureReason {
  accessDenied,
  sessionExpired,
  recentAuthenticationRequired,
  staleVersion,
  lastOwnerRequired,
  idempotencyConflict,
  auditFailed,
  offline,
  timeout,
  unavailable,
  malformedProjection,
  memberNotFound,
  unknown,
}

sealed class FamilyMemberDetailLoadResult {
  const FamilyMemberDetailLoadResult();
}

final class FamilyMemberDetailLoadSucceeded
    extends FamilyMemberDetailLoadResult {
  const FamilyMemberDetailLoadSucceeded(this.snapshot);

  final FamilyMemberDetailSnapshot snapshot;
}

final class FamilyMemberDetailLoadFailed extends FamilyMemberDetailLoadResult {
  const FamilyMemberDetailLoadFailed({
    required this.reason,
    required this.failure,
  });

  final FamilyMemberDetailFailureReason reason;
  final ApFailure failure;
}

sealed class FamilyMemberDetailUpdateResult {
  const FamilyMemberDetailUpdateResult();
}

final class FamilyMemberDetailUpdateSucceeded
    extends FamilyMemberDetailUpdateResult {
  const FamilyMemberDetailUpdateSucceeded(this.snapshot);

  final FamilyMemberDetailSnapshot snapshot;
}

final class FamilyMemberDetailUpdateFailed
    extends FamilyMemberDetailUpdateResult {
  const FamilyMemberDetailUpdateFailed({
    required this.reason,
    required this.failure,
  });

  final FamilyMemberDetailFailureReason reason;
  final ApFailure failure;
}

sealed class FamilyMemberDetailRevokeResult {
  const FamilyMemberDetailRevokeResult();
}

final class FamilyMemberDetailRevokeSucceeded
    extends FamilyMemberDetailRevokeResult {
  const FamilyMemberDetailRevokeSucceeded(this.receipt);

  final FamilyMemberDetailRevokeReceipt receipt;
}

final class FamilyMemberDetailRevokeFailed
    extends FamilyMemberDetailRevokeResult {
  const FamilyMemberDetailRevokeFailed({
    required this.reason,
    required this.failure,
  });

  final FamilyMemberDetailFailureReason reason;
  final ApFailure failure;
}

abstract interface class FamilyMemberDetailGateway {
  Future<FamilyMemberDetailLoadResult> load(
    FamilyMemberDetailLoadRequest request,
  );

  Future<FamilyMemberDetailUpdateResult> update(
    FamilyMemberDetailUpdateRequest request,
  );

  Future<FamilyMemberDetailRevokeResult> revoke(
    FamilyMemberDetailRevokeRequest request,
  );
}
