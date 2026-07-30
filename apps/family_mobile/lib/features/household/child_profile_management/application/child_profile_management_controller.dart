import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/child_profile_management/data/child_profile_management_gateways.dart';
import 'package:family_mobile/features/household/child_profile_management/domain/child_profile_management.dart';
import 'package:family_mobile/features/household/data/household_api_providers.dart';
import 'package:family_mobile/features/household/domain/child_profile_fields.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class ChildProfileManagementModel {
  const ChildProfileManagementModel({
    required this.context,
    required this.draft,
    required this.step,
    required this.screenState,
    this.snapshot,
    this.fieldIssues = const <ChildProfileFieldIssue>{},
    this.failureReason,
    this.operation = ChildProfileManagementOperation.load,
  });

  factory ChildProfileManagementModel.initial([
    ChildProfileManagementContext context = const ChildProfileManagementContext(
      familyId: '',
      childProfileId: '',
    ),
  ]) => ChildProfileManagementModel(
    context: context,
    draft: const ChildProfileDraft(),
    step: ChildProfileManagementStep.edit,
    screenState: const ApScreenInitial<ChildProfileSnapshot>(),
  );

  final ChildProfileManagementContext context;
  final ChildProfileSnapshot? snapshot;
  final ChildProfileDraft draft;
  final ChildProfileManagementStep step;
  final ApScreenState<ChildProfileSnapshot> screenState;
  final Set<ChildProfileFieldIssue> fieldIssues;
  final ChildProfileManagementFailureReason? failureReason;
  final ChildProfileManagementOperation operation;

  bool get isBusy => screenState is ApScreenLoading<ChildProfileSnapshot>;

  bool get isReadOnly => snapshot?.isArchived ?? false;

  bool get hasChanges {
    final ChildProfileSnapshot? current = snapshot;
    if (current == null) {
      return false;
    }
    final String? normalizedNickname = draft.nickname.trim().isEmpty
        ? null
        : draft.nickname.trim();
    return normalizedNickname != current.nickname ||
        draft.ageBand != current.ageBand ||
        draft.languageMode != current.languageMode;
  }

  bool get canReview =>
      !isBusy &&
      !isReadOnly &&
      hasChanges &&
      draft.hasRequiredValues &&
      draft.nickname.trim().length <= 80;

  ChildProfileManagementModel copyWith({
    ChildProfileManagementContext? context,
    ChildProfileSnapshot? snapshot,
    bool clearSnapshot = false,
    ChildProfileDraft? draft,
    ChildProfileManagementStep? step,
    ApScreenState<ChildProfileSnapshot>? screenState,
    Set<ChildProfileFieldIssue>? fieldIssues,
    ChildProfileManagementFailureReason? failureReason,
    bool clearFailureReason = false,
    ChildProfileManagementOperation? operation,
  }) => ChildProfileManagementModel(
    context: context ?? this.context,
    snapshot: clearSnapshot ? null : snapshot ?? this.snapshot,
    draft: draft ?? this.draft,
    step: step ?? this.step,
    screenState: screenState ?? this.screenState,
    fieldIssues: fieldIssues ?? this.fieldIssues,
    failureReason: clearFailureReason
        ? null
        : failureReason ?? this.failureReason,
    operation: operation ?? this.operation,
  );
}

final Provider<ChildProfileManagementGateway>
childProfileManagementGatewayProvider = Provider<ChildProfileManagementGateway>(
  (Ref ref) => RuntimeConfiguredChildProfileManagementGateway(
    configLoader: ref.watch(householdRuntimeConfigLoaderProvider),
    tokenProvider: ref.watch(householdBearerTokenProvider),
  ),
);

final Provider<BreadcrumbRecorder> childProfileManagementTelemetryProvider =
    Provider<BreadcrumbRecorder>((Ref ref) => const NoOpBreadcrumbRecorder());

final Provider<HouseholdCommandMetadataFactory>
childProfileManagementMetadataFactoryProvider =
    Provider<HouseholdCommandMetadataFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final Provider<HouseholdCorrelationIdFactory>
childProfileManagementCorrelationFactoryProvider =
    Provider<HouseholdCorrelationIdFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final NotifierProvider<
  ChildProfileManagementController,
  ChildProfileManagementModel
>
childProfileManagementControllerProvider =
    NotifierProvider<
      ChildProfileManagementController,
      ChildProfileManagementModel
    >(ChildProfileManagementController.new);

final class ChildProfileManagementController
    extends Notifier<ChildProfileManagementModel> {
  ChildProfileUpdateRequest? _pendingUpdate;
  ChildProfileArchiveRequest? _pendingArchive;
  var _operationGeneration = 0;

  @override
  ChildProfileManagementModel build() {
    ref.onDispose(() => _operationGeneration += 1);
    return ChildProfileManagementModel.initial();
  }

  void begin(ChildProfileManagementContext context) {
    _operationGeneration += 1;
    _clearPendingMutation();
    state = ChildProfileManagementModel.initial(context);
  }

  Future<ChildProfileSnapshot?> load() async {
    if (state.isBusy) {
      return null;
    }
    _clearPendingMutation();
    final ChildProfileLoadRequest request = ChildProfileLoadRequest(
      familyId: state.context.familyId,
      childProfileId: state.context.childProfileId,
      correlationId: ref
          .read(childProfileManagementCorrelationFactoryProvider)
          .nextCorrelationId(),
    );
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      step: ChildProfileManagementStep.edit,
      screenState: const ApScreenLoading<ChildProfileSnapshot>(),
      fieldIssues: const <ChildProfileFieldIssue>{},
      clearFailureReason: true,
      operation: ChildProfileManagementOperation.load,
    );
    _record('load', 'started');
    final ChildProfileLoadResult result = await ref
        .read(childProfileManagementGatewayProvider)
        .load(request);
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      ChildProfileLoadSucceeded(:final snapshot) => _completeLoad(snapshot),
      ChildProfileLoadFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
        ChildProfileManagementOperation.load,
      ),
    };
  }

  void updateNickname(String value) {
    if (_editingLocked) {
      return;
    }
    _resetForEdit();
    state = state.copyWith(
      draft: state.draft.copyWith(nickname: value),
      fieldIssues: <ChildProfileFieldIssue>{
        if (value.trim().length > 80) ChildProfileFieldIssue.nicknameTooLong,
      },
    );
  }

  void updateAgeBand(ChildAgeBand? value) {
    if (_editingLocked) {
      return;
    }
    _resetForEdit();
    state = state.copyWith(
      draft: state.draft.copyWith(ageBand: value, clearAgeBand: value == null),
      fieldIssues: <ChildProfileFieldIssue>{
        ...state.fieldIssues.where(
          (ChildProfileFieldIssue issue) =>
              issue != ChildProfileFieldIssue.ageRequired,
        ),
      },
    );
  }

  void updateLanguageMode(ChildLanguageMode? value) {
    if (_editingLocked) {
      return;
    }
    _resetForEdit();
    state = state.copyWith(
      draft: state.draft.copyWith(
        languageMode: value,
        clearLanguageMode: value == null,
      ),
      fieldIssues: <ChildProfileFieldIssue>{
        ...state.fieldIssues.where(
          (ChildProfileFieldIssue issue) =>
              issue != ChildProfileFieldIssue.languageRequired,
        ),
      },
    );
  }

  void reviewUpdate() {
    if (_editingLocked) {
      return;
    }
    final Set<ChildProfileFieldIssue> issues = _validate();
    if (issues.isNotEmpty) {
      state = state.copyWith(
        step: ChildProfileManagementStep.edit,
        screenState: const ApScreenRecoverableError<ChildProfileSnapshot>(
          ApFailure(
            code: ApErrorCode.validation,
            message: 'child-profile-minimum-data',
          ),
        ),
        fieldIssues: issues,
        failureReason: ChildProfileManagementFailureReason.minimumData,
        operation: ChildProfileManagementOperation.update,
      );
      return;
    }
    if (!state.hasChanges) {
      return;
    }
    state = state.copyWith(
      step: ChildProfileManagementStep.updateConfirmation,
      screenState: ApScreenContent<ChildProfileSnapshot>(state.snapshot!),
      fieldIssues: const <ChildProfileFieldIssue>{},
      clearFailureReason: true,
      operation: ChildProfileManagementOperation.update,
    );
  }

  void requestArchive() {
    final ChildProfileSnapshot? snapshot = state.snapshot;
    if (_editingLocked || snapshot == null || snapshot.isArchived) {
      return;
    }
    _clearPendingMutation();
    state = state.copyWith(
      draft: snapshot.draft,
      step: ChildProfileManagementStep.archiveConfirmation,
      screenState: ApScreenContent<ChildProfileSnapshot>(snapshot),
      fieldIssues: const <ChildProfileFieldIssue>{},
      clearFailureReason: true,
      operation: ChildProfileManagementOperation.archive,
    );
  }

  void edit() {
    final ChildProfileSnapshot? snapshot = state.snapshot;
    if (state.isBusy || snapshot == null || snapshot.isArchived) {
      return;
    }
    _operationGeneration += 1;
    _clearPendingMutation();
    state = state.copyWith(
      draft: snapshot.draft,
      step: ChildProfileManagementStep.edit,
      screenState: ApScreenContent<ChildProfileSnapshot>(snapshot),
      fieldIssues: const <ChildProfileFieldIssue>{},
      clearFailureReason: true,
    );
  }

  void continueEditing() {
    final ChildProfileSnapshot? snapshot = state.snapshot;
    if (state.isBusy ||
        snapshot == null ||
        snapshot.isArchived ||
        state.step != ChildProfileManagementStep.updateConfirmation) {
      return;
    }
    _operationGeneration += 1;
    _clearPendingMutation();
    state = state.copyWith(
      step: ChildProfileManagementStep.edit,
      screenState: ApScreenContent<ChildProfileSnapshot>(snapshot),
      fieldIssues: const <ChildProfileFieldIssue>{},
      clearFailureReason: true,
    );
  }

  Future<ChildProfileSnapshot?> submitUpdate() async {
    if (state.isBusy ||
        state.step != ChildProfileManagementStep.updateConfirmation) {
      return null;
    }
    final ChildProfileSnapshot? snapshot = state.snapshot;
    final ChildAgeBand? ageBand = state.draft.ageBand;
    final ChildLanguageMode? languageMode = state.draft.languageMode;
    final Set<ChildProfileFieldIssue> issues = _validate();
    if (snapshot == null ||
        snapshot.isArchived ||
        ageBand == null ||
        languageMode == null ||
        issues.isNotEmpty) {
      state = state.copyWith(
        step: ChildProfileManagementStep.edit,
        screenState: const ApScreenRecoverableError<ChildProfileSnapshot>(
          ApFailure(
            code: ApErrorCode.validation,
            message: 'child-profile-minimum-data',
          ),
        ),
        fieldIssues: issues,
        failureReason: ChildProfileManagementFailureReason.minimumData,
        operation: ChildProfileManagementOperation.update,
      );
      return null;
    }
    final HouseholdCommandMetadata metadata = ref
        .read(childProfileManagementMetadataFactoryProvider)
        .next();
    final String nickname = state.draft.nickname.trim();
    final ChildProfileUpdateRequest request = ChildProfileUpdateRequest(
      familyId: state.context.familyId,
      childProfileId: state.context.childProfileId,
      nickname: nickname.isEmpty ? null : nickname,
      ageBand: ageBand,
      languageMode: languageMode,
      expectedVersion: snapshot.version,
      correlationId: metadata.correlationId,
      idempotencyKey: metadata.idempotencyKey,
    );
    _pendingUpdate = request;
    _pendingArchive = null;
    return _executeUpdate(request);
  }

  Future<ChildProfileSnapshot?> confirmArchive() async {
    if (state.isBusy ||
        state.step != ChildProfileManagementStep.archiveConfirmation) {
      return null;
    }
    final ChildProfileSnapshot? snapshot = state.snapshot;
    if (snapshot == null || snapshot.isArchived) {
      return null;
    }
    final HouseholdCommandMetadata metadata = ref
        .read(childProfileManagementMetadataFactoryProvider)
        .next();
    final ChildProfileArchiveRequest request = ChildProfileArchiveRequest(
      familyId: state.context.familyId,
      childProfileId: state.context.childProfileId,
      expectedVersion: snapshot.version,
      correlationId: metadata.correlationId,
      idempotencyKey: metadata.idempotencyKey,
    );
    _pendingUpdate = null;
    _pendingArchive = request;
    return _executeArchive(request);
  }

  Future<ChildProfileSnapshot?> retry() {
    if (state.isBusy) {
      return Future<ChildProfileSnapshot?>.value();
    }
    if (state.failureReason ==
            ChildProfileManagementFailureReason.staleVersion ||
        state.failureReason ==
            ChildProfileManagementFailureReason.idempotencyConflict ||
        state.operation == ChildProfileManagementOperation.load) {
      return load();
    }
    if (_pendingUpdate case final ChildProfileUpdateRequest request) {
      return _executeUpdate(request);
    }
    if (_pendingArchive case final ChildProfileArchiveRequest request) {
      return _executeArchive(request);
    }
    return load();
  }

  Future<ChildProfileSnapshot?> _executeUpdate(
    ChildProfileUpdateRequest request,
  ) async {
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      screenState: const ApScreenLoading<ChildProfileSnapshot>(),
      fieldIssues: const <ChildProfileFieldIssue>{},
      clearFailureReason: true,
      operation: ChildProfileManagementOperation.update,
    );
    _record('update', 'started');
    final ChildProfileMutationResult result = await ref
        .read(childProfileManagementGatewayProvider)
        .update(request);
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      ChildProfileMutationSucceeded(:final snapshot) => _completeMutation(
        snapshot,
        ChildProfileManagementStep.updateSuccess,
        'update',
      ),
      ChildProfileMutationFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
        ChildProfileManagementOperation.update,
      ),
    };
  }

  Future<ChildProfileSnapshot?> _executeArchive(
    ChildProfileArchiveRequest request,
  ) async {
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      screenState: const ApScreenLoading<ChildProfileSnapshot>(),
      clearFailureReason: true,
      operation: ChildProfileManagementOperation.archive,
    );
    _record('archive', 'started');
    final ChildProfileMutationResult result = await ref
        .read(childProfileManagementGatewayProvider)
        .archive(request);
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      ChildProfileMutationSucceeded(:final snapshot) => _completeMutation(
        snapshot,
        ChildProfileManagementStep.archiveSuccess,
        'archive',
      ),
      ChildProfileMutationFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
        ChildProfileManagementOperation.archive,
      ),
    };
  }

  ChildProfileSnapshot _completeLoad(ChildProfileSnapshot snapshot) {
    state = state.copyWith(
      snapshot: snapshot,
      draft: snapshot.draft,
      step: ChildProfileManagementStep.edit,
      screenState: ApScreenContent<ChildProfileSnapshot>(snapshot),
      clearFailureReason: true,
      operation: ChildProfileManagementOperation.load,
    );
    _record('load', 'success');
    return snapshot;
  }

  ChildProfileSnapshot _completeMutation(
    ChildProfileSnapshot snapshot,
    ChildProfileManagementStep step,
    String action,
  ) {
    _clearPendingMutation();
    state = state.copyWith(
      snapshot: snapshot,
      draft: snapshot.draft,
      step: step,
      screenState: ApScreenContent<ChildProfileSnapshot>(snapshot),
      clearFailureReason: true,
    );
    _record(action, 'success');
    return snapshot;
  }

  ChildProfileSnapshot? _fail(
    ChildProfileManagementFailureReason reason,
    ApFailure failure,
    ChildProfileManagementOperation operation,
  ) {
    final ApScreenState<ChildProfileSnapshot> nextState = switch (reason) {
      ChildProfileManagementFailureReason.offline =>
        state.snapshot == null
            ? const ApScreenOfflineWithoutCache<ChildProfileSnapshot>()
            : ApScreenOfflineWithCache<ChildProfileSnapshot>(state.snapshot!),
      ChildProfileManagementFailureReason.accessDenied =>
        const ApScreenPermissionDenied<ChildProfileSnapshot>(),
      ChildProfileManagementFailureReason.sessionExpired ||
      ChildProfileManagementFailureReason.recentAuthenticationRequired =>
        const ApScreenSessionExpired<ChildProfileSnapshot>(),
      ChildProfileManagementFailureReason.auditFailed ||
      ChildProfileManagementFailureReason.unavailable ||
      ChildProfileManagementFailureReason.malformedProjection =>
        ApScreenBlockingError<ChildProfileSnapshot>(failure),
      ChildProfileManagementFailureReason.minimumData ||
      ChildProfileManagementFailureReason.staleVersion ||
      ChildProfileManagementFailureReason.idempotencyConflict ||
      ChildProfileManagementFailureReason.timeout ||
      ChildProfileManagementFailureReason.unknown =>
        ApScreenRecoverableError<ChildProfileSnapshot>(failure),
    };
    state = state.copyWith(
      step: reason == ChildProfileManagementFailureReason.minimumData
          ? ChildProfileManagementStep.edit
          : state.step,
      screenState: nextState,
      fieldIssues: reason == ChildProfileManagementFailureReason.minimumData
          ? _validate()
          : const <ChildProfileFieldIssue>{},
      failureReason: reason,
      operation: operation,
    );
    _record(operation.name, 'failure', reason: reason.name);
    return null;
  }

  Set<ChildProfileFieldIssue> _validate() => <ChildProfileFieldIssue>{
    if (state.draft.nickname.trim().length > 80)
      ChildProfileFieldIssue.nicknameTooLong,
    if (state.draft.ageBand == null) ChildProfileFieldIssue.ageRequired,
    if (state.draft.languageMode == null)
      ChildProfileFieldIssue.languageRequired,
  };

  bool get _editingLocked =>
      state.isBusy || state.isReadOnly || state.snapshot == null;

  void _resetForEdit() {
    _operationGeneration += 1;
    _clearPendingMutation();
    state = state.copyWith(
      step: ChildProfileManagementStep.edit,
      screenState: ApScreenContent<ChildProfileSnapshot>(state.snapshot!),
      fieldIssues: const <ChildProfileFieldIssue>{},
      clearFailureReason: true,
    );
  }

  void _clearPendingMutation() {
    _pendingUpdate = null;
    _pendingArchive = null;
  }

  void _record(String action, String outcome, {String? reason}) {
    ref.read(childProfileManagementTelemetryProvider).record(
      'child_profile.$action.$outcome',
      <String, Object?>{
        'screen': 'F-054',
        'outcome': outcome,
        if (reason != null) 'reason': reason,
      },
    );
  }
}
