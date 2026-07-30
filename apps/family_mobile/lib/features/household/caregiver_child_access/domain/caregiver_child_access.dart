import 'package:ap_foundation/ap_foundation.dart';

enum CaregiverChildAgeBand {
  zeroToFiveMonths,
  sixToElevenMonths,
  twelveToSeventeenMonths,
  eighteenToTwentyThreeMonths,
  twentyFourToThirtyFiveMonths,
  thirtySixToFortySevenMonths,
  fortyEightToFiftyNineMonths,
}

enum CaregiverChildLanguageMode { vietnamese, bridgeVietnameseEnglish, english }

enum CaregiverChildAccessCompleteness { complete, memberScopeOnly }

enum CaregiverChildAccessStep { edit, confirmation, success }

final class CaregiverChildAccessContext {
  const CaregiverChildAccessContext({
    required this.familyId,
    required this.memberId,
    this.stepUpIntentId,
  });

  final String familyId;
  final String memberId;
  final String? stepUpIntentId;
}

final class CaregiverChildOption {
  const CaregiverChildOption({
    required this.childProfileId,
    required this.nickname,
    required this.ageBand,
    required this.languageMode,
    required this.version,
  });

  final String childProfileId;
  final String? nickname;
  final CaregiverChildAgeBand ageBand;
  final CaregiverChildLanguageMode languageMode;
  final int version;
}

final class CaregiverChildAccessSnapshot {
  const CaregiverChildAccessSnapshot({
    required this.familyId,
    required this.memberId,
    required this.caregiverDisplayName,
    required this.memberVersion,
    required this.authorizationVersion,
    required this.childOptions,
    required this.selectedChildProfileIds,
    required this.updatedAtUtc,
    required this.canManage,
    required this.completeness,
  });

  final String familyId;
  final String memberId;
  final String caregiverDisplayName;
  final int memberVersion;
  final int authorizationVersion;
  final List<CaregiverChildOption> childOptions;
  final Set<String> selectedChildProfileIds;
  final DateTime updatedAtUtc;
  final bool canManage;
  final CaregiverChildAccessCompleteness completeness;

  CaregiverChildAccessSnapshot copyWith({
    int? memberVersion,
    int? authorizationVersion,
    Set<String>? selectedChildProfileIds,
    DateTime? updatedAtUtc,
  }) => CaregiverChildAccessSnapshot(
    familyId: familyId,
    memberId: memberId,
    caregiverDisplayName: caregiverDisplayName,
    memberVersion: memberVersion ?? this.memberVersion,
    authorizationVersion: authorizationVersion ?? this.authorizationVersion,
    childOptions: childOptions,
    selectedChildProfileIds:
        selectedChildProfileIds ?? this.selectedChildProfileIds,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    canManage: canManage,
    completeness: completeness,
  );
}

final class CaregiverChildAccessLoadRequest {
  const CaregiverChildAccessLoadRequest({
    required this.familyId,
    required this.memberId,
    required this.correlationId,
  });

  final String familyId;
  final String memberId;
  final ApCorrelationId correlationId;
}

final class CaregiverChildAccessUpdateRequest {
  const CaregiverChildAccessUpdateRequest({
    required this.familyId,
    required this.memberId,
    required this.expectedVersion,
    required this.childProfileIds,
    required this.correlationId,
    required this.idempotencyKey,
    this.stepUpIntentId,
  });

  final String familyId;
  final String memberId;
  final int expectedVersion;
  final List<String> childProfileIds;
  final String? stepUpIntentId;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

final class CaregiverChildAccessReceipt {
  const CaregiverChildAccessReceipt({
    required this.familyId,
    required this.memberId,
    required this.childProfileIds,
    required this.version,
    required this.authorizationVersion,
  });

  final String familyId;
  final String memberId;
  final List<String> childProfileIds;
  final int version;
  final int authorizationVersion;
}

enum CaregiverChildAccessFailureReason {
  accessDenied,
  sessionExpired,
  recentAuthenticationRequired,
  staleVersion,
  childScopeInvalid,
  idempotencyConflict,
  auditFailed,
  offline,
  timeout,
  unavailable,
  malformedProjection,
  incompleteProjection,
  unknown,
}

sealed class CaregiverChildAccessLoadResult {
  const CaregiverChildAccessLoadResult();
}

final class CaregiverChildAccessLoadSucceeded
    extends CaregiverChildAccessLoadResult {
  const CaregiverChildAccessLoadSucceeded(this.snapshot);

  final CaregiverChildAccessSnapshot snapshot;
}

final class CaregiverChildAccessLoadFailed
    extends CaregiverChildAccessLoadResult {
  const CaregiverChildAccessLoadFailed({
    required this.reason,
    required this.failure,
  });

  final CaregiverChildAccessFailureReason reason;
  final ApFailure failure;
}

sealed class CaregiverChildAccessUpdateResult {
  const CaregiverChildAccessUpdateResult();
}

final class CaregiverChildAccessUpdateSucceeded
    extends CaregiverChildAccessUpdateResult {
  const CaregiverChildAccessUpdateSucceeded(this.receipt);

  final CaregiverChildAccessReceipt receipt;
}

final class CaregiverChildAccessUpdateFailed
    extends CaregiverChildAccessUpdateResult {
  const CaregiverChildAccessUpdateFailed({
    required this.reason,
    required this.failure,
  });

  final CaregiverChildAccessFailureReason reason;
  final ApFailure failure;
}

abstract interface class CaregiverChildAccessGateway {
  Future<CaregiverChildAccessLoadResult> load(
    CaregiverChildAccessLoadRequest request,
  );

  Future<CaregiverChildAccessUpdateResult> update(
    CaregiverChildAccessUpdateRequest request,
  );
}
