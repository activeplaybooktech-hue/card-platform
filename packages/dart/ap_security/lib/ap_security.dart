enum AppIntegritySignal { unavailable, trustedHint, compromisedHint }

enum AppIntegrityDecision { allow, allowWithReducedTrust, requireServerReview }

abstract interface class AppIntegrityProvider {
  Future<AppIntegritySignal> collectSignal();
}

final class SecureOperationPolicy {
  const SecureOperationPolicy();

  AppIntegrityDecision evaluate({
    required AppIntegritySignal integrity,
    required bool serverAllowsOperation,
  }) {
    if (!serverAllowsOperation) return AppIntegrityDecision.requireServerReview;
    return integrity == AppIntegritySignal.compromisedHint
        ? AppIntegrityDecision.allowWithReducedTrust
        : AppIntegrityDecision.allow;
  }
}

final class RecentAuthenticationRequirement {
  const RecentAuthenticationRequirement(this.maximumAge);
  final Duration maximumAge;

  bool isSatisfied(DateTime nowUtc, DateTime authenticatedAtUtc) =>
      nowUtc.toUtc().difference(authenticatedAtUtc.toUtc()) <= maximumAge;
}
