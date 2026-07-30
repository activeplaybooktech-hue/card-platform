import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/data/household_api_providers.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/household/parent_home/data/parent_home_gateways.dart';
import 'package:family_mobile/features/household/parent_home/domain/parent_home.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<ParentHomeGateway> parentHomeGatewayProvider =
    Provider<ParentHomeGateway>(
      (Ref ref) => RuntimeConfiguredParentHomeGateway(
        configLoader: ref.watch(householdRuntimeConfigLoaderProvider),
        tokenProvider: ref.watch(householdBearerTokenProvider),
      ),
    );

final Provider<HouseholdCorrelationIdFactory>
parentHomeCorrelationIdFactoryProvider =
    Provider<HouseholdCorrelationIdFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final Provider<BreadcrumbRecorder> parentHomeTelemetryProvider =
    Provider<BreadcrumbRecorder>((Ref ref) => const NoOpBreadcrumbRecorder());

final NotifierProvider<ParentHomeController, ApScreenState<ParentHomeSnapshot>>
parentHomeControllerProvider =
    NotifierProvider<ParentHomeController, ApScreenState<ParentHomeSnapshot>>(
      ParentHomeController.new,
    );

final class ParentHomeController
    extends Notifier<ApScreenState<ParentHomeSnapshot>> {
  var _operationGeneration = 0;
  ParentHomeSnapshot? _lastKnown;
  String? _preferredFamilyId;

  @override
  ApScreenState<ParentHomeSnapshot> build() {
    ref.onDispose(() => _operationGeneration += 1);
    return const ApScreenInitial<ParentHomeSnapshot>();
  }

  Future<ParentHomeSnapshot?> load({String? preferredFamilyId}) async {
    if (state is ApScreenLoading<ParentHomeSnapshot>) {
      return null;
    }
    _preferredFamilyId = preferredFamilyId ?? _preferredFamilyId;
    final int generation = ++_operationGeneration;
    state = const ApScreenLoading<ParentHomeSnapshot>();
    final ApCorrelationId correlationId = ref
        .read(parentHomeCorrelationIdFactoryProvider)
        .nextCorrelationId();
    ref.read(parentHomeTelemetryProvider).record(
      'household.parent_home.view.started',
      const <String, Object?>{
        'screen': 'SCREEN-IH-PARENT-HOME',
        'outcome': 'started',
      },
    );
    final ParentHomeGatewayResult result = await ref
        .read(parentHomeGatewayProvider)
        .load(
          ParentHomeRequest(
            correlationId: correlationId,
            preferredFamilyId: _preferredFamilyId,
          ),
        );
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      ParentHomeGatewaySucceeded(:final snapshot) => _complete(snapshot),
      ParentHomeGatewayFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
      ),
    };
  }

  Future<ParentHomeSnapshot?> retry() => load();

  ParentHomeSnapshot _complete(ParentHomeSnapshot snapshot) {
    _lastKnown = snapshot;
    state = ApScreenContent<ParentHomeSnapshot>(snapshot);
    ref
        .read(parentHomeTelemetryProvider)
        .record('household.parent_home.view.finished', <String, Object?>{
          'screen': 'SCREEN-IH-PARENT-HOME',
          'outcome': 'success',
          'child_group': snapshot.children.isEmpty ? 'empty' : 'present',
          'pending_group': snapshot.pendingInvitationCount == 0
              ? 'empty'
              : 'present',
        });
    return snapshot;
  }

  ParentHomeSnapshot? _fail(ParentHomeFailureReason reason, ApFailure failure) {
    final ParentHomeSnapshot? cached = _lastKnown;
    state = switch (reason) {
      ParentHomeFailureReason.noHousehold =>
        const ApScreenEmpty<ParentHomeSnapshot>(),
      ParentHomeFailureReason.offline when cached != null =>
        ApScreenOfflineWithCache<ParentHomeSnapshot>(cached),
      ParentHomeFailureReason.offline =>
        const ApScreenOfflineWithoutCache<ParentHomeSnapshot>(),
      ParentHomeFailureReason.accessDenied =>
        const ApScreenPermissionDenied<ParentHomeSnapshot>(),
      ParentHomeFailureReason.sessionExpired =>
        const ApScreenSessionExpired<ParentHomeSnapshot>(),
      ParentHomeFailureReason.familySelectionRequired ||
      ParentHomeFailureReason.malformedProjection =>
        ApScreenBlockingError<ParentHomeSnapshot>(failure),
      ParentHomeFailureReason.timeout ||
      ParentHomeFailureReason.unavailable ||
      ParentHomeFailureReason.unknown =>
        ApScreenRecoverableError<ParentHomeSnapshot>(failure),
    };
    ref
        .read(parentHomeTelemetryProvider)
        .record('household.parent_home.view.finished', <String, Object?>{
          'screen': 'SCREEN-IH-PARENT-HOME',
          'outcome': 'failure',
          'reason': reason.name,
          'has_last_known': cached != null,
        });
    return null;
  }
}
