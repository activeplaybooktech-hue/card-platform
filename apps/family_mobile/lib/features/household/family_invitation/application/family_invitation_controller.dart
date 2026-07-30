import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/data/household_api_providers.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/household/family_invitation/data/family_invitation_gateways.dart';
import 'package:family_mobile/features/household/family_invitation/domain/family_invitation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum FamilyInvitationStep { edit, confirmation }

enum FamilyInvitationFieldIssue {
  recipientRequired,
  recipientInvalid,
  recipientTooLong,
  expiryInvalid,
  childScopeInvalid,
}

final class FamilyInvitationModel {
  const FamilyInvitationModel({
    required this.context,
    required this.draft,
    required this.step,
    required this.screenState,
    this.fieldIssue,
    this.failureReason,
  });

  factory FamilyInvitationModel.unavailable() => const FamilyInvitationModel(
    context: null,
    draft: null,
    step: FamilyInvitationStep.edit,
    screenState: ApScreenBlockingError<FamilyInvitationReceipt>(
      ApFailure(
        code: ApErrorCode.unavailable,
        message: 'family-invite-context-unavailable',
      ),
    ),
    failureReason: FamilyInvitationFailureReason.unavailable,
  );

  final FamilyInvitationContext? context;
  final FamilyInvitationDraft? draft;
  final FamilyInvitationStep step;
  final ApScreenState<FamilyInvitationReceipt> screenState;
  final FamilyInvitationFieldIssue? fieldIssue;
  final FamilyInvitationFailureReason? failureReason;

  FamilyInvitationModel copyWith({
    FamilyInvitationContext? context,
    FamilyInvitationDraft? draft,
    FamilyInvitationStep? step,
    ApScreenState<FamilyInvitationReceipt>? screenState,
    FamilyInvitationFieldIssue? fieldIssue,
    bool clearFieldIssue = false,
    FamilyInvitationFailureReason? failureReason,
    bool clearFailureReason = false,
  }) => FamilyInvitationModel(
    context: context ?? this.context,
    draft: draft ?? this.draft,
    step: step ?? this.step,
    screenState: screenState ?? this.screenState,
    fieldIssue: clearFieldIssue ? null : fieldIssue ?? this.fieldIssue,
    failureReason: clearFailureReason
        ? null
        : failureReason ?? this.failureReason,
  );
}

final Provider<FamilyInvitationGateway> familyInvitationGatewayProvider =
    Provider<FamilyInvitationGateway>(
      (Ref ref) => RuntimeConfiguredFamilyInvitationGateway(
        configLoader: ref.watch(householdRuntimeConfigLoaderProvider),
        tokenProvider: ref.watch(householdBearerTokenProvider),
      ),
    );

final Provider<HouseholdCommandMetadataFactory>
familyInvitationCommandMetadataFactoryProvider =
    Provider<HouseholdCommandMetadataFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final Provider<BreadcrumbRecorder> familyInvitationTelemetryProvider =
    Provider<BreadcrumbRecorder>((Ref ref) => const NoOpBreadcrumbRecorder());

final NotifierProvider<FamilyInvitationController, FamilyInvitationModel>
familyInvitationControllerProvider =
    NotifierProvider<FamilyInvitationController, FamilyInvitationModel>(
      FamilyInvitationController.new,
    );

final class FamilyInvitationController extends Notifier<FamilyInvitationModel> {
  FamilyInvitationRequest? _pendingIntent;
  var _operationGeneration = 0;

  @override
  FamilyInvitationModel build() {
    ref.onDispose(() => _operationGeneration += 1);
    return FamilyInvitationModel.unavailable();
  }

  void begin(FamilyInvitationContext context) {
    _operationGeneration += 1;
    _pendingIntent = null;
    state = FamilyInvitationModel(
      context: context,
      draft: FamilyInvitationDraft(
        recipient: context.initialRecipient,
        role: context.initialRole,
        childProfileIds: Set<String>.unmodifiable(
          context.initialChildProfileIds,
        ),
        expiresInHours: context.expiresInHours,
        previewExpiresAtUtc: context.previewExpiresAtUtc,
      ),
      step: FamilyInvitationStep.edit,
      screenState: const ApScreenInitial<FamilyInvitationReceipt>(),
    );
  }

  void updateRecipient(String value) =>
      _editDraft(state.draft?.copyWith(recipient: value));

  void updateRole(FamilyInviteRole role) => _editDraft(
    state.draft?.copyWith(
      role: role,
      childProfileIds: role == FamilyInviteRole.familyAdmin
          ? <String>{}
          : state.draft?.childProfileIds,
    ),
  );

  void toggleChild(String childId) {
    final FamilyInvitationDraft? draft = state.draft;
    final FamilyInvitationContext? context = state.context;
    if (draft == null ||
        context == null ||
        draft.role == FamilyInviteRole.familyAdmin ||
        !context.childOptions.any(
          (FamilyInviteChildOption option) => option.id == childId,
        )) {
      return;
    }
    final Set<String> selected = <String>{...draft.childProfileIds};
    selected.contains(childId)
        ? selected.remove(childId)
        : selected.add(childId);
    _editDraft(draft.copyWith(childProfileIds: selected));
  }

  bool review() {
    final FamilyInvitationFieldIssue? issue = _validate();
    if (issue != null) {
      state = state.copyWith(fieldIssue: issue);
      return false;
    }
    _operationGeneration += 1;
    _pendingIntent = null;
    state = state.copyWith(
      step: FamilyInvitationStep.confirmation,
      screenState: const ApScreenInitial<FamilyInvitationReceipt>(),
      clearFieldIssue: true,
      clearFailureReason: true,
    );
    return true;
  }

  void edit() {
    if (state.screenState is ApScreenLoading<FamilyInvitationReceipt>) {
      return;
    }
    _operationGeneration += 1;
    _pendingIntent = null;
    state = state.copyWith(
      step: FamilyInvitationStep.edit,
      screenState: const ApScreenInitial<FamilyInvitationReceipt>(),
      clearFieldIssue: true,
      clearFailureReason: true,
    );
  }

  Future<FamilyInvitationReceipt?> submit() async {
    if (state.screenState is ApScreenLoading<FamilyInvitationReceipt> ||
        state.step != FamilyInvitationStep.confirmation) {
      return null;
    }
    final FamilyInvitationFieldIssue? issue = _validate();
    if (issue != null) {
      state = state.copyWith(
        step: FamilyInvitationStep.edit,
        fieldIssue: issue,
        screenState: const ApScreenInitial<FamilyInvitationReceipt>(),
      );
      return null;
    }
    final FamilyInvitationContext context = state.context!;
    final FamilyInvitationDraft draft = state.draft!;
    final HouseholdCommandMetadata metadata = ref
        .read(familyInvitationCommandMetadataFactoryProvider)
        .next();
    final FamilyInvitationRequest request = FamilyInvitationRequest(
      familyId: context.familyId,
      recipient: draft.recipient.trim().toLowerCase(),
      role: draft.role,
      childProfileIds: draft.childProfileIds.toList(growable: false)..sort(),
      expiresInHours: draft.expiresInHours,
      stepUpIntentId: context.stepUpIntentId,
      correlationId: metadata.correlationId,
      idempotencyKey: metadata.idempotencyKey,
    );
    _pendingIntent = request;
    return _execute(request);
  }

  Future<FamilyInvitationReceipt?> retry() async {
    final FamilyInvitationRequest? request = _pendingIntent;
    if (request == null ||
        state.failureReason ==
            FamilyInvitationFailureReason.idempotencyConflict) {
      return null;
    }
    return _execute(request);
  }

  void _editDraft(FamilyInvitationDraft? draft) {
    if (draft == null ||
        state.screenState is ApScreenLoading<FamilyInvitationReceipt>) {
      return;
    }
    _operationGeneration += 1;
    _pendingIntent = null;
    state = state.copyWith(
      draft: draft,
      step: FamilyInvitationStep.edit,
      screenState: const ApScreenInitial<FamilyInvitationReceipt>(),
      clearFieldIssue: true,
      clearFailureReason: true,
    );
  }

  FamilyInvitationFieldIssue? _validate() {
    final FamilyInvitationContext? context = state.context;
    final FamilyInvitationDraft? draft = state.draft;
    if (context == null || draft == null) {
      return FamilyInvitationFieldIssue.childScopeInvalid;
    }
    final String recipient = draft.recipient.trim();
    if (recipient.isEmpty) {
      return FamilyInvitationFieldIssue.recipientRequired;
    }
    if (recipient.length > 320) {
      return FamilyInvitationFieldIssue.recipientTooLong;
    }
    if (!_emailPattern.hasMatch(recipient)) {
      return FamilyInvitationFieldIssue.recipientInvalid;
    }
    if (draft.expiresInHours < 1 || draft.expiresInHours > 168) {
      return FamilyInvitationFieldIssue.expiryInvalid;
    }
    final Set<String> allowed = context.childOptions
        .map((FamilyInviteChildOption option) => option.id)
        .toSet();
    if (!allowed.containsAll(draft.childProfileIds) ||
        (draft.role == FamilyInviteRole.familyAdmin &&
            draft.childProfileIds.isNotEmpty)) {
      return FamilyInvitationFieldIssue.childScopeInvalid;
    }
    return null;
  }

  Future<FamilyInvitationReceipt?> _execute(
    FamilyInvitationRequest request,
  ) async {
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      screenState: const ApScreenLoading<FamilyInvitationReceipt>(),
      clearFieldIssue: true,
      clearFailureReason: true,
    );
    ref.read(familyInvitationTelemetryProvider).record(
      'household.invite.create.started',
      const <String, Object?>{'screen': 'F-038', 'outcome': 'started'},
    );
    final FamilyInvitationGatewayResult result = await ref
        .read(familyInvitationGatewayProvider)
        .create(request);
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      FamilyInvitationGatewaySucceeded(:final receipt) => _complete(receipt),
      FamilyInvitationGatewayFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
      ),
    };
  }

  FamilyInvitationReceipt _complete(FamilyInvitationReceipt receipt) {
    _pendingIntent = null;
    state = state.copyWith(
      screenState: ApScreenContent<FamilyInvitationReceipt>(receipt),
      clearFailureReason: true,
    );
    ref.read(familyInvitationTelemetryProvider).record(
      'household.invite.create.finished',
      const <String, Object?>{'screen': 'F-038', 'outcome': 'success'},
    );
    return receipt;
  }

  FamilyInvitationReceipt? _fail(
    FamilyInvitationFailureReason reason,
    ApFailure failure,
  ) {
    final ApScreenState<FamilyInvitationReceipt> nextState = switch (reason) {
      FamilyInvitationFailureReason.offline =>
        const ApScreenOfflineWithoutCache<FamilyInvitationReceipt>(),
      FamilyInvitationFailureReason.accessDenied =>
        const ApScreenPermissionDenied<FamilyInvitationReceipt>(),
      FamilyInvitationFailureReason.sessionExpired ||
      FamilyInvitationFailureReason.recentAuthenticationRequired =>
        const ApScreenSessionExpired<FamilyInvitationReceipt>(),
      FamilyInvitationFailureReason.memberLimit ||
      FamilyInvitationFailureReason.auditFailed ||
      FamilyInvitationFailureReason.rateLimited ||
      FamilyInvitationFailureReason.unavailable =>
        ApScreenBlockingError<FamilyInvitationReceipt>(failure),
      FamilyInvitationFailureReason.duplicateUnconfirmed ||
      FamilyInvitationFailureReason.idempotencyConflict ||
      FamilyInvitationFailureReason.alreadyMember ||
      FamilyInvitationFailureReason.childScopeInvalid ||
      FamilyInvitationFailureReason.timeout ||
      FamilyInvitationFailureReason.unknown =>
        ApScreenRecoverableError<FamilyInvitationReceipt>(failure),
    };
    state = state.copyWith(screenState: nextState, failureReason: reason);
    ref.read(familyInvitationTelemetryProvider).record(
      'household.invite.create.finished',
      <String, Object?>{
        'screen': 'F-038',
        'outcome': 'failure',
        'reason': reason.name,
      },
    );
    return null;
  }

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
}
