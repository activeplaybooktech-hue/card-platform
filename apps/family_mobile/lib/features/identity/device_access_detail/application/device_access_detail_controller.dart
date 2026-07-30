import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/data/household_api_providers.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/identity/device_access_detail/data/device_access_detail_gateways.dart';
import 'package:family_mobile/features/identity/device_access_detail/domain/device_access_detail.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum DeviceAccessDetailStep {
  detail,
  impactConfirmation,
  destructiveConfirmation,
  success,
}

enum DeviceAccessDetailOperation { none, load, revoke }

final class DeviceAccessDetailModel {
  const DeviceAccessDetailModel({
    required this.context,
    required this.screenState,
    required this.step,
    required this.operation,
    this.lastKnown,
    this.receipt,
    this.failureReason,
  });

  factory DeviceAccessDetailModel.unavailable() =>
      const DeviceAccessDetailModel(
        context: null,
        screenState: ApScreenBlockingError<DeviceAccessDetailSnapshot>(
          ApFailure(
            code: ApErrorCode.unavailable,
            message: 'device-access-detail-unavailable',
          ),
        ),
        step: DeviceAccessDetailStep.detail,
        operation: DeviceAccessDetailOperation.none,
        failureReason: DeviceAccessDetailFailureReason.unavailable,
      );

  final DeviceAccessDetailContext? context;
  final ApScreenState<DeviceAccessDetailSnapshot> screenState;
  final DeviceAccessDetailSnapshot? lastKnown;
  final DeviceAccessDetailStep step;
  final DeviceAccessDetailOperation operation;
  final DeviceAccessRevokeReceipt? receipt;
  final DeviceAccessDetailFailureReason? failureReason;

  bool get isBusy => operation != DeviceAccessDetailOperation.none;

  DeviceAccessDetailModel copyWith({
    DeviceAccessDetailContext? context,
    ApScreenState<DeviceAccessDetailSnapshot>? screenState,
    DeviceAccessDetailSnapshot? lastKnown,
    bool clearLastKnown = false,
    DeviceAccessDetailStep? step,
    DeviceAccessDetailOperation? operation,
    DeviceAccessRevokeReceipt? receipt,
    bool clearReceipt = false,
    DeviceAccessDetailFailureReason? failureReason,
    bool clearFailureReason = false,
  }) => DeviceAccessDetailModel(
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

final Provider<DeviceAccessDetailGateway> deviceAccessDetailGatewayProvider =
    Provider<DeviceAccessDetailGateway>(
      (Ref ref) => RuntimeConfiguredDeviceAccessDetailGateway(
        configLoader: ref.watch(householdRuntimeConfigLoaderProvider),
        tokenProvider: ref.watch(householdBearerTokenProvider),
      ),
    );

final Provider<HouseholdCommandMetadataFactory>
deviceAccessDetailCommandMetadataFactoryProvider =
    Provider<HouseholdCommandMetadataFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final Provider<HouseholdCorrelationIdFactory>
deviceAccessDetailCorrelationIdFactoryProvider =
    Provider<HouseholdCorrelationIdFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final Provider<BreadcrumbRecorder> deviceAccessDetailTelemetryProvider =
    Provider<BreadcrumbRecorder>((Ref ref) => const NoOpBreadcrumbRecorder());

final NotifierProvider<DeviceAccessDetailController, DeviceAccessDetailModel>
deviceAccessDetailControllerProvider =
    NotifierProvider<DeviceAccessDetailController, DeviceAccessDetailModel>(
      DeviceAccessDetailController.new,
    );

final class DeviceAccessDetailController
    extends Notifier<DeviceAccessDetailModel> {
  var _operationGeneration = 0;
  DeviceAccessRevokeRequest? _pendingCommand;

  @override
  DeviceAccessDetailModel build() {
    ref.onDispose(() => _operationGeneration += 1);
    return DeviceAccessDetailModel.unavailable();
  }

  void begin(DeviceAccessDetailContext context) {
    _operationGeneration += 1;
    _pendingCommand = null;
    state = DeviceAccessDetailModel(
      context: context,
      screenState: const ApScreenInitial<DeviceAccessDetailSnapshot>(),
      step: DeviceAccessDetailStep.detail,
      operation: DeviceAccessDetailOperation.none,
    );
  }

  Future<DeviceAccessDetailSnapshot?> load() async {
    final DeviceAccessDetailContext? context = state.context;
    if (context == null || state.isBusy) {
      return null;
    }
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      screenState: const ApScreenLoading<DeviceAccessDetailSnapshot>(),
      step: DeviceAccessDetailStep.detail,
      operation: DeviceAccessDetailOperation.load,
      clearReceipt: true,
      clearFailureReason: true,
    );
    final ApCorrelationId correlationId = ref
        .read(deviceAccessDetailCorrelationIdFactoryProvider)
        .nextCorrelationId();
    final DeviceAccessDetailLoadResult result = await ref
        .read(deviceAccessDetailGatewayProvider)
        .load(
          DeviceAccessDetailLoadRequest(
            context: context,
            correlationId: correlationId,
          ),
        );
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      DeviceAccessDetailLoadSucceeded(:final snapshot) => _completeLoad(
        snapshot,
      ),
      DeviceAccessDetailLoadFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
        operation: DeviceAccessDetailOperation.load,
      ),
    };
  }

  void reviewImpact() {
    if (state.lastKnown?.canRevoke != true || state.isBusy) {
      return;
    }
    state = state.copyWith(
      step: DeviceAccessDetailStep.impactConfirmation,
      clearFailureReason: true,
    );
  }

  void continueToFinalConfirmation() {
    if (state.step != DeviceAccessDetailStep.impactConfirmation ||
        state.lastKnown?.canRevoke != true ||
        state.isBusy) {
      return;
    }
    state = state.copyWith(
      step: DeviceAccessDetailStep.destructiveConfirmation,
    );
  }

  void cancelConfirmation() {
    if (state.isBusy) {
      return;
    }
    state = state.copyWith(
      step: DeviceAccessDetailStep.detail,
      clearFailureReason: true,
    );
  }

  Future<DeviceAccessRevokeReceipt?> confirmRevoke() async {
    final DeviceAccessDetailSnapshot? snapshot = state.lastKnown;
    final DeviceAccessDetailContext? context = state.context;
    if (snapshot == null ||
        context == null ||
        state.step != DeviceAccessDetailStep.destructiveConfirmation ||
        !snapshot.canRevoke ||
        state.isBusy) {
      return null;
    }
    final HouseholdCommandMetadata metadata = ref
        .read(deviceAccessDetailCommandMetadataFactoryProvider)
        .next();
    final DeviceAccessRevokeRequest command = DeviceAccessRevokeRequest(
      context: context,
      expectedAuthorizationVersion: snapshot.authorizationVersion,
      reasonCode: 'USER_REQUEST',
      correlationId: metadata.correlationId,
      idempotencyKey: metadata.idempotencyKey,
    );
    _pendingCommand = command;
    return _submit(command);
  }

  Future<DeviceAccessRevokeReceipt?> retry() async {
    final DeviceAccessDetailFailureReason? reason = state.failureReason;
    final DeviceAccessRevokeRequest? pending = _pendingCommand;
    if (pending != null &&
        (reason == DeviceAccessDetailFailureReason.offline ||
            reason == DeviceAccessDetailFailureReason.timeout ||
            reason == DeviceAccessDetailFailureReason.auditFailed ||
            reason == DeviceAccessDetailFailureReason.unavailable ||
            reason == DeviceAccessDetailFailureReason.unknown)) {
      return _submit(pending);
    }
    await load();
    return null;
  }

  DeviceAccessDetailSnapshot? _completeLoad(
    DeviceAccessDetailSnapshot snapshot,
  ) {
    _pendingCommand = null;
    final ApScreenState<DeviceAccessDetailSnapshot> nextState =
        snapshot.context.canRevoke
        ? ApScreenContent<DeviceAccessDetailSnapshot>(snapshot)
        : ApScreenReadOnly<DeviceAccessDetailSnapshot>(snapshot);
    state = state.copyWith(
      screenState: nextState,
      lastKnown: snapshot,
      step: DeviceAccessDetailStep.detail,
      operation: DeviceAccessDetailOperation.none,
      clearReceipt: true,
      clearFailureReason: true,
    );
    ref
        .read(deviceAccessDetailTelemetryProvider)
        .record('device_access_detail_view', <String, Object?>{
          'screen': 'F-042',
          'outcome': 'shown',
          'target_kind': snapshot.isDeviceTarget ? 'device' : 'login',
          'access': snapshot.context.canRevoke ? 'manage' : 'read_only',
          'terminal': snapshot.isTerminal,
        });
    return snapshot;
  }

  Future<DeviceAccessRevokeReceipt?> _submit(
    DeviceAccessRevokeRequest command,
  ) async {
    if (state.isBusy) {
      return null;
    }
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      operation: DeviceAccessDetailOperation.revoke,
      clearFailureReason: true,
    );
    final DeviceAccessRevokeResult result = await ref
        .read(deviceAccessDetailGatewayProvider)
        .revoke(command);
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      DeviceAccessRevokeSucceeded(:final receipt) => _completeRevoke(receipt),
      DeviceAccessRevokeFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
        operation: DeviceAccessDetailOperation.revoke,
      ),
    };
  }

  DeviceAccessRevokeReceipt _completeRevoke(DeviceAccessRevokeReceipt receipt) {
    _pendingCommand = null;
    final DeviceAccessDetailSnapshot snapshot = state.lastKnown!;
    state = state.copyWith(
      screenState: ApScreenContent<DeviceAccessDetailSnapshot>(snapshot),
      step: DeviceAccessDetailStep.success,
      operation: DeviceAccessDetailOperation.none,
      receipt: receipt,
      clearFailureReason: true,
    );
    ref
        .read(deviceAccessDetailTelemetryProvider)
        .record('device_access_revoke', <String, Object?>{
          'screen': 'F-042',
          'outcome': 'confirmed',
          'target_kind': receipt.targetKind == DeviceAccessTargetKind.device
              ? 'device'
              : 'login',
          'current_target': receipt.wasCurrentTarget,
        });
    return receipt;
  }

  T? _fail<T>(
    DeviceAccessDetailFailureReason reason,
    ApFailure failure, {
    required DeviceAccessDetailOperation operation,
  }) {
    final DeviceAccessDetailSnapshot? cached = state.lastKnown;
    final bool commandFailure = operation == DeviceAccessDetailOperation.revoke;
    final ApScreenState<DeviceAccessDetailSnapshot> nextState =
        switch (reason) {
          DeviceAccessDetailFailureReason.alreadyRevoked when cached != null =>
            ApScreenContent<DeviceAccessDetailSnapshot>(cached),
          DeviceAccessDetailFailureReason.alreadyRevoked =>
            ApScreenBlockingError<DeviceAccessDetailSnapshot>(failure),
          DeviceAccessDetailFailureReason.offline when cached != null =>
            ApScreenOfflineWithCache<DeviceAccessDetailSnapshot>(cached),
          DeviceAccessDetailFailureReason.offline =>
            const ApScreenOfflineWithoutCache<DeviceAccessDetailSnapshot>(),
          DeviceAccessDetailFailureReason.accessDenied =>
            const ApScreenPermissionDenied<DeviceAccessDetailSnapshot>(),
          DeviceAccessDetailFailureReason.sessionExpired =>
            const ApScreenSessionExpired<DeviceAccessDetailSnapshot>(),
          DeviceAccessDetailFailureReason.invalidContext ||
          DeviceAccessDetailFailureReason.malformedProjection ||
          DeviceAccessDetailFailureReason.idempotencyConflict =>
            ApScreenBlockingError<DeviceAccessDetailSnapshot>(failure),
          DeviceAccessDetailFailureReason.recentAuthenticationRequired ||
          DeviceAccessDetailFailureReason.staleVersion ||
          DeviceAccessDetailFailureReason.auditFailed ||
          DeviceAccessDetailFailureReason.timeout ||
          DeviceAccessDetailFailureReason.unavailable ||
          DeviceAccessDetailFailureReason.unknown =>
            ApScreenRecoverableError<DeviceAccessDetailSnapshot>(failure),
        };
    state = state.copyWith(
      screenState: nextState,
      step: reason == DeviceAccessDetailFailureReason.alreadyRevoked
          ? DeviceAccessDetailStep.success
          : DeviceAccessDetailStep.detail,
      operation: DeviceAccessDetailOperation.none,
      failureReason: reason,
      clearReceipt: true,
    );
    if (reason == DeviceAccessDetailFailureReason.staleVersion ||
        reason == DeviceAccessDetailFailureReason.idempotencyConflict ||
        reason == DeviceAccessDetailFailureReason.invalidContext ||
        reason == DeviceAccessDetailFailureReason.malformedProjection ||
        reason == DeviceAccessDetailFailureReason.accessDenied ||
        reason == DeviceAccessDetailFailureReason.sessionExpired) {
      _pendingCommand = null;
    }
    ref.read(deviceAccessDetailTelemetryProvider).record(
      commandFailure ? 'device_access_revoke' : 'device_access_detail_view',
      <String, Object?>{
        'screen': 'F-042',
        'outcome': 'failed',
        'reason': reason.name,
        'target_kind':
            state.context?.targetKind == DeviceAccessTargetKind.session
            ? 'login'
            : 'device',
        'has_last_known': cached != null,
      },
    );
    return null;
  }
}
