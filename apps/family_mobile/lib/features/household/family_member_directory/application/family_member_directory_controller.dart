import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/data/household_api_providers.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/household/family_member_directory/data/family_member_directory_gateways.dart';
import 'package:family_mobile/features/household/family_member_directory/domain/family_member_directory.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class FamilyMemberDirectoryModel {
  const FamilyMemberDirectoryModel({
    required this.context,
    required this.screenState,
    required this.returnState,
    this.lastKnown,
    this.failureReason,
  });

  factory FamilyMemberDirectoryModel.unavailable() =>
      const FamilyMemberDirectoryModel(
        context: null,
        screenState: ApScreenBlockingError<FamilyMemberDirectorySnapshot>(
          ApFailure(
            code: ApErrorCode.unavailable,
            message: 'family-member-directory-context-unavailable',
          ),
        ),
        returnState: FamilyMemberDirectoryReturnState.standard,
        failureReason: FamilyMemberDirectoryFailureReason.unavailable,
      );

  final FamilyMemberDirectoryContext? context;
  final ApScreenState<FamilyMemberDirectorySnapshot> screenState;
  final FamilyMemberDirectorySnapshot? lastKnown;
  final FamilyMemberDirectoryReturnState returnState;
  final FamilyMemberDirectoryFailureReason? failureReason;

  FamilyMemberDirectoryModel copyWith({
    FamilyMemberDirectoryContext? context,
    ApScreenState<FamilyMemberDirectorySnapshot>? screenState,
    FamilyMemberDirectorySnapshot? lastKnown,
    bool clearLastKnown = false,
    FamilyMemberDirectoryReturnState? returnState,
    FamilyMemberDirectoryFailureReason? failureReason,
    bool clearFailureReason = false,
  }) => FamilyMemberDirectoryModel(
    context: context ?? this.context,
    screenState: screenState ?? this.screenState,
    lastKnown: clearLastKnown ? null : lastKnown ?? this.lastKnown,
    returnState: returnState ?? this.returnState,
    failureReason: clearFailureReason
        ? null
        : failureReason ?? this.failureReason,
  );
}

final Provider<FamilyMemberDirectoryGateway>
familyMemberDirectoryGatewayProvider = Provider<FamilyMemberDirectoryGateway>(
  (Ref ref) => RuntimeConfiguredFamilyMemberDirectoryGateway(
    configLoader: ref.watch(householdRuntimeConfigLoaderProvider),
    tokenProvider: ref.watch(householdBearerTokenProvider),
  ),
);

final Provider<HouseholdCorrelationIdFactory>
familyMemberDirectoryCorrelationIdFactoryProvider =
    Provider<HouseholdCorrelationIdFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final Provider<BreadcrumbRecorder> familyMemberDirectoryTelemetryProvider =
    Provider<BreadcrumbRecorder>((Ref ref) => const NoOpBreadcrumbRecorder());

final NotifierProvider<
  FamilyMemberDirectoryController,
  FamilyMemberDirectoryModel
>
familyMemberDirectoryControllerProvider =
    NotifierProvider<
      FamilyMemberDirectoryController,
      FamilyMemberDirectoryModel
    >(FamilyMemberDirectoryController.new);

final class FamilyMemberDirectoryController
    extends Notifier<FamilyMemberDirectoryModel> {
  var _operationGeneration = 0;

  @override
  FamilyMemberDirectoryModel build() {
    ref.onDispose(() => _operationGeneration += 1);
    return FamilyMemberDirectoryModel.unavailable();
  }

  void begin(
    FamilyMemberDirectoryContext context, {
    FamilyMemberDirectoryReturnState returnState =
        FamilyMemberDirectoryReturnState.standard,
  }) {
    _operationGeneration += 1;
    state = FamilyMemberDirectoryModel(
      context: context,
      screenState: const ApScreenInitial<FamilyMemberDirectorySnapshot>(),
      returnState: returnState,
    );
  }

  Future<FamilyMemberDirectorySnapshot?> load() async {
    final FamilyMemberDirectoryContext? context = state.context;
    if (context == null ||
        state.screenState is ApScreenLoading<FamilyMemberDirectorySnapshot>) {
      return null;
    }
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      screenState: const ApScreenLoading<FamilyMemberDirectorySnapshot>(),
      clearFailureReason: true,
    );
    final ApCorrelationId correlationId = ref
        .read(familyMemberDirectoryCorrelationIdFactoryProvider)
        .nextCorrelationId();
    ref.read(familyMemberDirectoryTelemetryProvider).record(
      'household.members.view.started',
      const <String, Object?>{'screen': 'F-037', 'outcome': 'started'},
    );
    final FamilyMemberDirectoryGatewayResult result = await ref
        .read(familyMemberDirectoryGatewayProvider)
        .load(
          FamilyMemberDirectoryRequest(
            familyId: context.familyId,
            currentAccountId: context.currentAccountId,
            correlationId: correlationId,
          ),
        );
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      FamilyMemberDirectoryGatewaySucceeded(:final snapshot) => _complete(
        snapshot,
      ),
      FamilyMemberDirectoryGatewayFailed(:final reason, :final failure) =>
        _fail(reason, failure),
    };
  }

  Future<FamilyMemberDirectorySnapshot?> retry() => load();

  FamilyMemberDirectorySnapshot? _complete(
    FamilyMemberDirectorySnapshot snapshot,
  ) {
    if (snapshot.completeness != FamilyMemberDirectoryCompleteness.complete ||
        snapshot.members.any(
          (FamilyMemberSummary member) =>
              member.displayName == null || member.displayName!.trim().isEmpty,
        )) {
      return _fail(
        FamilyMemberDirectoryFailureReason.incompleteProjection,
        const ApFailure(
          code: ApErrorCode.unavailable,
          message: 'family-member-directory-projection-incomplete',
        ),
      );
    }
    final ApScreenState<FamilyMemberDirectorySnapshot> nextState =
        snapshot.selfOnly
        ? ApScreenReadOnly<FamilyMemberDirectorySnapshot>(snapshot)
        : ApScreenContent<FamilyMemberDirectorySnapshot>(snapshot);
    state = state.copyWith(
      screenState: nextState,
      lastKnown: snapshot,
      clearFailureReason: true,
    );
    ref
        .read(familyMemberDirectoryTelemetryProvider)
        .record('household.members.view.finished', <String, Object?>{
          'screen': 'F-037',
          'outcome': 'success',
          'projection': snapshot.selfOnly ? 'self_only' : 'managed',
          'pending_group': snapshot.pendingInvitations.isEmpty
              ? 'empty'
              : 'present',
        });
    return snapshot;
  }

  FamilyMemberDirectorySnapshot? _fail(
    FamilyMemberDirectoryFailureReason reason,
    ApFailure failure,
  ) {
    final FamilyMemberDirectorySnapshot? cached = state.lastKnown;
    final ApScreenState<FamilyMemberDirectorySnapshot> nextState =
        switch (reason) {
          FamilyMemberDirectoryFailureReason.offline when cached != null =>
            ApScreenOfflineWithCache<FamilyMemberDirectorySnapshot>(cached),
          FamilyMemberDirectoryFailureReason.offline =>
            const ApScreenOfflineWithoutCache<FamilyMemberDirectorySnapshot>(),
          FamilyMemberDirectoryFailureReason.accessDenied =>
            const ApScreenPermissionDenied<FamilyMemberDirectorySnapshot>(),
          FamilyMemberDirectoryFailureReason.sessionExpired =>
            const ApScreenSessionExpired<FamilyMemberDirectorySnapshot>(),
          FamilyMemberDirectoryFailureReason.malformedProjection ||
          FamilyMemberDirectoryFailureReason.incompleteProjection =>
            ApScreenBlockingError<FamilyMemberDirectorySnapshot>(failure),
          FamilyMemberDirectoryFailureReason.timeout ||
          FamilyMemberDirectoryFailureReason.unavailable ||
          FamilyMemberDirectoryFailureReason.unknown =>
            ApScreenRecoverableError<FamilyMemberDirectorySnapshot>(failure),
        };
    state = state.copyWith(screenState: nextState, failureReason: reason);
    ref
        .read(familyMemberDirectoryTelemetryProvider)
        .record('household.members.view.finished', <String, Object?>{
          'screen': 'F-037',
          'outcome': 'failure',
          'reason': reason.name,
          'has_last_known': cached != null,
        });
    return null;
  }
}
