import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';

enum RecentAuthenticationPurpose {
  recovery,
  factorChange,
  ownerTransfer,
  revokeAll,
  memberChange,
  childArchive,
  deviceRevoke,
  sessionRevoke,
  sharedDeviceDisable,
}

extension RecentAuthenticationPurposeContract on RecentAuthenticationPurpose {
  String get contractValue => switch (this) {
    RecentAuthenticationPurpose.recovery => 'RECOVERY',
    RecentAuthenticationPurpose.factorChange => 'FACTOR_CHANGE',
    RecentAuthenticationPurpose.ownerTransfer => 'OWNER_TRANSFER',
    RecentAuthenticationPurpose.revokeAll => 'REVOKE_ALL',
    RecentAuthenticationPurpose.memberChange => 'MEMBER_CHANGE',
    RecentAuthenticationPurpose.childArchive => 'CHILD_ARCHIVE',
    RecentAuthenticationPurpose.deviceRevoke => 'DEVICE_REVOKE',
    RecentAuthenticationPurpose.sessionRevoke => 'SESSION_REVOKE',
    RecentAuthenticationPurpose.sharedDeviceDisable => 'SHARED_DEVICE_DISABLE',
  };
}

final class RecentAuthenticationRequest {
  const RecentAuthenticationRequest({
    required this.purpose,
    required this.returnIntent,
  });

  final RecentAuthenticationPurpose purpose;

  /// Opaque navigation intent sent only to the Core API. It must never be
  /// displayed, logged, or used as an authorization decision by the client.
  final String returnIntent;
}

final class RecentAuthenticationIntent {
  const RecentAuthenticationIntent({
    required this.intentId,
    required this.purpose,
    required this.expiresAtUtc,
    required this.methods,
  });

  final String intentId;
  final RecentAuthenticationPurpose purpose;
  final DateTime expiresAtUtc;
  final Set<AdultAuthMethod> methods;

  bool supports(AdultAuthMethod method) => methods.contains(method);

  AdultAuthChallengeAcknowledgement challengeFor(AdultAuthMethod method) {
    assert(supports(method), 'The selected method must be allowlisted.');
    return AdultAuthChallengeAcknowledgement(
      challengeId: intentId,
      expiresAtUtc: expiresAtUtc,
      purpose: AdultAuthPurpose.stepUp,
      method: method,
    );
  }
}

final class RecentAuthenticationIntentRequest {
  const RecentAuthenticationIntentRequest({
    required this.request,
    required this.correlationId,
    required this.idempotencyKey,
  });

  final RecentAuthenticationRequest request;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

abstract interface class RecentAuthenticationIntentGateway {
  Future<ApResult<RecentAuthenticationIntent>> create(
    RecentAuthenticationIntentRequest request,
  );
}

enum RecentAuthenticationFailureReason {
  invalidIntent,
  verificationRejected,
  rateLimited,
  auditUnavailable,
  providerUnavailable,
  sessionExpired,
  unknown,
}

enum RecentAuthenticationOperation {
  none,
  passkey,
  emailCodeRequest,
  emailCodeVerify,
}

enum RecentAuthenticationCodeIssue { required, digitsOnly }

sealed class RecentAuthenticationContent {
  const RecentAuthenticationContent();
}

final class RecentAuthenticationConfirmation
    extends RecentAuthenticationContent {
  const RecentAuthenticationConfirmation();
}

final class RecentAuthenticationEmailCode extends RecentAuthenticationContent {
  const RecentAuthenticationEmailCode(this.intent);

  final RecentAuthenticationIntent intent;
}

final class RecentAuthenticationSucceeded extends RecentAuthenticationContent {
  const RecentAuthenticationSucceeded(this.receipt);

  final RecentAuthenticationReceipt receipt;
}

final class RecentAuthenticationReceipt {
  const RecentAuthenticationReceipt({
    required this.request,
    required this.intent,
    required this.verificationResult,
  });

  final RecentAuthenticationRequest request;
  final RecentAuthenticationIntent intent;
  final AdultAuthSessionResult verificationResult;
}

final class RecentAuthenticationRouteContext {
  const RecentAuthenticationRouteContext({
    required this.request,
    this.receipt,
    this.returnContext,
  });

  final RecentAuthenticationRequest request;
  final RecentAuthenticationReceipt? receipt;

  /// Navigation-only context retained in process while F-053 completes. It is
  /// never sent to the Core API or recorded in telemetry.
  final Object? returnContext;
}
