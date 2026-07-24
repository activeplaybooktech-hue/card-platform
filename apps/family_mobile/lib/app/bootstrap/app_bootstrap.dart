import 'package:ap_feature_flags/ap_feature_flags.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';

enum AppBootstrapState {
  coldStart,
  initializing,
  needsRequiredUpdate,
  needsConsent,
  unauthenticated,
  authenticated,
  degradedOffline,
  fatalError,
}

enum AppBootstrapFailureKind { recoverable, degradedOffline, fatal }

final class AppBootstrapSnapshot {
  const AppBootstrapSnapshot({required this.state, this.config, this.failure});

  final AppBootstrapState state;
  final ApRuntimeConfig? config;
  final Object? failure;
}

abstract interface class AppBootstrapServices {
  Future<void> initializeLogger(ApRuntimeConfig config);
  Future<void> initializeSecureStorage();
  Future<void> openLocalDatabase();
  Future<FeatureFlagSnapshot> loadCachedFeatureFlags();
  Future<bool> restoreSessionShell();
  Future<AppUpdatePolicy> evaluateMinimumVersion();
  Future<bool> hasRequiredConsent();
  Future<void> hydrateLocalContentIndex();
}

final class AppBootstrapCoordinator {
  const AppBootstrapCoordinator({
    required this.configLoader,
    required this.services,
    this.validator = const ApRuntimeConfigValidator(),
  });

  final ApRuntimeConfigLoader configLoader;
  final AppBootstrapServices services;
  final ApRuntimeConfigValidator validator;

  Future<AppBootstrapSnapshot> initialize() async {
    ApRuntimeConfig? config;
    try {
      config = await configLoader.load();
      validator.validate(config);
      await services.initializeLogger(config);
      await services.initializeSecureStorage();
      await services.openLocalDatabase();
      await services.loadCachedFeatureFlags();
      final bool authenticated = await services.restoreSessionShell();
      final AppUpdatePolicy update = await services.evaluateMinimumVersion();
      if (update == AppUpdatePolicy.requiredUpdate ||
          update == AppUpdatePolicy.securityBlock) {
        return AppBootstrapSnapshot(
          state: AppBootstrapState.needsRequiredUpdate,
          config: config,
        );
      }
      if (!await services.hasRequiredConsent()) {
        return AppBootstrapSnapshot(
          state: AppBootstrapState.needsConsent,
          config: config,
        );
      }
      await services.hydrateLocalContentIndex();
      return AppBootstrapSnapshot(
        state: authenticated
            ? AppBootstrapState.authenticated
            : AppBootstrapState.unauthenticated,
        config: config,
      );
    } on AppBootstrapDegradedOffline catch (error) {
      return AppBootstrapSnapshot(
        state: AppBootstrapState.degradedOffline,
        config: config,
        failure: error,
      );
    } catch (error) {
      return AppBootstrapSnapshot(
        state: AppBootstrapState.fatalError,
        config: config,
        failure: error,
      );
    }
  }
}

final class AppBootstrapDegradedOffline implements Exception {
  const AppBootstrapDegradedOffline();
}
