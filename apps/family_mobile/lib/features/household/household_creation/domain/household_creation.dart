import 'package:ap_foundation/ap_foundation.dart';

enum HouseholdRegion { vietnam }

enum HouseholdLanguage { vietnamese }

final class HouseholdCreationDraft {
  const HouseholdCreationDraft({
    this.displayName = '',
    this.region = HouseholdRegion.vietnam,
    this.language = HouseholdLanguage.vietnamese,
  });

  final String displayName;
  final HouseholdRegion region;
  final HouseholdLanguage language;

  HouseholdCreationDraft copyWith({String? displayName}) =>
      HouseholdCreationDraft(
        displayName: displayName ?? this.displayName,
        region: region,
        language: language,
      );
}

final class HouseholdCreationRequest {
  const HouseholdCreationRequest({
    required this.displayName,
    required this.correlationId,
    required this.idempotencyKey,
  });

  /// The only F-008 request body field released in OpenAPI 1.1.
  final String? displayName;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

final class HouseholdCreationReceipt {
  const HouseholdCreationReceipt({required this.familyId});

  final String familyId;
}

enum HouseholdCreationFailureReason {
  duplicateUnconfirmed,
  idempotencyConflict,
  memberLimit,
  accessDenied,
  auditFailed,
  offline,
  sessionExpired,
  timeout,
  unavailable,
  unknown,
}

sealed class HouseholdCreationGatewayResult {
  const HouseholdCreationGatewayResult();
}

final class HouseholdCreationGatewaySucceeded
    extends HouseholdCreationGatewayResult {
  const HouseholdCreationGatewaySucceeded(this.receipt);

  final HouseholdCreationReceipt receipt;
}

final class HouseholdCreationGatewayFailed
    extends HouseholdCreationGatewayResult {
  const HouseholdCreationGatewayFailed({
    required this.reason,
    required this.failure,
  });

  final HouseholdCreationFailureReason reason;
  final ApFailure failure;
}

abstract interface class HouseholdCreationGateway {
  Future<HouseholdCreationGatewayResult> create(
    HouseholdCreationRequest request,
  );
}
