import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/caregiver_child_access/data/caregiver_child_access_gateways.dart';
import 'package:family_mobile/features/household/caregiver_child_access/domain/caregiver_child_access.dart';
import 'package:family_mobile/features/household/data/household_api_providers.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class CaregiverChildAccessModel {
  const CaregiverChildAccessModel({
    required this.context,
    required this.screenState,
    required this.step,
    required this.selectedChildProfileIds,
    this.snapshot,
    this.failureReason,
  });

  factory CaregiverChildAccessModel.unavailable() =>
      const CaregiverChildAccessModel(
        context: null,
        screenState: ApScreenBlockingError<CaregiverChildAccessSnapshot>(
          ApFailure(
            code: ApErrorCode.unavailable,
            message: 'caregiver-child-access-context-unavailable',
          ),
        ),
        step: CaregiverChildAccessStep.edit,
        selectedChildProfileIds: <String>{},
        failureReason: CaregiverChildAccessFailureReason.unavailable,
      );

  final CaregiverChildAccessContext? context;
  final ApScreenState<CaregiverChildAccessSnapshot> screenState;
  final CaregiverChildAccessStep step;
  final CaregiverChildAccessSnapshot? snapshot;
  final Set<String> selectedChildProfileIds;
  final CaregiverChildAccessFailureReason? failureReason;

  bool get hasChanges {
    final CaregiverChildAccessSnapshot? value = snapshot;
    return value != null &&
        !_sameSet(value.selectedChildProfileIds, selectedChildProfileIds);
  }

  bool get canManage =>
      snapshot?.canManage == true &&
      step == CaregiverChildAccessStep.edit &&
      screenState is ApScreenContent<CaregiverChildAccessSnapshot>;

  CaregiverChildAccessModel copyWith({
    CaregiverChildAccessContext? context,
    ApScreenState<CaregiverChildAccessSnapshot>? screenState,
    CaregiverChildAccessStep? step,
    CaregiverChildAccessSnapshot? snapshot,
    bool clearSnapshot = false,
    Set<String>? selectedChildProfileIds,
    CaregiverChildAccessFailureReason? failureReason,
    bool clearFailureReason = false,
  }) => CaregiverChildAccessModel(
    context: context ?? this.context,
    screenState: screenState ?? this.screenState,
    step: step ?? this.step,
    snapshot: clearSnapshot ? null : snapshot ?? this.snapshot,
    selectedChildProfileIds:
        selectedChildProfileIds ?? this.selectedChildProfileIds,
    failureReason: clearFailureReason
        ? null
        : failureReason ?? this.failureReason,
  );

  static bool _sameSet(Set<String> left, Set<String> right) =>
      left.length == right.length && left.containsAll(right);
}

final Provider<CaregiverChildAccessGateway>
caregiverChildAccessGatewayProvider = Provider<CaregiverChildAccessGateway>(
  (Ref ref) => RuntimeConfiguredCaregiverChildAccessGateway(
    configLoader: ref.watch(householdRuntimeConfigLoaderProvider),
    tokenProvider: ref.watch(householdBearerTokenProvider),
  ),
);

final Provider<HouseholdCommandMetadataFactory>
caregiverChildAccessCommandMetadataFactoryProvider =
    Provider<HouseholdCommandMetadataFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final Provider<HouseholdCorrelationIdFactory>
caregiverChildAccessCorrelationIdFactoryProvider =
    Provider<HouseholdCorrelationIdFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final Provider<BreadcrumbRecorder> caregiverChildAccessTelemetryProvider =
    Provider<BreadcrumbRecorder>((Ref ref) => const NoOpBreadcrumbRecorder());

final NotifierProvider<
  CaregiverChildAccessController,
  CaregiverChildAccessModel
>
caregiverChildAccessControllerProvider =
    NotifierProvider<CaregiverChildAccessController, CaregiverChildAccessModel>(
      CaregiverChildAccessController.new,
    );

final class CaregiverChildAccessController
    extends Notifier<CaregiverChildAccessModel> {
  CaregiverChildAccessUpdateRequest? _pendingIntent;
  var _operationGeneration = 0;

  @override
  CaregiverChildAccessModel build() {
    ref.onDispose(() => _operationGeneration += 1);
    return CaregiverChildAccessModel.unavailable();
  }

  void begin(CaregiverChildAccessContext context) {
    _operationGeneration += 1;
    _pendingIntent = null;
    state = CaregiverChildAccessModel(
      context: context,
      screenState: const ApScreenInitial<CaregiverChildAccessSnapshot>(),
      step: CaregiverChildAccessStep.edit,
      selectedChildProfileIds: const <String>{},
    );
  }

  Future<CaregiverChildAccessSnapshot?> load() async {
    final CaregiverChildAccessContext? context = state.context;
    if (context == null ||
        state.screenState is ApScreenLoading<CaregiverChildAccessSnapshot>) {
      return null;
    }
    final int generation = ++_operationGeneration;
    _pendingIntent = null;
    state = state.copyWith(
      screenState: const ApScreenLoading<CaregiverChildAccessSnapshot>(),
      step: CaregiverChildAccessStep.edit,
      clearFailureReason: true,
    );
    final ApCorrelationId correlationId = ref
        .read(caregiverChildAccessCorrelationIdFactoryProvider)
        .nextCorrelationId();
    ref.read(caregiverChildAccessTelemetryProvider).record(
      'household.caregiver_child_access.view.started',
      const <String, Object?>{'screen': 'F-040', 'outcome': 'started'},
    );
    final CaregiverChildAccessLoadResult result = await ref
        .read(caregiverChildAccessGatewayProvider)
        .load(
          CaregiverChildAccessLoadRequest(
            familyId: context.familyId,
            memberId: context.memberId,
            correlationId: correlationId,
          ),
        );
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      CaregiverChildAccessLoadSucceeded(:final snapshot) => _completeLoad(
        snapshot,
      ),
      CaregiverChildAccessLoadFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
      ),
    };
  }

  void toggleChild(String childProfileId) {
    final CaregiverChildAccessSnapshot? snapshot = state.snapshot;
    if (!state.canManage ||
        snapshot == null ||
        !snapshot.childOptions.any(
          (CaregiverChildOption option) =>
              option.childProfileId == childProfileId,
        )) {
      return;
    }
    _operationGeneration += 1;
    _pendingIntent = null;
    final Set<String> selected = <String>{...state.selectedChildProfileIds};
    selected.contains(childProfileId)
        ? selected.remove(childProfileId)
        : selected.add(childProfileId);
    state = state.copyWith(
      selectedChildProfileIds: Set<String>.unmodifiable(selected),
      clearFailureReason: true,
    );
  }

  bool review() {
    if (!state.canManage || !state.hasChanges || !_selectionIsValid()) {
      return false;
    }
    _operationGeneration += 1;
    _pendingIntent = null;
    state = state.copyWith(
      step: CaregiverChildAccessStep.confirmation,
      screenState: ApScreenContent<CaregiverChildAccessSnapshot>(
        state.snapshot!,
      ),
      clearFailureReason: true,
    );
    return true;
  }

  void edit() {
    final CaregiverChildAccessSnapshot? snapshot = state.snapshot;
    if (snapshot == null ||
        state.screenState is ApScreenLoading<CaregiverChildAccessSnapshot>) {
      return;
    }
    _operationGeneration += 1;
    _pendingIntent = null;
    state = state.copyWith(
      step: CaregiverChildAccessStep.edit,
      screenState: ApScreenContent<CaregiverChildAccessSnapshot>(snapshot),
      clearFailureReason: true,
    );
  }

  Future<CaregiverChildAccessReceipt?> submit() async {
    final CaregiverChildAccessContext? context = state.context;
    final CaregiverChildAccessSnapshot? snapshot = state.snapshot;
    if (context == null ||
        snapshot == null ||
        state.step != CaregiverChildAccessStep.confirmation ||
        state.screenState is ApScreenLoading<CaregiverChildAccessSnapshot> ||
        !state.hasChanges ||
        !_selectionIsValid()) {
      return null;
    }
    final HouseholdCommandMetadata metadata = ref
        .read(caregiverChildAccessCommandMetadataFactoryProvider)
        .next();
    final CaregiverChildAccessUpdateRequest request =
        CaregiverChildAccessUpdateRequest(
          familyId: context.familyId,
          memberId: context.memberId,
          expectedVersion: snapshot.memberVersion,
          childProfileIds: state.selectedChildProfileIds.toList(growable: false)
            ..sort(),
          stepUpIntentId: context.stepUpIntentId,
          correlationId: metadata.correlationId,
          idempotencyKey: metadata.idempotencyKey,
        );
    _pendingIntent = request;
    return _executeUpdate(request);
  }

  Future<Object?> retry() async {
    final CaregiverChildAccessUpdateRequest? pending = _pendingIntent;
    if (pending != null &&
        state.failureReason == CaregiverChildAccessFailureReason.timeout) {
      return _executeUpdate(pending);
    }
    return load();
  }

  CaregiverChildAccessSnapshot? _completeLoad(
    CaregiverChildAccessSnapshot snapshot,
  ) {
    final CaregiverChildAccessContext? context = state.context;
    final Set<String> optionIds = snapshot.childOptions
        .map((CaregiverChildOption option) => option.childProfileId)
        .toSet();
    final bool valid =
        context != null &&
        snapshot.familyId == context.familyId &&
        snapshot.memberId == context.memberId &&
        snapshot.completeness == CaregiverChildAccessCompleteness.complete &&
        snapshot.caregiverDisplayName.trim().isNotEmpty &&
        snapshot.memberVersion > 0 &&
        snapshot.authorizationVersion > 0 &&
        optionIds.length == snapshot.childOptions.length &&
        optionIds.containsAll(snapshot.selectedChildProfileIds) &&
        snapshot.childOptions.every(
          (CaregiverChildOption option) =>
              (option.nickname == null || option.nickname!.trim().isNotEmpty) &&
              option.version > 0,
        );
    if (!valid) {
      return _fail(
        CaregiverChildAccessFailureReason.incompleteProjection,
        const ApFailure(
          code: ApErrorCode.unavailable,
          message: 'caregiver-child-access-projection-incomplete',
        ),
      );
    }
    final ApScreenState<CaregiverChildAccessSnapshot> nextState =
        snapshot.childOptions.isEmpty
        ? const ApScreenEmpty<CaregiverChildAccessSnapshot>()
        : snapshot.canManage
        ? ApScreenContent<CaregiverChildAccessSnapshot>(snapshot)
        : ApScreenReadOnly<CaregiverChildAccessSnapshot>(snapshot);
    state = state.copyWith(
      screenState: nextState,
      step: CaregiverChildAccessStep.edit,
      snapshot: snapshot,
      selectedChildProfileIds: Set<String>.unmodifiable(
        snapshot.selectedChildProfileIds,
      ),
      clearFailureReason: true,
    );
    ref.read(caregiverChildAccessTelemetryProvider).record(
      'household.caregiver_child_access.view.finished',
      <String, Object?>{
        'screen': 'F-040',
        'outcome': 'success',
        'profile_count': snapshot.childOptions.length,
        'selected_count': snapshot.selectedChildProfileIds.length,
        'mode': snapshot.canManage ? 'manage' : 'read_only',
      },
    );
    return snapshot;
  }

  Future<CaregiverChildAccessReceipt?> _executeUpdate(
    CaregiverChildAccessUpdateRequest request,
  ) async {
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      screenState: const ApScreenLoading<CaregiverChildAccessSnapshot>(),
      clearFailureReason: true,
    );
    ref.read(caregiverChildAccessTelemetryProvider).record(
      'household.caregiver_child_access.update.started',
      <String, Object?>{
        'screen': 'F-040',
        'outcome': 'started',
        'selected_count': request.childProfileIds.length,
      },
    );
    final CaregiverChildAccessUpdateResult result = await ref
        .read(caregiverChildAccessGatewayProvider)
        .update(request);
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      CaregiverChildAccessUpdateSucceeded(:final receipt) => _completeUpdate(
        request,
        receipt,
      ),
      CaregiverChildAccessUpdateFailed(:final reason, :final failure) =>
        _failUpdate(reason, failure),
    };
  }

  CaregiverChildAccessReceipt? _completeUpdate(
    CaregiverChildAccessUpdateRequest request,
    CaregiverChildAccessReceipt receipt,
  ) {
    final CaregiverChildAccessSnapshot? current = state.snapshot;
    if (current == null ||
        receipt.familyId != request.familyId ||
        receipt.memberId != request.memberId ||
        receipt.version <= request.expectedVersion ||
        !_sameListValues(receipt.childProfileIds, request.childProfileIds)) {
      return _failUpdate(
        CaregiverChildAccessFailureReason.malformedProjection,
        ApFailure(
          code: ApErrorCode.unknown,
          message: 'caregiver-child-access-response-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
    final CaregiverChildAccessSnapshot updated = current.copyWith(
      memberVersion: receipt.version,
      authorizationVersion: receipt.authorizationVersion,
      selectedChildProfileIds: Set<String>.unmodifiable(
        receipt.childProfileIds,
      ),
    );
    _pendingIntent = null;
    state = state.copyWith(
      screenState: ApScreenContent<CaregiverChildAccessSnapshot>(updated),
      step: CaregiverChildAccessStep.success,
      snapshot: updated,
      selectedChildProfileIds: Set<String>.unmodifiable(
        receipt.childProfileIds,
      ),
      clearFailureReason: true,
    );
    ref.read(caregiverChildAccessTelemetryProvider).record(
      'household.caregiver_child_access.update.finished',
      <String, Object?>{
        'screen': 'F-040',
        'outcome': 'success',
        'selected_count': receipt.childProfileIds.length,
      },
    );
    return receipt;
  }

  CaregiverChildAccessReceipt? _failUpdate(
    CaregiverChildAccessFailureReason reason,
    ApFailure failure,
  ) {
    _fail(reason, failure);
    return null;
  }

  CaregiverChildAccessSnapshot? _fail(
    CaregiverChildAccessFailureReason reason,
    ApFailure failure,
  ) {
    final CaregiverChildAccessSnapshot? cached = state.snapshot;
    final ApScreenState<CaregiverChildAccessSnapshot> nextState =
        switch (reason) {
          CaregiverChildAccessFailureReason.offline when cached != null =>
            ApScreenOfflineWithCache<CaregiverChildAccessSnapshot>(cached),
          CaregiverChildAccessFailureReason.offline =>
            const ApScreenOfflineWithoutCache<CaregiverChildAccessSnapshot>(),
          CaregiverChildAccessFailureReason.accessDenied =>
            const ApScreenPermissionDenied<CaregiverChildAccessSnapshot>(),
          CaregiverChildAccessFailureReason.sessionExpired ||
          CaregiverChildAccessFailureReason.recentAuthenticationRequired =>
            const ApScreenSessionExpired<CaregiverChildAccessSnapshot>(),
          CaregiverChildAccessFailureReason.auditFailed ||
          CaregiverChildAccessFailureReason.malformedProjection ||
          CaregiverChildAccessFailureReason.incompleteProjection =>
            ApScreenBlockingError<CaregiverChildAccessSnapshot>(failure),
          CaregiverChildAccessFailureReason.staleVersion ||
          CaregiverChildAccessFailureReason.childScopeInvalid ||
          CaregiverChildAccessFailureReason.idempotencyConflict ||
          CaregiverChildAccessFailureReason.timeout ||
          CaregiverChildAccessFailureReason.unavailable ||
          CaregiverChildAccessFailureReason.unknown =>
            ApScreenRecoverableError<CaregiverChildAccessSnapshot>(failure),
        };
    state = state.copyWith(screenState: nextState, failureReason: reason);
    ref.read(caregiverChildAccessTelemetryProvider).record(
      'household.caregiver_child_access.update.finished',
      <String, Object?>{
        'screen': 'F-040',
        'outcome': 'failure',
        'reason': reason.name,
        'has_last_known': cached != null,
      },
    );
    return null;
  }

  bool _selectionIsValid() {
    final CaregiverChildAccessSnapshot? snapshot = state.snapshot;
    if (snapshot == null) {
      return false;
    }
    final Set<String> allowed = snapshot.childOptions
        .map((CaregiverChildOption option) => option.childProfileId)
        .toSet();
    return allowed.containsAll(state.selectedChildProfileIds);
  }

  static bool _sameListValues(List<String> left, List<String> right) {
    final List<String> sortedLeft = <String>[...left]..sort();
    final List<String> sortedRight = <String>[...right]..sort();
    if (sortedLeft.length != sortedRight.length) {
      return false;
    }
    for (var index = 0; index < sortedLeft.length; index += 1) {
      if (sortedLeft[index] != sortedRight[index]) {
        return false;
      }
    }
    return true;
  }
}
