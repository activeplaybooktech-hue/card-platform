import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/child_profile_creation/data/child_profile_creation_gateways.dart';
import 'package:family_mobile/features/household/child_profile_creation/domain/child_profile_creation.dart';
import 'package:family_mobile/features/household/data/household_api_providers.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ChildProfileCreationStep { edit, confirmation, success }

final class ChildProfileCreationModel {
  const ChildProfileCreationModel({
    required this.context,
    required this.draft,
    required this.step,
    required this.screenState,
    this.fieldIssues = const <ChildProfileFieldIssue>{},
    this.failureReason,
  });

  factory ChildProfileCreationModel.initial([
    ChildProfileCreationContext context = const ChildProfileCreationContext(
      familyId: '',
    ),
  ]) => ChildProfileCreationModel(
    context: context,
    draft: const ChildProfileDraft(),
    step: ChildProfileCreationStep.edit,
    screenState: const ApScreenInitial<ChildProfileCreationReceipt>(),
  );

  final ChildProfileCreationContext context;
  final ChildProfileDraft draft;
  final ChildProfileCreationStep step;
  final ApScreenState<ChildProfileCreationReceipt> screenState;
  final Set<ChildProfileFieldIssue> fieldIssues;
  final ChildProfileCreationFailureReason? failureReason;

  bool get canReview =>
      draft.hasRequiredValues &&
      draft.nickname.trim().length <= 80 &&
      screenState is! ApScreenLoading<ChildProfileCreationReceipt>;

  ChildProfileCreationModel copyWith({
    ChildProfileCreationContext? context,
    ChildProfileDraft? draft,
    ChildProfileCreationStep? step,
    ApScreenState<ChildProfileCreationReceipt>? screenState,
    Set<ChildProfileFieldIssue>? fieldIssues,
    ChildProfileCreationFailureReason? failureReason,
    bool clearFailureReason = false,
  }) => ChildProfileCreationModel(
    context: context ?? this.context,
    draft: draft ?? this.draft,
    step: step ?? this.step,
    screenState: screenState ?? this.screenState,
    fieldIssues: fieldIssues ?? this.fieldIssues,
    failureReason: clearFailureReason
        ? null
        : failureReason ?? this.failureReason,
  );
}

final Provider<ChildProfileCreationGateway>
childProfileCreationGatewayProvider = Provider<ChildProfileCreationGateway>(
  (Ref ref) => RuntimeConfiguredChildProfileCreationGateway(
    configLoader: ref.watch(householdRuntimeConfigLoaderProvider),
    tokenProvider: ref.watch(householdBearerTokenProvider),
  ),
);

final Provider<BreadcrumbRecorder> childProfileCreationTelemetryProvider =
    Provider<BreadcrumbRecorder>((Ref ref) => const NoOpBreadcrumbRecorder());

final Provider<HouseholdCommandMetadataFactory>
childProfileCreationMetadataFactoryProvider =
    Provider<HouseholdCommandMetadataFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final NotifierProvider<
  ChildProfileCreationController,
  ChildProfileCreationModel
>
childProfileCreationControllerProvider =
    NotifierProvider<ChildProfileCreationController, ChildProfileCreationModel>(
      ChildProfileCreationController.new,
    );

final class ChildProfileCreationController
    extends Notifier<ChildProfileCreationModel> {
  ChildProfileCreationRequest? _pendingIntent;
  var _operationGeneration = 0;

  @override
  ChildProfileCreationModel build() {
    ref.onDispose(() => _operationGeneration += 1);
    return ChildProfileCreationModel.initial();
  }

  void begin(ChildProfileCreationContext context) {
    _operationGeneration += 1;
    _pendingIntent = null;
    state = ChildProfileCreationModel.initial(context);
  }

  void updateNickname(String value) {
    if (_locked) {
      return;
    }
    _resetIntent();
    state = state.copyWith(
      draft: state.draft.copyWith(nickname: value),
      step: ChildProfileCreationStep.edit,
      screenState: const ApScreenInitial<ChildProfileCreationReceipt>(),
      fieldIssues: <ChildProfileFieldIssue>{
        if (value.trim().length > 80) ChildProfileFieldIssue.nicknameTooLong,
      },
      clearFailureReason: true,
    );
  }

  void updateAgeBand(ChildAgeBand? value) {
    if (_locked) {
      return;
    }
    _resetIntent();
    state = state.copyWith(
      draft: state.draft.copyWith(ageBand: value, clearAgeBand: value == null),
      step: ChildProfileCreationStep.edit,
      screenState: const ApScreenInitial<ChildProfileCreationReceipt>(),
      fieldIssues: <ChildProfileFieldIssue>{
        ...state.fieldIssues.where(
          (ChildProfileFieldIssue issue) =>
              issue != ChildProfileFieldIssue.ageRequired,
        ),
      },
      clearFailureReason: true,
    );
  }

  void updateLanguageMode(ChildLanguageMode? value) {
    if (_locked) {
      return;
    }
    _resetIntent();
    state = state.copyWith(
      draft: state.draft.copyWith(
        languageMode: value,
        clearLanguageMode: value == null,
      ),
      step: ChildProfileCreationStep.edit,
      screenState: const ApScreenInitial<ChildProfileCreationReceipt>(),
      fieldIssues: <ChildProfileFieldIssue>{
        ...state.fieldIssues.where(
          (ChildProfileFieldIssue issue) =>
              issue != ChildProfileFieldIssue.languageRequired,
        ),
      },
      clearFailureReason: true,
    );
  }

  void review() {
    if (_locked) {
      return;
    }
    final Set<ChildProfileFieldIssue> issues = _validate();
    if (issues.isNotEmpty) {
      state = state.copyWith(
        step: ChildProfileCreationStep.edit,
        screenState:
            const ApScreenRecoverableError<ChildProfileCreationReceipt>(
              ApFailure(
                code: ApErrorCode.validation,
                message: 'child-profile-minimum-data',
              ),
            ),
        fieldIssues: issues,
        failureReason: ChildProfileCreationFailureReason.minimumData,
      );
      return;
    }
    state = state.copyWith(
      step: ChildProfileCreationStep.confirmation,
      screenState: const ApScreenInitial<ChildProfileCreationReceipt>(),
      fieldIssues: const <ChildProfileFieldIssue>{},
      clearFailureReason: true,
    );
  }

  void edit() {
    if (_locked) {
      return;
    }
    _resetIntent();
    state = state.copyWith(
      step: ChildProfileCreationStep.edit,
      screenState: const ApScreenInitial<ChildProfileCreationReceipt>(),
      fieldIssues: const <ChildProfileFieldIssue>{},
      clearFailureReason: true,
    );
  }

  Future<ChildProfileCreationReceipt?> submit() async {
    if (_locked || state.step != ChildProfileCreationStep.confirmation) {
      return null;
    }
    final Set<ChildProfileFieldIssue> issues = _validate();
    final ChildAgeBand? ageBand = state.draft.ageBand;
    final ChildLanguageMode? languageMode = state.draft.languageMode;
    if (issues.isNotEmpty || ageBand == null || languageMode == null) {
      state = state.copyWith(
        step: ChildProfileCreationStep.edit,
        screenState:
            const ApScreenRecoverableError<ChildProfileCreationReceipt>(
              ApFailure(
                code: ApErrorCode.validation,
                message: 'child-profile-minimum-data',
              ),
            ),
        fieldIssues: issues,
        failureReason: ChildProfileCreationFailureReason.minimumData,
      );
      return null;
    }
    final HouseholdCommandMetadata metadata = ref
        .read(childProfileCreationMetadataFactoryProvider)
        .next();
    final String nickname = state.draft.nickname.trim();
    final ChildProfileCreationRequest request = ChildProfileCreationRequest(
      familyId: state.context.familyId,
      nickname: nickname.isEmpty ? null : nickname,
      ageBand: ageBand,
      languageMode: languageMode,
      correlationId: metadata.correlationId,
      idempotencyKey: metadata.idempotencyKey,
    );
    _pendingIntent = request;
    return _execute(request);
  }

  Future<ChildProfileCreationReceipt?> retry() async {
    final ChildProfileCreationRequest? request = _pendingIntent;
    if (_locked ||
        request == null ||
        state.failureReason ==
            ChildProfileCreationFailureReason.idempotencyConflict) {
      return null;
    }
    return _execute(request);
  }

  Future<ChildProfileCreationReceipt?> _execute(
    ChildProfileCreationRequest request,
  ) async {
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      screenState: const ApScreenLoading<ChildProfileCreationReceipt>(),
      fieldIssues: const <ChildProfileFieldIssue>{},
      clearFailureReason: true,
    );
    ref.read(childProfileCreationTelemetryProvider).record(
      'child_profile.create.started',
      const <String, Object?>{'screen': 'F-010', 'outcome': 'started'},
    );
    final ChildProfileCreationGatewayResult result = await ref
        .read(childProfileCreationGatewayProvider)
        .create(request);
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      ChildProfileCreationGatewaySucceeded(:final receipt) => _complete(
        receipt,
      ),
      ChildProfileCreationGatewayFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
      ),
    };
  }

  ChildProfileCreationReceipt _complete(ChildProfileCreationReceipt receipt) {
    _pendingIntent = null;
    state = state.copyWith(
      step: ChildProfileCreationStep.success,
      screenState: ApScreenContent<ChildProfileCreationReceipt>(receipt),
      clearFailureReason: true,
    );
    ref.read(childProfileCreationTelemetryProvider).record(
      'child_profile.create.finished',
      const <String, Object?>{'screen': 'F-010', 'outcome': 'success'},
    );
    return receipt;
  }

  ChildProfileCreationReceipt? _fail(
    ChildProfileCreationFailureReason reason,
    ApFailure failure,
  ) {
    final ApScreenState<ChildProfileCreationReceipt> nextState =
        switch (reason) {
          ChildProfileCreationFailureReason.offline =>
            const ApScreenOfflineWithoutCache<ChildProfileCreationReceipt>(),
          ChildProfileCreationFailureReason.accessDenied =>
            const ApScreenPermissionDenied<ChildProfileCreationReceipt>(),
          ChildProfileCreationFailureReason.sessionExpired =>
            const ApScreenSessionExpired<ChildProfileCreationReceipt>(),
          ChildProfileCreationFailureReason.auditFailed ||
          ChildProfileCreationFailureReason.unavailable =>
            ApScreenBlockingError<ChildProfileCreationReceipt>(failure),
          ChildProfileCreationFailureReason.minimumData ||
          ChildProfileCreationFailureReason.idempotencyConflict ||
          ChildProfileCreationFailureReason.duplicateUnconfirmed ||
          ChildProfileCreationFailureReason.timeout ||
          ChildProfileCreationFailureReason.unknown =>
            ApScreenRecoverableError<ChildProfileCreationReceipt>(failure),
        };
    state = state.copyWith(
      step: reason == ChildProfileCreationFailureReason.minimumData
          ? ChildProfileCreationStep.edit
          : state.step,
      screenState: nextState,
      fieldIssues: reason == ChildProfileCreationFailureReason.minimumData
          ? _validate()
          : const <ChildProfileFieldIssue>{},
      failureReason: reason,
    );
    ref.read(childProfileCreationTelemetryProvider).record(
      'child_profile.create.finished',
      <String, Object?>{
        'screen': 'F-010',
        'outcome': 'failure',
        'reason': reason.name,
      },
    );
    return null;
  }

  Set<ChildProfileFieldIssue> _validate() => <ChildProfileFieldIssue>{
    if (state.draft.nickname.trim().length > 80)
      ChildProfileFieldIssue.nicknameTooLong,
    if (state.draft.ageBand == null) ChildProfileFieldIssue.ageRequired,
    if (state.draft.languageMode == null)
      ChildProfileFieldIssue.languageRequired,
  };

  bool get _locked =>
      state.screenState is ApScreenLoading<ChildProfileCreationReceipt>;

  void _resetIntent() {
    _operationGeneration += 1;
    _pendingIntent = null;
  }
}
