import 'dart:async';

import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/data/household_api_providers.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/identity/shared_device_mode/data/shared_device_mode_gateways.dart';
import 'package:family_mobile/features/identity/shared_device_mode/domain/shared_device_mode.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SharedDeviceModeStep { overview, confirmation, success }

enum SharedDeviceModeOperation { none, load, command }

final class SharedDeviceModeModel {
  const SharedDeviceModeModel({
    required this.context,
    required this.screenState,
    required this.step,
    required this.operation,
    this.lastKnown,
    this.pendingTransition,
    this.receipt,
    this.failureReason,
  });

  factory SharedDeviceModeModel.unavailable() => const SharedDeviceModeModel(
    context: null,
    screenState: ApScreenBlockingError<SharedDeviceModeSnapshot>(
      ApFailure(
        code: ApErrorCode.unavailable,
        message: 'shared-device-mode-unavailable',
      ),
    ),
    step: SharedDeviceModeStep.overview,
    operation: SharedDeviceModeOperation.none,
    failureReason: SharedDeviceModeFailureReason.contractUnavailable,
  );

  final SharedDeviceModeContext? context;
  final ApScreenState<SharedDeviceModeSnapshot> screenState;
  final SharedDeviceModeSnapshot? lastKnown;
  final SharedDeviceModeStep step;
  final SharedDeviceModeOperation operation;
  final SharedDeviceModeTransition? pendingTransition;
  final SharedDeviceModeReceipt? receipt;
  final SharedDeviceModeFailureReason? failureReason;

  bool get isBusy => operation != SharedDeviceModeOperation.none;

  SharedDeviceModeModel copyWith({
    SharedDeviceModeContext? context,
    ApScreenState<SharedDeviceModeSnapshot>? screenState,
    SharedDeviceModeSnapshot? lastKnown,
    bool clearLastKnown = false,
    SharedDeviceModeStep? step,
    SharedDeviceModeOperation? operation,
    SharedDeviceModeTransition? pendingTransition,
    bool clearPendingTransition = false,
    SharedDeviceModeReceipt? receipt,
    bool clearReceipt = false,
    SharedDeviceModeFailureReason? failureReason,
    bool clearFailureReason = false,
  }) => SharedDeviceModeModel(
    context: context ?? this.context,
    screenState: screenState ?? this.screenState,
    lastKnown: clearLastKnown ? null : lastKnown ?? this.lastKnown,
    step: step ?? this.step,
    operation: operation ?? this.operation,
    pendingTransition: clearPendingTransition
        ? null
        : pendingTransition ?? this.pendingTransition,
    receipt: clearReceipt ? null : receipt ?? this.receipt,
    failureReason: clearFailureReason
        ? null
        : failureReason ?? this.failureReason,
  );
}

final Provider<SharedDeviceModeGateway> sharedDeviceModeGatewayProvider =
    Provider<SharedDeviceModeGateway>(
      (Ref ref) => RuntimeConfiguredSharedDeviceModeGateway(
        configLoader: ref.watch(householdRuntimeConfigLoaderProvider),
        tokenProvider: ref.watch(householdBearerTokenProvider),
      ),
    );

final Provider<HouseholdCommandMetadataFactory>
sharedDeviceModeCommandMetadataFactoryProvider =
    Provider<HouseholdCommandMetadataFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final Provider<HouseholdCorrelationIdFactory>
sharedDeviceModeCorrelationIdFactoryProvider =
    Provider<HouseholdCorrelationIdFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final Provider<BreadcrumbRecorder> sharedDeviceModeTelemetryProvider =
    Provider<BreadcrumbRecorder>((Ref ref) => const NoOpBreadcrumbRecorder());

final NotifierProvider<SharedDeviceModeController, SharedDeviceModeModel>
sharedDeviceModeControllerProvider =
    NotifierProvider<SharedDeviceModeController, SharedDeviceModeModel>(
      SharedDeviceModeController.new,
    );

final class SharedDeviceModeController extends Notifier<SharedDeviceModeModel> {
  var _operationGeneration = 0;
  Timer? _parentModeTimer;
  SharedDeviceModeCommandRequest? _pendingCommand;

  @override
  SharedDeviceModeModel build() {
    ref.onDispose(() {
      _operationGeneration += 1;
      _parentModeTimer?.cancel();
    });
    return SharedDeviceModeModel.unavailable();
  }

  void begin(SharedDeviceModeContext context) {
    _operationGeneration += 1;
    _parentModeTimer?.cancel();
    _pendingCommand = null;
    state = SharedDeviceModeModel(
      context: context,
      screenState: const ApScreenInitial<SharedDeviceModeSnapshot>(),
      step: SharedDeviceModeStep.overview,
      operation: SharedDeviceModeOperation.none,
    );
  }

  Future<SharedDeviceModeSnapshot?> load() async {
    final SharedDeviceModeContext? context = state.context;
    if (context == null || state.isBusy) {
      return null;
    }
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      screenState: const ApScreenLoading<SharedDeviceModeSnapshot>(),
      step: SharedDeviceModeStep.overview,
      operation: SharedDeviceModeOperation.load,
      clearPendingTransition: true,
      clearReceipt: true,
      clearFailureReason: true,
    );
    final SharedDeviceModeLoadResult result = await ref
        .read(sharedDeviceModeGatewayProvider)
        .load(
          SharedDeviceModeLoadRequest(
            context: context,
            correlationId: ref
                .read(sharedDeviceModeCorrelationIdFactoryProvider)
                .nextCorrelationId(),
          ),
        );
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      SharedDeviceModeLoadSucceeded(:final snapshot) => _completeLoad(snapshot),
      SharedDeviceModeLoadFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
      ),
    };
  }

  void reviewEnable() {
    if (state.lastKnown != null || state.isBusy) {
      return;
    }
    state = state.copyWith(
      step: SharedDeviceModeStep.confirmation,
      pendingTransition: SharedDeviceModeTransition.enable,
      clearFailureReason: true,
    );
  }

  bool reviewDisable() {
    final SharedDeviceModeSnapshot? snapshot = state.lastKnown;
    final SharedDeviceModeContext? context = state.context;
    if (snapshot?.canConfigure != true ||
        snapshot!.state == SharedDeviceModeState.disabled ||
        snapshot.state == SharedDeviceModeState.revoked ||
        context == null ||
        state.isBusy) {
      return false;
    }
    if (context.stepUpIntentId == null) {
      state = state.copyWith(
        screenState:
            const ApScreenPermissionRequired<SharedDeviceModeSnapshot>(),
        step: SharedDeviceModeStep.overview,
        pendingTransition: SharedDeviceModeTransition.disable,
        clearFailureReason: true,
      );
      return false;
    }
    state = state.copyWith(
      screenState: ApScreenContent<SharedDeviceModeSnapshot>(snapshot),
      step: SharedDeviceModeStep.confirmation,
      pendingTransition: SharedDeviceModeTransition.disable,
      clearFailureReason: true,
    );
    return true;
  }

  void cancelReview() {
    final SharedDeviceModeSnapshot? snapshot = state.lastKnown;
    if (state.isBusy) {
      return;
    }
    state = state.copyWith(
      screenState: snapshot == null
          ? const ApScreenEmpty<SharedDeviceModeSnapshot>()
          : snapshot.access == SharedDeviceModeAccess.readOnly
          ? ApScreenReadOnly<SharedDeviceModeSnapshot>(snapshot)
          : ApScreenContent<SharedDeviceModeSnapshot>(snapshot),
      step: SharedDeviceModeStep.overview,
      clearPendingTransition: true,
      clearFailureReason: true,
    );
  }

  Future<SharedDeviceModeReceipt?> confirm() async {
    final SharedDeviceModeTransition? transition = state.pendingTransition;
    if (state.step != SharedDeviceModeStep.confirmation ||
        transition == null ||
        state.isBusy) {
      return null;
    }
    return _createAndSubmit(transition);
  }

  Future<SharedDeviceModeReceipt?> enterParentMode() async {
    final SharedDeviceModeSnapshot? snapshot = state.lastKnown;
    if (snapshot?.canUse != true ||
        snapshot!.state != SharedDeviceModeState.adultReady ||
        state.isBusy) {
      return null;
    }
    return _createAndSubmit(SharedDeviceModeTransition.enterParent);
  }

  Future<SharedDeviceModeReceipt?> safeExitParentMode() async {
    final SharedDeviceModeSnapshot? snapshot = state.lastKnown;
    if (snapshot == null ||
        snapshot.state != SharedDeviceModeState.parentMode ||
        state.isBusy) {
      return null;
    }
    _parentModeTimer?.cancel();
    final SharedDeviceModeSnapshot locallyLocked = snapshot.lockLocally();
    state = state.copyWith(
      screenState: ApScreenContent<SharedDeviceModeSnapshot>(locallyLocked),
      lastKnown: locallyLocked,
      step: SharedDeviceModeStep.overview,
      clearReceipt: true,
      clearFailureReason: true,
    );
    _record('safe_exit', outcome: 'local_lock');
    return _createAndSubmit(
      SharedDeviceModeTransition.exitParent,
      expectedVersion: snapshot.version,
      retainLocalLockOnFailure: true,
    );
  }

  Future<SharedDeviceModeReceipt?> retry() async {
    final SharedDeviceModeCommandRequest? pending = _pendingCommand;
    final SharedDeviceModeFailureReason? reason = state.failureReason;
    if (pending != null &&
        (reason == SharedDeviceModeFailureReason.auditFailed ||
            reason == SharedDeviceModeFailureReason.timeout ||
            reason == SharedDeviceModeFailureReason.unavailable ||
            reason == SharedDeviceModeFailureReason.unknown)) {
      return _submit(pending);
    }
    await load();
    return null;
  }

  Future<SharedDeviceModeReceipt?> _createAndSubmit(
    SharedDeviceModeTransition transition, {
    int? expectedVersion,
    bool retainLocalLockOnFailure = false,
  }) {
    final SharedDeviceModeContext? context = state.context;
    final SharedDeviceModeSnapshot? snapshot = state.lastKnown;
    if (context == null) {
      return Future<SharedDeviceModeReceipt?>.value();
    }
    final HouseholdCommandMetadata metadata = ref
        .read(sharedDeviceModeCommandMetadataFactoryProvider)
        .next();
    final SharedDeviceModeCommandRequest command =
        SharedDeviceModeCommandRequest(
          context: context,
          transition: transition,
          expectedVersion: transition == SharedDeviceModeTransition.enable
              ? null
              : expectedVersion ?? snapshot?.version,
          correlationId: metadata.correlationId,
          idempotencyKey: metadata.idempotencyKey,
        );
    _pendingCommand = retainLocalLockOnFailure ? null : command;
    return _submit(command, retainLocalLockOnFailure: retainLocalLockOnFailure);
  }

  Future<SharedDeviceModeReceipt?> _submit(
    SharedDeviceModeCommandRequest command, {
    bool retainLocalLockOnFailure = false,
  }) async {
    if (state.isBusy) {
      return null;
    }
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      operation: SharedDeviceModeOperation.command,
      clearFailureReason: true,
    );
    final SharedDeviceModeCommandResult result = await ref
        .read(sharedDeviceModeGatewayProvider)
        .submit(command);
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      SharedDeviceModeCommandSucceeded(:final receipt)
          when _receiptMatches(command, receipt) =>
        _completeCommand(receipt),
      SharedDeviceModeCommandSucceeded() => _fail(
        SharedDeviceModeFailureReason.malformedProjection,
        ApFailure(
          code: ApErrorCode.validation,
          message: 'shared-device-receipt-invalid',
          correlationId: command.correlationId,
        ),
      ),
      SharedDeviceModeCommandFailed(:final reason, :final failure)
          when retainLocalLockOnFailure =>
        _failSafeExit(reason, failure),
      SharedDeviceModeCommandFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
      ),
    };
  }

  bool _receiptMatches(
    SharedDeviceModeCommandRequest command,
    SharedDeviceModeReceipt receipt,
  ) =>
      receipt.transition == command.transition &&
      receipt.snapshot.familyId == command.context.familyId &&
      receipt.snapshot.deviceId == command.context.deviceId &&
      (command.expectedVersion == null ||
          receipt.snapshot.version > command.expectedVersion!);

  SharedDeviceModeSnapshot? _completeLoad(SharedDeviceModeSnapshot? snapshot) {
    _pendingCommand = null;
    if (snapshot == null) {
      _parentModeTimer?.cancel();
      state = state.copyWith(
        screenState: const ApScreenEmpty<SharedDeviceModeSnapshot>(),
        clearLastKnown: true,
        step: SharedDeviceModeStep.overview,
        operation: SharedDeviceModeOperation.none,
        clearPendingTransition: true,
        clearReceipt: true,
        clearFailureReason: true,
      );
      _record('view', outcome: 'empty');
      return null;
    }
    state = state.copyWith(
      screenState: snapshot.access == SharedDeviceModeAccess.readOnly
          ? ApScreenReadOnly<SharedDeviceModeSnapshot>(snapshot)
          : ApScreenContent<SharedDeviceModeSnapshot>(snapshot),
      lastKnown: snapshot,
      step: SharedDeviceModeStep.overview,
      operation: SharedDeviceModeOperation.none,
      clearPendingTransition: true,
      clearReceipt: true,
      clearFailureReason: true,
    );
    _scheduleParentModeLock(snapshot);
    _record(
      'view',
      outcome: 'shown',
      stateValue: snapshot.state.name,
      access: snapshot.access.name,
    );
    return snapshot;
  }

  SharedDeviceModeReceipt _completeCommand(SharedDeviceModeReceipt receipt) {
    _pendingCommand = null;
    state = state.copyWith(
      screenState: ApScreenContent<SharedDeviceModeSnapshot>(receipt.snapshot),
      lastKnown: receipt.snapshot,
      step: SharedDeviceModeStep.success,
      operation: SharedDeviceModeOperation.none,
      clearPendingTransition: true,
      receipt: receipt,
      clearFailureReason: true,
    );
    _scheduleParentModeLock(receipt.snapshot);
    _record(
      'command',
      outcome: 'committed',
      transition: receipt.transition.name,
    );
    return receipt;
  }

  SharedDeviceModeReceipt? _failSafeExit(
    SharedDeviceModeFailureReason reason,
    ApFailure failure,
  ) {
    final SharedDeviceModeSnapshot? local = state.lastKnown;
    final ApScreenState<SharedDeviceModeSnapshot> nextState = switch (reason) {
      SharedDeviceModeFailureReason.offline ||
      SharedDeviceModeFailureReason.timeout ||
      SharedDeviceModeFailureReason.unavailable when local != null =>
        ApScreenOfflineWithCache<SharedDeviceModeSnapshot>(local),
      SharedDeviceModeFailureReason.offline ||
      SharedDeviceModeFailureReason.timeout ||
      SharedDeviceModeFailureReason.unavailable =>
        const ApScreenOfflineWithoutCache<SharedDeviceModeSnapshot>(),
      SharedDeviceModeFailureReason.sessionExpired =>
        const ApScreenSessionExpired<SharedDeviceModeSnapshot>(),
      SharedDeviceModeFailureReason.accessDenied ||
      SharedDeviceModeFailureReason.policyDenied =>
        const ApScreenPermissionDenied<SharedDeviceModeSnapshot>(),
      SharedDeviceModeFailureReason.recentAuthenticationRequired =>
        const ApScreenPermissionRequired<SharedDeviceModeSnapshot>(),
      _ => ApScreenRecoverableError<SharedDeviceModeSnapshot>(failure),
    };
    state = state.copyWith(
      screenState: nextState,
      step: SharedDeviceModeStep.overview,
      operation: SharedDeviceModeOperation.none,
      clearPendingTransition: true,
      failureReason: reason,
      clearReceipt: true,
    );
    _record('safe_exit', outcome: 'local_only', reason: reason.name);
    return null;
  }

  T? _fail<T>(SharedDeviceModeFailureReason reason, ApFailure failure) {
    final SharedDeviceModeSnapshot? cached = state.lastKnown;
    final ApScreenState<SharedDeviceModeSnapshot> nextState = switch (reason) {
      SharedDeviceModeFailureReason.offline when cached != null =>
        ApScreenOfflineWithCache<SharedDeviceModeSnapshot>(cached),
      SharedDeviceModeFailureReason.offline =>
        const ApScreenOfflineWithoutCache<SharedDeviceModeSnapshot>(),
      SharedDeviceModeFailureReason.accessDenied ||
      SharedDeviceModeFailureReason.policyDenied =>
        const ApScreenPermissionDenied<SharedDeviceModeSnapshot>(),
      SharedDeviceModeFailureReason.recentAuthenticationRequired =>
        const ApScreenPermissionRequired<SharedDeviceModeSnapshot>(),
      SharedDeviceModeFailureReason.sessionExpired =>
        const ApScreenSessionExpired<SharedDeviceModeSnapshot>(),
      SharedDeviceModeFailureReason.invalidContext ||
      SharedDeviceModeFailureReason.malformedProjection ||
      SharedDeviceModeFailureReason.contractUnavailable ||
      SharedDeviceModeFailureReason.notFound ||
      SharedDeviceModeFailureReason.noEligibleAdult ||
      SharedDeviceModeFailureReason.modeDisabled ||
      SharedDeviceModeFailureReason.idempotencyConflict =>
        ApScreenBlockingError<SharedDeviceModeSnapshot>(failure),
      SharedDeviceModeFailureReason.stateConflict ||
      SharedDeviceModeFailureReason.staleVersion ||
      SharedDeviceModeFailureReason.auditFailed ||
      SharedDeviceModeFailureReason.timeout ||
      SharedDeviceModeFailureReason.unavailable ||
      SharedDeviceModeFailureReason.unknown =>
        ApScreenRecoverableError<SharedDeviceModeSnapshot>(failure),
    };
    state = state.copyWith(
      screenState: nextState,
      step: SharedDeviceModeStep.overview,
      operation: SharedDeviceModeOperation.none,
      failureReason: reason,
      clearReceipt: true,
    );
    if (reason == SharedDeviceModeFailureReason.invalidContext ||
        reason == SharedDeviceModeFailureReason.malformedProjection ||
        reason == SharedDeviceModeFailureReason.contractUnavailable ||
        reason == SharedDeviceModeFailureReason.notFound ||
        reason == SharedDeviceModeFailureReason.noEligibleAdult ||
        reason == SharedDeviceModeFailureReason.modeDisabled ||
        reason == SharedDeviceModeFailureReason.idempotencyConflict ||
        reason == SharedDeviceModeFailureReason.accessDenied ||
        reason == SharedDeviceModeFailureReason.policyDenied ||
        reason == SharedDeviceModeFailureReason.sessionExpired ||
        reason == SharedDeviceModeFailureReason.recentAuthenticationRequired) {
      _pendingCommand = null;
    }
    _record('command', outcome: 'failed', reason: reason.name);
    return null;
  }

  void _scheduleParentModeLock(SharedDeviceModeSnapshot snapshot) {
    _parentModeTimer?.cancel();
    if (snapshot.state != SharedDeviceModeState.parentMode ||
        snapshot.parentModeExpiresAtUtc == null) {
      return;
    }
    final Duration remaining = snapshot.parentModeExpiresAtUtc!.difference(
      DateTime.now().toUtc(),
    );
    if (remaining <= Duration.zero) {
      _lockAfterTimeout();
      return;
    }
    _parentModeTimer = Timer(remaining, _lockAfterTimeout);
  }

  void _lockAfterTimeout() {
    final SharedDeviceModeSnapshot? snapshot = state.lastKnown;
    if (snapshot == null ||
        snapshot.state != SharedDeviceModeState.parentMode) {
      return;
    }
    final SharedDeviceModeSnapshot locked = snapshot.lockLocally();
    state = state.copyWith(
      screenState: ApScreenContent<SharedDeviceModeSnapshot>(locked),
      lastKnown: locked,
      step: SharedDeviceModeStep.overview,
      operation: SharedDeviceModeOperation.none,
      clearPendingTransition: true,
      clearReceipt: true,
      clearFailureReason: true,
    );
    _record('timeout', outcome: 'local_lock');
  }

  void _record(
    String operation, {
    required String outcome,
    String? reason,
    String? transition,
    String? stateValue,
    String? access,
  }) {
    ref
        .read(sharedDeviceModeTelemetryProvider)
        .record('shared_device_mode_$operation', <String, Object?>{
          'screen': 'F-055',
          'outcome': outcome,
          if (reason != null) 'reason': reason,
          if (transition != null) 'transition': transition,
          if (stateValue != null) 'mode_state': stateValue,
          if (access != null) 'access': access,
        });
  }
}
