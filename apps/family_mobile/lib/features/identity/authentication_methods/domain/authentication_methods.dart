import 'package:ap_foundation/ap_foundation.dart';

enum AuthenticationFactorType {
  passkey;

  String get contractValue => switch (this) {
    AuthenticationFactorType.passkey => 'PASSKEY',
  };
}

enum AdultIdentityStatus {
  active,
  suspended,
  closed;

  static AdultIdentityStatus? fromContractValue(Object? value) =>
      switch (value) {
        'ACTIVE' => AdultIdentityStatus.active,
        'SUSPENDED' => AdultIdentityStatus.suspended,
        'CLOSED' => AdultIdentityStatus.closed,
        _ => null,
      };
}

enum FactorChangePermission { allowed, recentAuthenticationRequired, denied }

final class AuthenticationMethodsContext {
  const AuthenticationMethodsContext({
    this.stepUpIntentId,
    this.resumeEnrollment = false,
  });

  final String? stepUpIntentId;
  final bool resumeEnrollment;

  AuthenticationMethodsContext resumeWithStepUp(String intentId) =>
      AuthenticationMethodsContext(
        stepUpIntentId: intentId,
        resumeEnrollment: true,
      );
}

final class AuthenticationMethodsSnapshot {
  const AuthenticationMethodsSnapshot({
    required this.accountId,
    required this.accountVersion,
    required this.authorizationVersion,
    required this.status,
    required this.permission,
    required this.policyVersion,
    required this.updatedAtUtc,
  });

  /// Opaque identity reference used only to validate a committed command
  /// receipt. It must never be displayed or recorded in telemetry.
  final String accountId;
  final int accountVersion;
  final int authorizationVersion;
  final AdultIdentityStatus status;
  final FactorChangePermission permission;
  final String policyVersion;
  final DateTime updatedAtUtc;

  bool get canRequestChange =>
      status == AdultIdentityStatus.active &&
      permission != FactorChangePermission.denied;

  bool get needsRecentAuthentication =>
      permission == FactorChangePermission.recentAuthenticationRequired;
}

final class AuthenticationMethodsLoadRequest {
  const AuthenticationMethodsLoadRequest({required this.correlationId});

  final ApCorrelationId correlationId;
}

final class AddAuthenticationFactorRequest {
  const AddAuthenticationFactorRequest({
    required this.factorType,
    required this.expectedAccountId,
    required this.expectedVersion,
    required this.stepUpIntentId,
    required this.correlationId,
    required this.idempotencyKey,
  });

  final AuthenticationFactorType factorType;
  final String expectedAccountId;
  final int expectedVersion;
  final String stepUpIntentId;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

final class AuthenticationFactorChangeReceipt {
  const AuthenticationFactorChangeReceipt({
    required this.resourceId,
    required this.version,
    required this.authorizationVersion,
    required this.factorType,
  });

  final String resourceId;
  final int version;
  final int authorizationVersion;
  final AuthenticationFactorType factorType;
}

enum AuthenticationMethodsFailureReason {
  malformedProjection,
  accessDenied,
  recentAuthenticationRequired,
  sessionExpired,
  accountUnavailable,
  staleVersion,
  idempotencyConflict,
  rateLimited,
  auditFailed,
  offline,
  timeout,
  unavailable,
  unknown,
}

sealed class AuthenticationMethodsLoadResult {
  const AuthenticationMethodsLoadResult();
}

final class AuthenticationMethodsLoadSucceeded
    extends AuthenticationMethodsLoadResult {
  const AuthenticationMethodsLoadSucceeded(this.snapshot);

  final AuthenticationMethodsSnapshot snapshot;
}

final class AuthenticationMethodsLoadFailed
    extends AuthenticationMethodsLoadResult {
  const AuthenticationMethodsLoadFailed({
    required this.reason,
    required this.failure,
  });

  final AuthenticationMethodsFailureReason reason;
  final ApFailure failure;
}

sealed class AddAuthenticationFactorResult {
  const AddAuthenticationFactorResult();
}

final class AddAuthenticationFactorSucceeded
    extends AddAuthenticationFactorResult {
  const AddAuthenticationFactorSucceeded(this.receipt);

  final AuthenticationFactorChangeReceipt receipt;
}

final class AddAuthenticationFactorFailed
    extends AddAuthenticationFactorResult {
  const AddAuthenticationFactorFailed({
    required this.reason,
    required this.failure,
  });

  final AuthenticationMethodsFailureReason reason;
  final ApFailure failure;
}

abstract interface class AuthenticationMethodsGateway {
  Future<AuthenticationMethodsLoadResult> load(
    AuthenticationMethodsLoadRequest request,
  );

  Future<AddAuthenticationFactorResult> addFactor(
    AddAuthenticationFactorRequest request,
  );
}

bool isValidAuthenticationStepUpIntent(String? value) =>
    value != null && _uuidPattern.hasMatch(value);

final RegExp _uuidPattern = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-'
  r'[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
);
