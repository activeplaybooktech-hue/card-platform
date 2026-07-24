import 'package:ap_feature_flags/ap_feature_flags.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/app/bootstrap/app_bootstrap.dart';

final class FoundationBootstrapServices implements AppBootstrapServices {
  const FoundationBootstrapServices();

  @override
  Future<AppUpdatePolicy> evaluateMinimumVersion() async =>
      AppUpdatePolicy.none;

  @override
  Future<void> hydrateLocalContentIndex() async {}

  @override
  Future<void> initializeLogger(ApRuntimeConfig config) async {}

  @override
  Future<void> initializeSecureStorage() async {}

  @override
  Future<FeatureFlagSnapshot> loadCachedFeatureFlags() async =>
      const FeatureFlagSnapshot(<String, Object?>{});

  @override
  Future<void> openLocalDatabase() async {}

  @override
  Future<bool> restoreSessionShell() async => false;

  @override
  Future<bool> hasRequiredConsent() async => true;
}
