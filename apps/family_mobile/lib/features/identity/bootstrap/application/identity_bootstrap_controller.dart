import 'dart:async';

import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/app/bootstrap/app_bootstrap.dart';
import 'package:family_mobile/app/bootstrap/foundation_bootstrap_services.dart';
import 'package:family_mobile/app/errors/global_error_handling.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum IdentityBootstrapDestination { publicEntry, parentHome }

final class IdentityBootstrapReady {
  const IdentityBootstrapReady({
    required this.destination,
    required this.completed,
  });

  final IdentityBootstrapDestination destination;
  final bool completed;
}

final Provider<AppBootstrapCoordinator> appBootstrapCoordinatorProvider =
    Provider<AppBootstrapCoordinator>(
      (Ref ref) => const AppBootstrapCoordinator(
        configLoader: ApCompileTimeConfigLoader(ApFlavor.dev),
        services: FoundationBootstrapServices(),
      ),
    );

final Provider<ApErrorReporter> bootstrapFailureReporterProvider =
    Provider<ApErrorReporter>((Ref ref) => const NoOpErrorReporter());

final NotifierProvider<
  IdentityBootstrapController,
  ApScreenState<IdentityBootstrapReady>
>
identityBootstrapControllerProvider =
    NotifierProvider<
      IdentityBootstrapController,
      ApScreenState<IdentityBootstrapReady>
    >(IdentityBootstrapController.new);

final class IdentityBootstrapController
    extends Notifier<ApScreenState<IdentityBootstrapReady>> {
  bool _initializationScheduled = false;

  @override
  ApScreenState<IdentityBootstrapReady> build() {
    if (!_initializationScheduled) {
      _initializationScheduled = true;
      unawaited(Future<void>.microtask(initialize));
    }
    return const ApScreenInitial<IdentityBootstrapReady>();
  }

  Future<void> initialize() async {
    state = const ApScreenLoading<IdentityBootstrapReady>();
    final AppBootstrapSnapshot snapshot = await ref
        .read(appBootstrapCoordinatorProvider)
        .initialize();
    state = await _mapSnapshot(snapshot);
  }

  Future<ApScreenState<IdentityBootstrapReady>> _mapSnapshot(
    AppBootstrapSnapshot snapshot,
  ) async {
    switch (snapshot.state) {
      case AppBootstrapState.unauthenticated:
        return const ApScreenContent<IdentityBootstrapReady>(
          IdentityBootstrapReady(
            destination: IdentityBootstrapDestination.publicEntry,
            completed: true,
          ),
        );
      case AppBootstrapState.authenticated:
        return const ApScreenContent<IdentityBootstrapReady>(
          IdentityBootstrapReady(
            destination: IdentityBootstrapDestination.parentHome,
            completed: true,
          ),
        );
      case AppBootstrapState.degradedOffline:
        return const ApScreenOfflineWithoutCache<IdentityBootstrapReady>();
      case AppBootstrapState.needsRequiredUpdate:
      case AppBootstrapState.needsConsent:
        return const ApScreenBlockingError<IdentityBootstrapReady>(
          ApFailure(
            code: ApErrorCode.authorization,
            message: 'bootstrap-requires-safe-exit',
          ),
        );
      case AppBootstrapState.fatalError:
        if (snapshot.failure case final Object failure) {
          await ref
              .read(bootstrapFailureReporterProvider)
              .report(failure, StackTrace.current);
        }
        return const ApScreenBlockingError<IdentityBootstrapReady>(
          ApFailure(
            code: ApErrorCode.unavailable,
            message: 'bootstrap-unavailable',
          ),
        );
      case AppBootstrapState.coldStart:
      case AppBootstrapState.initializing:
        return const ApScreenLoading<IdentityBootstrapReady>();
    }
  }
}
