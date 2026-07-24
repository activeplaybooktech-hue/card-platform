import 'package:ap_feature_flags/ap_feature_flags.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/app/bootstrap/app_bootstrap.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bootstrap covers unauthenticated and authenticated branches', () async {
    expect(
      (await _coordinator(const _Services()).initialize()).state,
      AppBootstrapState.unauthenticated,
    );
    expect(
      (await _coordinator(
        const _Services(authenticated: true),
      ).initialize()).state,
      AppBootstrapState.authenticated,
    );
  });

  test('bootstrap covers update and consent branches', () async {
    expect(
      (await _coordinator(
        const _Services(update: AppUpdatePolicy.requiredUpdate),
      ).initialize()).state,
      AppBootstrapState.needsRequiredUpdate,
    );
    expect(
      (await _coordinator(
        const _Services(hasConsent: false),
      ).initialize()).state,
      AppBootstrapState.needsConsent,
    );
  });

  test('bootstrap distinguishes degraded and fatal failures', () async {
    expect(
      (await _coordinator(const _Services(degraded: true)).initialize()).state,
      AppBootstrapState.degradedOffline,
    );
    expect(
      (await _coordinator(const _Services(fatal: true)).initialize()).state,
      AppBootstrapState.fatalError,
    );
  });
}

AppBootstrapCoordinator _coordinator(_Services services) =>
    AppBootstrapCoordinator(
      configLoader: const _ConfigLoader(),
      services: services,
    );

final class _ConfigLoader implements ApRuntimeConfigLoader {
  const _ConfigLoader();
  @override
  Future<ApRuntimeConfig> load() async => ApRuntimeConfig(
    environment: ApEnvironment.dev,
    flavor: ApFlavor.dev,
    endpoint: ApEndpointConfig(apiBaseUrl: Uri.https('dev.invalid')),
    buildInfo: const ApBuildInfo(
      version: '1.0.0',
      buildNumber: '1',
      commit: 'test',
    ),
    featureFlagNamespace: 'test',
    observabilityEnvironment: 'test',
    allowMockProviders: true,
    minimumVersionSource: 'test',
  );
}

final class _Services implements AppBootstrapServices {
  const _Services({
    this.authenticated = false,
    this.hasConsent = true,
    this.update = AppUpdatePolicy.none,
    this.degraded = false,
    this.fatal = false,
  });
  final bool authenticated;
  final bool hasConsent;
  final AppUpdatePolicy update;
  final bool degraded;
  final bool fatal;

  @override
  Future<AppUpdatePolicy> evaluateMinimumVersion() async => update;
  @override
  Future<void> hydrateLocalContentIndex() async {}
  @override
  Future<void> initializeLogger(ApRuntimeConfig config) async {
    if (fatal) throw StateError('synthetic failure');
  }

  @override
  Future<void> initializeSecureStorage() async {
    if (degraded) throw const AppBootstrapDegradedOffline();
  }

  @override
  Future<FeatureFlagSnapshot> loadCachedFeatureFlags() async =>
      const FeatureFlagSnapshot(<String, Object?>{});
  @override
  Future<void> openLocalDatabase() async {}
  @override
  Future<bool> restoreSessionShell() async => authenticated;
  @override
  Future<bool> hasRequiredConsent() async => hasConsent;
}
