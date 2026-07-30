import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/data/household_api_providers.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/household/household_creation/data/household_creation_gateways.dart';
import 'package:family_mobile/features/household/household_creation/domain/household_creation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum HouseholdDisplayNameIssue { tooLong }

final class HouseholdCreationModel {
  const HouseholdCreationModel({
    required this.draft,
    required this.screenState,
    this.displayNameIssue,
    this.failureReason,
  });

  factory HouseholdCreationModel.initial() => const HouseholdCreationModel(
    draft: HouseholdCreationDraft(),
    screenState: ApScreenInitial<HouseholdCreationReceipt>(),
  );

  final HouseholdCreationDraft draft;
  final ApScreenState<HouseholdCreationReceipt> screenState;
  final HouseholdDisplayNameIssue? displayNameIssue;
  final HouseholdCreationFailureReason? failureReason;

  HouseholdCreationModel copyWith({
    HouseholdCreationDraft? draft,
    ApScreenState<HouseholdCreationReceipt>? screenState,
    HouseholdDisplayNameIssue? displayNameIssue,
    bool clearDisplayNameIssue = false,
    HouseholdCreationFailureReason? failureReason,
    bool clearFailureReason = false,
  }) => HouseholdCreationModel(
    draft: draft ?? this.draft,
    screenState: screenState ?? this.screenState,
    displayNameIssue: clearDisplayNameIssue
        ? null
        : displayNameIssue ?? this.displayNameIssue,
    failureReason: clearFailureReason
        ? null
        : failureReason ?? this.failureReason,
  );
}

final Provider<HouseholdCreationGateway> householdCreationGatewayProvider =
    Provider<HouseholdCreationGateway>(
      (Ref ref) => RuntimeConfiguredHouseholdCreationGateway(
        configLoader: ref.watch(householdRuntimeConfigLoaderProvider),
        tokenProvider: ref.watch(householdBearerTokenProvider),
      ),
    );

final Provider<HouseholdCommandMetadataFactory>
householdCommandMetadataFactoryProvider =
    Provider<HouseholdCommandMetadataFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final Provider<BreadcrumbRecorder> householdCreationTelemetryProvider =
    Provider<BreadcrumbRecorder>((Ref ref) => const NoOpBreadcrumbRecorder());

final NotifierProvider<HouseholdCreationController, HouseholdCreationModel>
householdCreationControllerProvider =
    NotifierProvider<HouseholdCreationController, HouseholdCreationModel>(
      HouseholdCreationController.new,
    );

final class HouseholdCreationController
    extends Notifier<HouseholdCreationModel> {
  HouseholdCreationRequest? _pendingIntent;
  var _operationGeneration = 0;

  @override
  HouseholdCreationModel build() {
    ref.onDispose(() => _operationGeneration += 1);
    return HouseholdCreationModel.initial();
  }

  void begin() {
    _operationGeneration += 1;
    _pendingIntent = null;
    state = HouseholdCreationModel.initial();
  }

  void updateDisplayName(String value) {
    if (state.screenState is ApScreenLoading<HouseholdCreationReceipt>) {
      return;
    }
    _operationGeneration += 1;
    _pendingIntent = null;
    state = state.copyWith(
      draft: state.draft.copyWith(displayName: value),
      screenState: const ApScreenInitial<HouseholdCreationReceipt>(),
      clearDisplayNameIssue: true,
      clearFailureReason: true,
    );
  }

  Future<HouseholdCreationReceipt?> submit() async {
    if (state.screenState is ApScreenLoading<HouseholdCreationReceipt>) {
      return null;
    }
    final String normalizedName = state.draft.displayName.trim();
    if (normalizedName.length > 120) {
      state = state.copyWith(
        displayNameIssue: HouseholdDisplayNameIssue.tooLong,
        screenState: const ApScreenInitial<HouseholdCreationReceipt>(),
      );
      return null;
    }
    final HouseholdCommandMetadata metadata = ref
        .read(householdCommandMetadataFactoryProvider)
        .next();
    final HouseholdCreationRequest request = HouseholdCreationRequest(
      displayName: normalizedName.isEmpty ? null : normalizedName,
      correlationId: metadata.correlationId,
      idempotencyKey: metadata.idempotencyKey,
    );
    _pendingIntent = request;
    return _execute(request);
  }

  Future<HouseholdCreationReceipt?> retry() async {
    final HouseholdCreationRequest? request = _pendingIntent;
    if (request == null ||
        state.failureReason ==
            HouseholdCreationFailureReason.idempotencyConflict) {
      return null;
    }
    return _execute(request);
  }

  Future<HouseholdCreationReceipt?> _execute(
    HouseholdCreationRequest request,
  ) async {
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      screenState: const ApScreenLoading<HouseholdCreationReceipt>(),
      clearDisplayNameIssue: true,
      clearFailureReason: true,
    );
    ref.read(householdCreationTelemetryProvider).record(
      'household.create.started',
      const <String, Object?>{'screen': 'F-008', 'outcome': 'started'},
    );
    final HouseholdCreationGatewayResult result = await ref
        .read(householdCreationGatewayProvider)
        .create(request);
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      HouseholdCreationGatewaySucceeded(
        receipt: final HouseholdCreationReceipt receipt,
      ) =>
        _complete(receipt),
      HouseholdCreationGatewayFailed(
        reason: final HouseholdCreationFailureReason reason,
        failure: final ApFailure failure,
      ) =>
        _fail(reason, failure),
    };
  }

  HouseholdCreationReceipt _complete(HouseholdCreationReceipt receipt) {
    _pendingIntent = null;
    state = state.copyWith(
      screenState: ApScreenContent<HouseholdCreationReceipt>(receipt),
      clearFailureReason: true,
    );
    ref.read(householdCreationTelemetryProvider).record(
      'household.create.finished',
      const <String, Object?>{'screen': 'F-008', 'outcome': 'success'},
    );
    return receipt;
  }

  HouseholdCreationReceipt? _fail(
    HouseholdCreationFailureReason reason,
    ApFailure failure,
  ) {
    final ApScreenState<HouseholdCreationReceipt> nextState = switch (reason) {
      HouseholdCreationFailureReason.offline =>
        const ApScreenOfflineWithoutCache<HouseholdCreationReceipt>(),
      HouseholdCreationFailureReason.accessDenied =>
        const ApScreenPermissionDenied<HouseholdCreationReceipt>(),
      HouseholdCreationFailureReason.sessionExpired =>
        const ApScreenSessionExpired<HouseholdCreationReceipt>(),
      HouseholdCreationFailureReason.memberLimit ||
      HouseholdCreationFailureReason.auditFailed ||
      HouseholdCreationFailureReason.unavailable =>
        ApScreenBlockingError<HouseholdCreationReceipt>(failure),
      HouseholdCreationFailureReason.duplicateUnconfirmed ||
      HouseholdCreationFailureReason.idempotencyConflict ||
      HouseholdCreationFailureReason.timeout ||
      HouseholdCreationFailureReason.unknown =>
        ApScreenRecoverableError<HouseholdCreationReceipt>(failure),
    };
    state = state.copyWith(screenState: nextState, failureReason: reason);
    ref.read(householdCreationTelemetryProvider).record(
      'household.create.finished',
      <String, Object?>{
        'screen': 'F-008',
        'outcome': 'failure',
        'reason': reason.name,
      },
    );
    return null;
  }
}
