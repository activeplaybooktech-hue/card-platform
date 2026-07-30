import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/domain/child_profile_fields.dart';

export 'package:family_mobile/features/household/domain/child_profile_fields.dart';

final class ChildProfileCreationContext {
  const ChildProfileCreationContext({required this.familyId});

  final String familyId;

  @override
  bool operator ==(Object other) =>
      other is ChildProfileCreationContext && other.familyId == familyId;

  @override
  int get hashCode => familyId.hashCode;
}

final class ChildProfileCreationRequest {
  const ChildProfileCreationRequest({
    required this.familyId,
    required this.nickname,
    required this.ageBand,
    required this.languageMode,
    required this.correlationId,
    required this.idempotencyKey,
  });

  final String familyId;
  final String? nickname;
  final ChildAgeBand ageBand;
  final ChildLanguageMode languageMode;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

final class ChildProfileCreationReceipt {
  const ChildProfileCreationReceipt({
    required this.childProfileId,
    required this.familyId,
    required this.nickname,
    required this.ageBand,
    required this.languageMode,
    required this.version,
  });

  final String childProfileId;
  final String familyId;
  final String? nickname;
  final ChildAgeBand ageBand;
  final ChildLanguageMode languageMode;
  final int version;
}

enum ChildProfileCreationFailureReason {
  minimumData,
  idempotencyConflict,
  duplicateUnconfirmed,
  accessDenied,
  auditFailed,
  offline,
  sessionExpired,
  timeout,
  unavailable,
  unknown,
}

sealed class ChildProfileCreationGatewayResult {
  const ChildProfileCreationGatewayResult();
}

final class ChildProfileCreationGatewaySucceeded
    extends ChildProfileCreationGatewayResult {
  const ChildProfileCreationGatewaySucceeded(this.receipt);

  final ChildProfileCreationReceipt receipt;
}

final class ChildProfileCreationGatewayFailed
    extends ChildProfileCreationGatewayResult {
  const ChildProfileCreationGatewayFailed({
    required this.reason,
    required this.failure,
  });

  final ChildProfileCreationFailureReason reason;
  final ApFailure failure;
}

abstract interface class ChildProfileCreationGateway {
  Future<ChildProfileCreationGatewayResult> create(
    ChildProfileCreationRequest request,
  );
}
