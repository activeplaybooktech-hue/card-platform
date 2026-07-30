import 'dart:async';

import 'package:ap_feature_flags/ap_feature_flags.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/app/bootstrap/app_bootstrap.dart';
import 'package:family_mobile/app/errors/global_error_handling.dart';
import 'package:family_mobile/features/identity/bootstrap/application/identity_bootstrap_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps authenticated and unauthenticated bootstrap outcomes', () async {
    final ApScreenState<IdentityBootstrapReady> publicState = await _initialize(
      const _Services(),
    );
    final ApScreenState<IdentityBootstrapReady> authenticatedState =
        await _initialize(const _Services(authenticated: true));

    expect(publicState, isA<ApScreenContent<IdentityBootstrapReady>>());
    expect(
      (publicState as ApScreenContent<IdentityBootstrapReady>)
          .value
          .destination,
      IdentityBootstrapDestination.publicEntry,
    );
    expect(
      (authenticatedState as ApScreenContent<IdentityBootstrapReady>)
          .value
          .destination,
      IdentityBootstrapDestination.parentHome,
    );
  });

  test('maps degraded startup to the explicit offline state', () async {
    expect(
      await _initialize(const _Services(degraded: true)),
      isA<ApScreenOfflineWithoutCache<IdentityBootstrapReady>>(),
    );
  });

  test('reports fatal startup without exposing the raw failure', () async {
    final _RecordingReporter reporter = _RecordingReporter();
    final ApScreenState<IdentityBootstrapReady> state = await _initialize(
      const _Services(fatal: true),
      reporter: reporter,
    );

    expect(state, isA<ApScreenBlockingError<IdentityBootstrapReady>>());
    expect(reporter.failures, hasLength(1));
    expect(
      (state as ApScreenBlockingError<IdentityBootstrapReady>).failure.message,
      'bootstrap-unavailable',
    );
  });
}

Future<ApScreenState<IdentityBootstrapReady>> _initialize(
  _Services services, {
  ApErrorReporter reporter = const NoOpErrorReporter(),
}) async {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      appBootstrapCoordinatorProvider.overrideWithValue(
        AppBootstrapCoordinator(
          configLoader: const _ConfigLoader(),
          services: services,
        ),
      ),
      bootstrapFailureReporterProvider.overrideWithValue(reporter),
    ],
  );
  addTearDown(container.dispose);
  final Completer<ApScreenState<IdentityBootstrapReady>> result =
      Completer<ApScreenState<IdentityBootstrapReady>>();
  final ProviderSubscription<ApScreenState<IdentityBootstrapReady>>
  subscription = container.listen(identityBootstrapControllerProvider, (
    ApScreenState<IdentityBootstrapReady>? previous,
    ApScreenState<IdentityBootstrapReady> next,
  ) {
    if (next is! ApScreenInitial<IdentityBootstrapReady> &&
        next is! ApScreenLoading<IdentityBootstrapReady> &&
        !result.isCompleted) {
      result.complete(next);
    }
  }, fireImmediately: true);
  addTearDown(subscription.close);
  return result.future.timeout(const Duration(seconds: 2));
}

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
      commit: 'synthetic',
    ),
    featureFlagNamespace: 'synthetic',
    observabilityEnvironment: 'test',
    allowMockProviders: true,
    minimumVersionSource: 'synthetic',
  );
}

final class _Services implements AppBootstrapServices {
  const _Services({
    this.authenticated = false,
    this.degraded = false,
    this.fatal = false,
  });

  final bool authenticated;
  final bool degraded;
  final bool fatal;

  @override
  Future<AppUpdatePolicy> evaluateMinimumVersion() async =>
      AppUpdatePolicy.none;

  @override
  Future<void> hydrateLocalContentIndex() async {}

  @override
  Future<void> initializeLogger(ApRuntimeConfig config) async {
    if (fatal) {
      throw StateError('synthetic bootstrap failure');
    }
  }

  @override
  Future<void> initializeSecureStorage() async {
    if (degraded) {
      throw const AppBootstrapDegradedOffline();
    }
  }

  @override
  Future<FeatureFlagSnapshot> loadCachedFeatureFlags() async =>
      const FeatureFlagSnapshot(<String, Object?>{});

  @override
  Future<void> openLocalDatabase() async {}

  @override
  Future<bool> restoreSessionShell() async => authenticated;

  @override
  Future<bool> hasRequiredConsent() async => true;
}

final class _RecordingReporter implements ApErrorReporter {
  final List<Object> failures = <Object>[];

  @override
  Future<void> report(
    Object error,
    StackTrace stack, {
    ApCorrelationId? correlationId,
  }) async {
    failures.add(error);
  }
}
