import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/data/household_api_providers.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/identity/authentication_methods/data/authentication_methods_gateways.dart';
import 'package:family_mobile/features/identity/authentication_methods/domain/authentication_methods.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AuthenticationMethodsStep {
  overview,
  confirmation,
  permissionRequired,
  destructiveConfirmation,
  success,
}

enum AuthenticationMethodsOperation { none, load, addFactor }

final class AuthenticationMethodsModel {
  const AuthenticationMethodsModel({
    required this.context,
    required this.screenState,
    required this.step,
    required this.operation,
    this.lastKnown,
    this.receipt,
    this.failureReason,
  });

  factory AuthenticationMethodsModel.unavailable() =>
      const AuthenticationMethodsModel(
        context: null,
        screenState: ApScreenBlockingError<AuthenticationMethodsSnapshot>(
          ApFailure(
            code: ApErrorCode.unavailable,
            message: 'authentication-methods-unavailable',
          ),
        ),
        step: AuthenticationMethodsStep.overview,
        operation: AuthenticationMethodsOperation.none,
        failureReason: AuthenticationMethodsFailureReason.unavailable,
      );

  final AuthenticationMethodsContext? context;
  final ApScreenState<AuthenticationMethodsSnapshot> screenState;
  final AuthenticationMethodsSnapshot? lastKnown;
  final AuthenticationMethodsStep step;
  final AuthenticationMethodsOperation operation;
  final AuthenticationFactorChangeReceipt? receipt;
  final AuthenticationMethodsFailureReason? failureReason;

  bool get isBusy => operation != AuthenticationMethodsOperation.none;

  AuthenticationMethodsModel copyWith({
    AuthenticationMethodsContext? context,
    ApScreenState<AuthenticationMethodsSnapshot>? screenState,
    AuthenticationMethodsSnapshot? lastKnown,
    bool clearLastKnown = false,
    AuthenticationMethodsStep? step,
    AuthenticationMethodsOperation? operation,
    AuthenticationFactorChangeReceipt? receipt,
    bool clearReceipt = false,
    AuthenticationMethodsFailureReason? failureReason,
    bool clearFailureReason = false,
  }) => AuthenticationMethodsModel(
    context: context ?? this.context,
    screenState: screenState ?? this.screenState,
    lastKnown: clearLastKnown ? null : lastKnown ?? this.lastKnown,
    step: step ?? this.step,
    operation: operation ?? this.operation,
    receipt: clearReceipt ? null : receipt ?? this.receipt,
    failureReason: clearFailureReason
        ? null
        : failureReason ?? this.failureReason,
  );
}

final Provider<AuthenticationMethodsGateway>
authenticationMethodsGatewayProvider = Provider<AuthenticationMethodsGateway>(
  (Ref ref) => RuntimeConfiguredAuthenticationMethodsGateway(
    configLoader: ref.watch(householdRuntimeConfigLoaderProvider),
    tokenProvider: ref.watch(householdBearerTokenProvider),
  ),
);

final Provider<HouseholdCommandMetadataFactory>
authenticationMethodsCommandMetadataFactoryProvider =
    Provider<HouseholdCommandMetadataFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final Provider<HouseholdCorrelationIdFactory>
authenticationMethodsCorrelationIdFactoryProvider =
    Provider<HouseholdCorrelationIdFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final Provider<BreadcrumbRecorder> authenticationMethodsTelemetryProvider =
    Provider<BreadcrumbRecorder>((Ref ref) => const NoOpBreadcrumbRecorder());

final NotifierProvider<
  AuthenticationMethodsController,
  AuthenticationMethodsModel
>
authenticationMethodsControllerProvider =
    NotifierProvider<
      AuthenticationMethodsController,
      AuthenticationMethodsModel
    >(AuthenticationMethodsController.new);

final class AuthenticationMethodsController
    extends Notifier<AuthenticationMethodsModel> {
  var _operationGeneration = 0;
  AddAuthenticationFactorRequest? _pendingCommand;

  @override
  AuthenticationMethodsModel build() {
    ref.onDispose(() => _operationGeneration += 1);
    return AuthenticationMethodsModel.unavailable();
  }

  void begin(AuthenticationMethodsContext context) {
    _operationGeneration += 1;
    _pendingCommand = null;
    state = AuthenticationMethodsModel(
      context: context,
      screenState: const ApScreenInitial<AuthenticationMethodsSnapshot>(),
      step: AuthenticationMethodsStep.overview,
      operation: AuthenticationMethodsOperation.none,
    );
  }

  Future<AuthenticationMethodsSnapshot?> load() async {
    if (state.context == null || state.isBusy) {
      return null;
    }
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      screenState: const ApScreenLoading<AuthenticationMethodsSnapshot>(),
      step: AuthenticationMethodsStep.overview,
      operation: AuthenticationMethodsOperation.load,
      clearReceipt: true,
      clearFailureReason: true,
    );
    final ApCorrelationId correlationId = ref
        .read(authenticationMethodsCorrelationIdFactoryProvider)
        .nextCorrelationId();
    final AuthenticationMethodsLoadResult result = await ref
        .read(authenticationMethodsGatewayProvider)
        .load(AuthenticationMethodsLoadRequest(correlationId: correlationId));
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      AuthenticationMethodsLoadSucceeded(:final snapshot) => _completeLoad(
        snapshot,
      ),
      AuthenticationMethodsLoadFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
        operation: AuthenticationMethodsOperation.load,
      ),
    };
  }

  void reviewPasskeyAddition() {
    if (state.lastKnown?.canRequestChange != true || state.isBusy) {
      return;
    }
    state = state.copyWith(
      step: AuthenticationMethodsStep.confirmation,
      clearFailureReason: true,
    );
  }

  void continueAfterRecentAuthentication() {
    if (state.step != AuthenticationMethodsStep.confirmation ||
        state.lastKnown?.canRequestChange != true ||
        !isValidAuthenticationStepUpIntent(state.context?.stepUpIntentId) ||
        state.isBusy) {
      return;
    }
    state = state.copyWith(
      screenState:
          const ApScreenPermissionRequired<AuthenticationMethodsSnapshot>(),
      step: AuthenticationMethodsStep.permissionRequired,
      clearFailureReason: true,
    );
  }

  void cancelConfirmation() {
    if (state.isBusy) {
      return;
    }
    final AuthenticationMethodsSnapshot? snapshot = state.lastKnown;
    state = state.copyWith(
      screenState: snapshot == null
          ? const ApScreenInitial<AuthenticationMethodsSnapshot>()
          : snapshot.canRequestChange
          ? ApScreenContent<AuthenticationMethodsSnapshot>(snapshot)
          : ApScreenReadOnly<AuthenticationMethodsSnapshot>(snapshot),
      step: AuthenticationMethodsStep.overview,
      clearFailureReason: true,
    );
  }

  Future<AuthenticationFactorChangeReceipt?> confirmAddPasskey() async {
    final AuthenticationMethodsSnapshot? snapshot = state.lastKnown;
    final String? stepUpIntentId = state.context?.stepUpIntentId;
    if (snapshot == null ||
        state.step != AuthenticationMethodsStep.permissionRequired ||
        !snapshot.canRequestChange ||
        !isValidAuthenticationStepUpIntent(stepUpIntentId) ||
        state.isBusy) {
      return null;
    }
    final HouseholdCommandMetadata metadata = ref
        .read(authenticationMethodsCommandMetadataFactoryProvider)
        .next();
    final AddAuthenticationFactorRequest command =
        AddAuthenticationFactorRequest(
          factorType: AuthenticationFactorType.passkey,
          expectedAccountId: snapshot.accountId,
          expectedVersion: snapshot.accountVersion,
          stepUpIntentId: stepUpIntentId!,
          correlationId: metadata.correlationId,
          idempotencyKey: metadata.idempotencyKey,
        );
    _pendingCommand = command;
    return _submit(command);
  }

  Future<AuthenticationFactorChangeReceipt?> retry() async {
    final AuthenticationMethodsFailureReason? reason = state.failureReason;
    final AddAuthenticationFactorRequest? pending = _pendingCommand;
    if (pending != null &&
        (reason == AuthenticationMethodsFailureReason.offline ||
            reason == AuthenticationMethodsFailureReason.timeout ||
            reason == AuthenticationMethodsFailureReason.rateLimited ||
            reason == AuthenticationMethodsFailureReason.auditFailed ||
            reason == AuthenticationMethodsFailureReason.unavailable ||
            reason == AuthenticationMethodsFailureReason.unknown)) {
      return _submit(pending);
    }
    await load();
    return null;
  }

  AuthenticationMethodsSnapshot _completeLoad(
    AuthenticationMethodsSnapshot snapshot,
  ) {
    _pendingCommand = null;
    final AuthenticationMethodsContext context = state.context!;
    final bool resume =
        context.resumeEnrollment &&
        snapshot.canRequestChange &&
        isValidAuthenticationStepUpIntent(context.stepUpIntentId);
    state = state.copyWith(
      screenState: resume
          ? const ApScreenPermissionRequired<AuthenticationMethodsSnapshot>()
          : snapshot.canRequestChange
          ? ApScreenContent<AuthenticationMethodsSnapshot>(snapshot)
          : ApScreenReadOnly<AuthenticationMethodsSnapshot>(snapshot),
      lastKnown: snapshot,
      step: resume
          ? AuthenticationMethodsStep.permissionRequired
          : AuthenticationMethodsStep.overview,
      operation: AuthenticationMethodsOperation.none,
      clearReceipt: true,
      clearFailureReason: true,
    );
    ref
        .read(authenticationMethodsTelemetryProvider)
        .record('authentication_methods_view', <String, Object?>{
          'screen': 'F-043',
          'outcome': 'shown',
          'access': snapshot.canRequestChange ? 'manage' : 'read_only',
          'recent_auth': snapshot.needsRecentAuthentication
              ? 'required'
              : 'ready',
        });
    return snapshot;
  }

  Future<AuthenticationFactorChangeReceipt?> _submit(
    AddAuthenticationFactorRequest command,
  ) async {
    if (state.isBusy) {
      return null;
    }
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      operation: AuthenticationMethodsOperation.addFactor,
      clearFailureReason: true,
    );
    final AddAuthenticationFactorResult result = await ref
        .read(authenticationMethodsGatewayProvider)
        .addFactor(command);
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      AddAuthenticationFactorSucceeded(:final receipt) => _completeAdd(receipt),
      AddAuthenticationFactorFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
        operation: AuthenticationMethodsOperation.addFactor,
      ),
    };
  }

  AuthenticationFactorChangeReceipt _completeAdd(
    AuthenticationFactorChangeReceipt receipt,
  ) {
    _pendingCommand = null;
    final AuthenticationMethodsSnapshot snapshot = state.lastKnown!;
    state = state.copyWith(
      screenState: ApScreenContent<AuthenticationMethodsSnapshot>(snapshot),
      step: AuthenticationMethodsStep.success,
      operation: AuthenticationMethodsOperation.none,
      receipt: receipt,
      clearFailureReason: true,
    );
    ref.read(authenticationMethodsTelemetryProvider).record(
      'authentication_factor_add',
      <String, Object?>{
        'screen': 'F-043',
        'outcome': 'confirmed',
        'factor_type': 'passkey',
      },
    );
    return receipt;
  }

  T? _fail<T>(
    AuthenticationMethodsFailureReason reason,
    ApFailure failure, {
    required AuthenticationMethodsOperation operation,
  }) {
    final AuthenticationMethodsSnapshot? cached = state.lastKnown;
    final bool commandFailure =
        operation == AuthenticationMethodsOperation.addFactor;
    final ApScreenState<AuthenticationMethodsSnapshot> nextState =
        switch (reason) {
          AuthenticationMethodsFailureReason.offline when cached != null =>
            ApScreenOfflineWithCache<AuthenticationMethodsSnapshot>(cached),
          AuthenticationMethodsFailureReason.offline =>
            const ApScreenOfflineWithoutCache<AuthenticationMethodsSnapshot>(),
          AuthenticationMethodsFailureReason.accessDenied =>
            const ApScreenPermissionDenied<AuthenticationMethodsSnapshot>(),
          AuthenticationMethodsFailureReason.sessionExpired =>
            const ApScreenSessionExpired<AuthenticationMethodsSnapshot>(),
          AuthenticationMethodsFailureReason.accountUnavailable ||
          AuthenticationMethodsFailureReason.malformedProjection ||
          AuthenticationMethodsFailureReason.idempotencyConflict =>
            ApScreenBlockingError<AuthenticationMethodsSnapshot>(failure),
          AuthenticationMethodsFailureReason.recentAuthenticationRequired ||
          AuthenticationMethodsFailureReason.staleVersion ||
          AuthenticationMethodsFailureReason.rateLimited ||
          AuthenticationMethodsFailureReason.auditFailed ||
          AuthenticationMethodsFailureReason.timeout ||
          AuthenticationMethodsFailureReason.unavailable ||
          AuthenticationMethodsFailureReason.unknown =>
            ApScreenRecoverableError<AuthenticationMethodsSnapshot>(failure),
        };
    state = state.copyWith(
      screenState: nextState,
      step: AuthenticationMethodsStep.overview,
      operation: AuthenticationMethodsOperation.none,
      failureReason: reason,
      clearReceipt: true,
    );
    if (reason == AuthenticationMethodsFailureReason.staleVersion ||
        reason == AuthenticationMethodsFailureReason.idempotencyConflict ||
        reason == AuthenticationMethodsFailureReason.malformedProjection ||
        reason == AuthenticationMethodsFailureReason.accessDenied ||
        reason == AuthenticationMethodsFailureReason.sessionExpired ||
        reason == AuthenticationMethodsFailureReason.accountUnavailable ||
        reason ==
            AuthenticationMethodsFailureReason.recentAuthenticationRequired) {
      _pendingCommand = null;
    }
    ref.read(authenticationMethodsTelemetryProvider).record(
      commandFailure
          ? 'authentication_factor_add'
          : 'authentication_methods_view',
      <String, Object?>{
        'screen': 'F-043',
        'outcome': 'failed',
        'reason': reason.name,
        'has_last_known': cached != null,
      },
    );
    return null;
  }
}
