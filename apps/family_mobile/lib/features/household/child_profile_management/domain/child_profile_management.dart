import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/domain/child_profile_fields.dart';

enum ChildProfileLifecycle {
  active('ACTIVE'),
  archived('ARCHIVED');

  const ChildProfileLifecycle(this.contractValue);

  final String contractValue;

  static ChildProfileLifecycle? fromContractValue(Object? value) {
    for (final ChildProfileLifecycle candidate in values) {
      if (candidate.contractValue == value) {
        return candidate;
      }
    }
    return null;
  }
}

enum ChildProfileManagementStep {
  edit,
  updateConfirmation,
  updateSuccess,
  archiveConfirmation,
  archiveSuccess,
}

enum ChildProfileManagementOperation { load, update, archive }

final class ChildProfileManagementContext {
  const ChildProfileManagementContext({
    required this.familyId,
    required this.childProfileId,
  });

  final String familyId;
  final String childProfileId;

  @override
  bool operator ==(Object other) =>
      other is ChildProfileManagementContext &&
      other.familyId == familyId &&
      other.childProfileId == childProfileId;

  @override
  int get hashCode => Object.hash(familyId, childProfileId);
}

final class ChildProfileSnapshot {
  const ChildProfileSnapshot({
    required this.childProfileId,
    required this.familyId,
    required this.nickname,
    required this.ageBand,
    required this.languageMode,
    required this.lifecycle,
    required this.version,
  });

  final String childProfileId;
  final String familyId;
  final String? nickname;
  final ChildAgeBand ageBand;
  final ChildLanguageMode languageMode;
  final ChildProfileLifecycle lifecycle;
  final int version;

  bool get isArchived => lifecycle == ChildProfileLifecycle.archived;

  ChildProfileDraft get draft => ChildProfileDraft(
    nickname: nickname ?? '',
    ageBand: ageBand,
    languageMode: languageMode,
  );
}

final class ChildProfileLoadRequest {
  const ChildProfileLoadRequest({
    required this.familyId,
    required this.childProfileId,
    required this.correlationId,
  });

  final String familyId;
  final String childProfileId;
  final ApCorrelationId correlationId;
}

final class ChildProfileUpdateRequest {
  const ChildProfileUpdateRequest({
    required this.familyId,
    required this.childProfileId,
    required this.nickname,
    required this.ageBand,
    required this.languageMode,
    required this.expectedVersion,
    required this.correlationId,
    required this.idempotencyKey,
  });

  final String familyId;
  final String childProfileId;
  final String? nickname;
  final ChildAgeBand ageBand;
  final ChildLanguageMode languageMode;
  final int expectedVersion;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

final class ChildProfileArchiveRequest {
  const ChildProfileArchiveRequest({
    required this.familyId,
    required this.childProfileId,
    required this.expectedVersion,
    required this.correlationId,
    required this.idempotencyKey,
  });

  final String familyId;
  final String childProfileId;
  final int expectedVersion;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

enum ChildProfileManagementFailureReason {
  minimumData,
  accessDenied,
  sessionExpired,
  recentAuthenticationRequired,
  staleVersion,
  idempotencyConflict,
  auditFailed,
  offline,
  timeout,
  unavailable,
  malformedProjection,
  unknown,
}

sealed class ChildProfileLoadResult {
  const ChildProfileLoadResult();
}

final class ChildProfileLoadSucceeded extends ChildProfileLoadResult {
  const ChildProfileLoadSucceeded(this.snapshot);

  final ChildProfileSnapshot snapshot;
}

final class ChildProfileLoadFailed extends ChildProfileLoadResult {
  const ChildProfileLoadFailed({required this.reason, required this.failure});

  final ChildProfileManagementFailureReason reason;
  final ApFailure failure;
}

sealed class ChildProfileMutationResult {
  const ChildProfileMutationResult();
}

final class ChildProfileMutationSucceeded extends ChildProfileMutationResult {
  const ChildProfileMutationSucceeded(this.snapshot);

  final ChildProfileSnapshot snapshot;
}

final class ChildProfileMutationFailed extends ChildProfileMutationResult {
  const ChildProfileMutationFailed({
    required this.reason,
    required this.failure,
  });

  final ChildProfileManagementFailureReason reason;
  final ApFailure failure;
}

abstract interface class ChildProfileManagementGateway {
  Future<ChildProfileLoadResult> load(ChildProfileLoadRequest request);

  Future<ChildProfileMutationResult> update(ChildProfileUpdateRequest request);

  Future<ChildProfileMutationResult> archive(
    ChildProfileArchiveRequest request,
  );
}
