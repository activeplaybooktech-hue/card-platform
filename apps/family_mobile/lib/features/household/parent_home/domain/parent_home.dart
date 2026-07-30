import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/domain/child_profile_fields.dart';

enum ParentHomeRole {
  accountOwner('ACCOUNT_OWNER'),
  familyAdmin('FAMILY_ADMIN'),
  caregiver('CAREGIVER');

  const ParentHomeRole(this.contractValue);

  final String contractValue;

  static ParentHomeRole? fromContractValue(Object? value) {
    for (final ParentHomeRole candidate in values) {
      if (candidate.contractValue == value) {
        return candidate;
      }
    }
    return null;
  }
}

final class ParentHomeChildSummary {
  const ParentHomeChildSummary({
    required this.childProfileId,
    required this.nickname,
    required this.ageBand,
    required this.languageMode,
    required this.version,
  });

  final String childProfileId;
  final String? nickname;
  final ChildAgeBand ageBand;
  final ChildLanguageMode languageMode;
  final int version;
}

final class ParentHomeSnapshot {
  const ParentHomeSnapshot({
    required this.accountId,
    required this.familyId,
    required this.familyDisplayName,
    required this.role,
    required this.memberCount,
    required this.pendingInvitationCount,
    required this.children,
    required this.canInvite,
    required this.updatedAtUtc,
  });

  final String accountId;
  final String familyId;
  final String? familyDisplayName;
  final ParentHomeRole role;
  final int memberCount;
  final int pendingInvitationCount;
  final List<ParentHomeChildSummary> children;
  final bool canInvite;
  final DateTime updatedAtUtc;

  ParentHomeChildSummary? get featuredChild =>
      children.isEmpty ? null : children.first;
}

final class ParentHomeRequest {
  const ParentHomeRequest({
    required this.correlationId,
    this.preferredFamilyId,
  });

  final ApCorrelationId correlationId;
  final String? preferredFamilyId;
}

enum ParentHomeFailureReason {
  noHousehold,
  familySelectionRequired,
  accessDenied,
  sessionExpired,
  offline,
  timeout,
  unavailable,
  malformedProjection,
  unknown,
}

sealed class ParentHomeGatewayResult {
  const ParentHomeGatewayResult();
}

final class ParentHomeGatewaySucceeded extends ParentHomeGatewayResult {
  const ParentHomeGatewaySucceeded(this.snapshot);

  final ParentHomeSnapshot snapshot;
}

final class ParentHomeGatewayFailed extends ParentHomeGatewayResult {
  const ParentHomeGatewayFailed({required this.reason, required this.failure});

  final ParentHomeFailureReason reason;
  final ApFailure failure;
}

abstract interface class ParentHomeGateway {
  Future<ParentHomeGatewayResult> load(ParentHomeRequest request);
}
