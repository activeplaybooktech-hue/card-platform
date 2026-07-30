import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/data/household_api_providers.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/household/invite_response/data/invite_response_gateways.dart';
import 'package:family_mobile/features/household/invite_response/domain/invite_response.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class InviteResponseModel {
  const InviteResponseModel({
    required this.context,
    required this.screenState,
    required this.step,
    this.snapshot,
    this.decision,
    this.receipt,
    this.failureReason,
  });

  factory InviteResponseModel.unavailable() => const InviteResponseModel(
    context: null,
    screenState: ApScreenBlockingError<InviteResponseSnapshot>(
      ApFailure(
        code: ApErrorCode.unavailable,
        message: 'invite-response-context-unavailable',
      ),
    ),
    step: InviteResponseStep.review,
    failureReason: InviteResponseFailureReason.unavailable,
  );

  final InviteResponseContext? context;
  final ApScreenState<InviteResponseSnapshot> screenState;
  final InviteResponseStep step;
  final InviteResponseSnapshot? snapshot;
  final InviteResponseDecision? decision;
  final InviteResponseReceipt? receipt;
  final InviteResponseFailureReason? failureReason;

  InviteResponseModel copyWith({
    InviteResponseContext? context,
    ApScreenState<InviteResponseSnapshot>? screenState,
    InviteResponseStep? step,
    InviteResponseSnapshot? snapshot,
    InviteResponseDecision? decision,
    bool clearDecision = false,
    InviteResponseReceipt? receipt,
    bool clearReceipt = false,
    InviteResponseFailureReason? failureReason,
    bool clearFailureReason = false,
  }) => InviteResponseModel(
    context: context ?? this.context,
    screenState: screenState ?? this.screenState,
    step: step ?? this.step,
    snapshot: snapshot ?? this.snapshot,
    decision: clearDecision ? null : decision ?? this.decision,
    receipt: clearReceipt ? null : receipt ?? this.receipt,
    failureReason: clearFailureReason
        ? null
        : failureReason ?? this.failureReason,
  );
}

final Provider<InviteResponseGateway> inviteResponseGatewayProvider =
    Provider<InviteResponseGateway>(
      (Ref ref) => RuntimeConfiguredInviteResponseGateway(
        configLoader: ref.watch(householdRuntimeConfigLoaderProvider),
        tokenProvider: ref.watch(householdBearerTokenProvider),
      ),
    );

final Provider<HouseholdCommandMetadataFactory>
inviteResponseMetadataFactoryProvider =
    Provider<HouseholdCommandMetadataFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final Provider<BreadcrumbRecorder> inviteResponseTelemetryProvider =
    Provider<BreadcrumbRecorder>((Ref ref) => const NoOpBreadcrumbRecorder());

final NotifierProvider<InviteResponseController, InviteResponseModel>
inviteResponseControllerProvider =
    NotifierProvider<InviteResponseController, InviteResponseModel>(
      InviteResponseController.new,
    );

final class InviteResponseController extends Notifier<InviteResponseModel> {
  InviteResponseCommandRequest? _pendingIntent;
  var _operationGeneration = 0;

  @override
  InviteResponseModel build() {
    ref.onDispose(() => _operationGeneration += 1);
    return InviteResponseModel.unavailable();
  }

  void begin(InviteResponseContext context) {
    _operationGeneration += 1;
    _pendingIntent = null;
    state = InviteResponseModel(
      context: context,
      screenState: const ApScreenInitial<InviteResponseSnapshot>(),
      step: InviteResponseStep.review,
    );
  }

  Future<InviteResponseSnapshot?> load() async {
    final InviteResponseContext? context = state.context;
    if (context == null ||
        state.screenState is ApScreenLoading<InviteResponseSnapshot>) {
      return null;
    }
    final int generation = ++_operationGeneration;
    _pendingIntent = null;
    state = state.copyWith(
      screenState: const ApScreenLoading<InviteResponseSnapshot>(),
      step: InviteResponseStep.review,
      clearDecision: true,
      clearReceipt: true,
      clearFailureReason: true,
    );
    final ApCorrelationId correlationId = ref
        .read(inviteResponseMetadataFactoryProvider)
        .next()
        .correlationId;
    ref.read(inviteResponseTelemetryProvider).record(
      'household.invite.response.view.started',
      const <String, Object?>{'screen': 'F-009', 'outcome': 'started'},
    );
    final InviteResponseLoadResult result = await ref
        .read(inviteResponseGatewayProvider)
        .load(
          InviteResponseLoadRequest(
            context: context,
            correlationId: correlationId,
          ),
        );
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      InviteResponseLoadSucceeded(:final snapshot) => _completeLoad(snapshot),
      InviteResponseLoadFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
      ),
    };
  }

  bool reviewAcceptance() {
    if (state.snapshot?.canRespond != true ||
        state.screenState is! ApScreenContent<InviteResponseSnapshot>) {
      return false;
    }
    _operationGeneration += 1;
    _pendingIntent = null;
    state = state.copyWith(
      step: InviteResponseStep.confirmation,
      decision: InviteResponseDecision.accept,
      clearFailureReason: true,
    );
    return true;
  }

  void continueReviewing() {
    if (state.snapshot == null ||
        state.screenState is ApScreenLoading<InviteResponseSnapshot>) {
      return;
    }
    _operationGeneration += 1;
    _pendingIntent = null;
    state = state.copyWith(
      step: InviteResponseStep.review,
      clearDecision: true,
      clearFailureReason: true,
    );
  }

  Future<InviteResponseReceipt?> accept() =>
      _createAndExecute(InviteResponseDecision.accept);

  Future<InviteResponseReceipt?> decline() =>
      _createAndExecute(InviteResponseDecision.decline);

  Future<InviteResponseReceipt?> retry() async {
    final InviteResponseCommandRequest? pending = _pendingIntent;
    if (pending != null &&
        state.failureReason !=
            InviteResponseFailureReason.idempotencyConflict) {
      return _execute(pending);
    }
    await load();
    return null;
  }

  Future<InviteResponseReceipt?> _createAndExecute(
    InviteResponseDecision decision,
  ) async {
    final InviteResponseContext? context = state.context;
    final InviteResponseSnapshot? snapshot = state.snapshot;
    if (context == null ||
        snapshot?.canRespond != true ||
        state.screenState is ApScreenLoading<InviteResponseSnapshot> ||
        (decision == InviteResponseDecision.accept &&
            state.step != InviteResponseStep.confirmation)) {
      return null;
    }
    final HouseholdCommandMetadata metadata = ref
        .read(inviteResponseMetadataFactoryProvider)
        .next();
    final InviteResponseCommandRequest request = InviteResponseCommandRequest(
      context: context,
      expectedFamilyId: snapshot!.familyId,
      decision: decision,
      correlationId: metadata.correlationId,
      idempotencyKey: metadata.idempotencyKey,
    );
    _pendingIntent = request;
    return _execute(request);
  }

  Future<InviteResponseReceipt?> _execute(
    InviteResponseCommandRequest request,
  ) async {
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      screenState: const ApScreenLoading<InviteResponseSnapshot>(),
      decision: request.decision,
      clearFailureReason: true,
    );
    ref.read(inviteResponseTelemetryProvider).record(
      'household.invite.response.command.started',
      <String, Object?>{
        'screen': 'F-009',
        'outcome': 'started',
        'decision': request.decision.name,
      },
    );
    final InviteResponseCommandResult result = await ref
        .read(inviteResponseGatewayProvider)
        .respond(request);
    if (generation != _operationGeneration) {
      return null;
    }
    switch (result) {
      case InviteResponseCommandSucceeded(:final receipt):
        return _complete(receipt);
      case InviteResponseCommandFailed(:final reason, :final failure):
        _fail(reason, failure);
        return null;
    }
  }

  InviteResponseSnapshot? _completeLoad(InviteResponseSnapshot snapshot) {
    _pendingIntent = null;
    state = state.copyWith(
      screenState: snapshot.canRespond
          ? ApScreenContent<InviteResponseSnapshot>(snapshot)
          : ApScreenReadOnly<InviteResponseSnapshot>(snapshot),
      step: InviteResponseStep.review,
      snapshot: snapshot,
      clearDecision: true,
      clearReceipt: true,
      clearFailureReason: true,
    );
    ref.read(inviteResponseTelemetryProvider).record(
      'household.invite.response.view.finished',
      <String, Object?>{
        'screen': 'F-009',
        'outcome': 'success',
        'respondable': snapshot.canRespond,
      },
    );
    return snapshot;
  }

  InviteResponseReceipt _complete(InviteResponseReceipt receipt) {
    _pendingIntent = null;
    state = state.copyWith(
      screenState: ApScreenContent<InviteResponseSnapshot>(state.snapshot!),
      step: InviteResponseStep.success,
      receipt: receipt,
      clearFailureReason: true,
    );
    ref.read(inviteResponseTelemetryProvider).record(
      'household.invite.response.command.finished',
      <String, Object?>{
        'screen': 'F-009',
        'outcome': 'success',
        'decision': receipt.decision.name,
      },
    );
    return receipt;
  }

  InviteResponseSnapshot? _fail(
    InviteResponseFailureReason reason,
    ApFailure failure,
  ) {
    final InviteResponseSnapshot? cached = state.snapshot;
    final ApScreenState<InviteResponseSnapshot> nextState = switch (reason) {
      InviteResponseFailureReason.offline when cached != null =>
        ApScreenOfflineWithCache<InviteResponseSnapshot>(cached),
      InviteResponseFailureReason.offline =>
        const ApScreenOfflineWithoutCache<InviteResponseSnapshot>(),
      InviteResponseFailureReason.accessDenied =>
        const ApScreenPermissionDenied<InviteResponseSnapshot>(),
      InviteResponseFailureReason.sessionExpired =>
        const ApScreenSessionExpired<InviteResponseSnapshot>(),
      InviteResponseFailureReason.expired ||
      InviteResponseFailureReason.revoked ||
      InviteResponseFailureReason.alreadyUsed =>
        cached == null
            ? ApScreenBlockingError<InviteResponseSnapshot>(failure)
            : ApScreenReadOnly<InviteResponseSnapshot>(cached),
      InviteResponseFailureReason.memberLimit ||
      InviteResponseFailureReason.auditFailed ||
      InviteResponseFailureReason.malformedProjection =>
        ApScreenBlockingError<InviteResponseSnapshot>(failure),
      InviteResponseFailureReason.timeout ||
      InviteResponseFailureReason.unavailable ||
      InviteResponseFailureReason.idempotencyConflict ||
      InviteResponseFailureReason.unknown =>
        ApScreenRecoverableError<InviteResponseSnapshot>(failure),
    };
    state = state.copyWith(
      screenState: nextState,
      step: InviteResponseStep.review,
      failureReason: reason,
    );
    ref.read(inviteResponseTelemetryProvider).record(
      'household.invite.response.command.finished',
      <String, Object?>{
        'screen': 'F-009',
        'outcome': 'failure',
        'reason': reason.name,
      },
    );
    return null;
  }
}
