import 'package:ap_feature_flags/ap_feature_flags.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/app/bootstrap/app_bootstrap.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bootstrap performance harness records a synthetic duration', () async {
    final Stopwatch stopwatch = Stopwatch()..start();
    final AppBootstrapSnapshot snapshot = await AppBootstrapCoordinator(
      configLoader: const _Loader(),
      services: const _Services(),
    ).initialize();
    stopwatch.stop();
    expect(snapshot.state, AppBootstrapState.unauthenticated);
    expect(stopwatch.elapsed, isNot(Duration.zero));
  });
}

final class _Loader implements ApRuntimeConfigLoader {
  const _Loader();
  @override
  Future<ApRuntimeConfig> load() async => ApRuntimeConfig(
    environment: ApEnvironment.dev,
    flavor: ApFlavor.dev,
    endpoint: ApEndpointConfig(apiBaseUrl: Uri.https('dev.invalid')),
    buildInfo: const ApBuildInfo(
      version: '0.0.0',
      buildNumber: '0',
      commit: 'synthetic',
    ),
    featureFlagNamespace: 'synthetic',
    observabilityEnvironment: 'test',
    allowMockProviders: true,
    minimumVersionSource: 'synthetic',
  );
}

final class _Services implements AppBootstrapServices {
  const _Services();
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
