import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/data/household_api_providers.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/household/family_member_detail/data/family_member_detail_gateways.dart';
import 'package:family_mobile/features/household/family_member_detail/domain/family_member_detail.dart';
import 'package:family_mobile/features/household/family_member_directory/domain/family_member_directory.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class FamilyMemberDetailModel {
  const FamilyMemberDetailModel({
    required this.context,
    required this.screenState,
    required this.step,
    this.snapshot,
    this.selectedRole,
    this.operation,
    this.revokeReceipt,
    this.failureReason,
  });

  factory FamilyMemberDetailModel.unavailable() =>
      const FamilyMemberDetailModel(
        context: null,
        screenState: ApScreenBlockingError<FamilyMemberDetailSnapshot>(
          ApFailure(
            code: ApErrorCode.unavailable,
            message: 'family-member-detail-context-unavailable',
          ),
        ),
        step: FamilyMemberDetailStep.edit,
        failureReason: FamilyMemberDetailFailureReason.unavailable,
      );

  final FamilyMemberDetailContext? context;
  final ApScreenState<FamilyMemberDetailSnapshot> screenState;
  final FamilyMemberDetailStep step;
  final FamilyMemberDetailSnapshot? snapshot;
  final FamilyMemberRole? selectedRole;
  final FamilyMemberDetailOperation? operation;
  final FamilyMemberDetailRevokeReceipt? revokeReceipt;
  final FamilyMemberDetailFailureReason? failureReason;

  bool get hasRoleChange =>
      snapshot != null &&
      selectedRole != null &&
      selectedRole != snapshot!.role;

  bool get canManage =>
      snapshot?.canManage == true &&
      screenState is ApScreenContent<FamilyMemberDetailSnapshot>;

  FamilyMemberDetailModel copyWith({
    FamilyMemberDetailContext? context,
    ApScreenState<FamilyMemberDetailSnapshot>? screenState,
    FamilyMemberDetailStep? step,
    FamilyMemberDetailSnapshot? snapshot,
    FamilyMemberRole? selectedRole,
    FamilyMemberDetailOperation? operation,
    bool clearOperation = false,
    FamilyMemberDetailRevokeReceipt? revokeReceipt,
    bool clearRevokeReceipt = false,
    FamilyMemberDetailFailureReason? failureReason,
    bool clearFailureReason = false,
  }) => FamilyMemberDetailModel(
    context: context ?? this.context,
    screenState: screenState ?? this.screenState,
    step: step ?? this.step,
    snapshot: snapshot ?? this.snapshot,
    selectedRole: selectedRole ?? this.selectedRole,
    operation: clearOperation ? null : operation ?? this.operation,
    revokeReceipt: clearRevokeReceipt
        ? null
        : revokeReceipt ?? this.revokeReceipt,
    failureReason: clearFailureReason
        ? null
        : failureReason ?? this.failureReason,
  );
}

final Provider<FamilyMemberDetailGateway> familyMemberDetailGatewayProvider =
    Provider<FamilyMemberDetailGateway>(
      (Ref ref) => RuntimeConfiguredFamilyMemberDetailGateway(
        configLoader: ref.watch(householdRuntimeConfigLoaderProvider),
        tokenProvider: ref.watch(householdBearerTokenProvider),
      ),
    );

final Provider<HouseholdCommandMetadataFactory>
familyMemberDetailMetadataFactoryProvider =
    Provider<HouseholdCommandMetadataFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final Provider<BreadcrumbRecorder> familyMemberDetailTelemetryProvider =
    Provider<BreadcrumbRecorder>((Ref ref) => const NoOpBreadcrumbRecorder());

final NotifierProvider<FamilyMemberDetailController, FamilyMemberDetailModel>
familyMemberDetailControllerProvider =
    NotifierProvider<FamilyMemberDetailController, FamilyMemberDetailModel>(
      FamilyMemberDetailController.new,
    );

final class FamilyMemberDetailController
    extends Notifier<FamilyMemberDetailModel> {
  Object? _pendingIntent;
  var _operationGeneration = 0;

  @override
  FamilyMemberDetailModel build() {
    ref.onDispose(() => _operationGeneration += 1);
    return FamilyMemberDetailModel.unavailable();
  }

  void begin(FamilyMemberDetailContext context) {
    _operationGeneration += 1;
    _pendingIntent = null;
    state = FamilyMemberDetailModel(
      context: context,
      screenState: const ApScreenInitial<FamilyMemberDetailSnapshot>(),
      step: FamilyMemberDetailStep.edit,
    );
  }

  Future<FamilyMemberDetailSnapshot?> load() async {
    final FamilyMemberDetailContext? context = state.context;
    if (context == null ||
        state.screenState is ApScreenLoading<FamilyMemberDetailSnapshot>) {
      return null;
    }
    final int generation = ++_operationGeneration;
    _pendingIntent = null;
    state = state.copyWith(
      screenState: const ApScreenLoading<FamilyMemberDetailSnapshot>(),
      step: FamilyMemberDetailStep.edit,
      clearOperation: true,
      clearRevokeReceipt: true,
      clearFailureReason: true,
    );
    final ApCorrelationId correlationId = ref
        .read(familyMemberDetailMetadataFactoryProvider)
        .next()
        .correlationId;
    final FamilyMemberDetailLoadResult result = await ref
        .read(familyMemberDetailGatewayProvider)
        .load(
          FamilyMemberDetailLoadRequest(
            context: context,
            correlationId: correlationId,
          ),
        );
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      FamilyMemberDetailLoadSucceeded(:final snapshot) => _completeLoad(
        snapshot,
      ),
      FamilyMemberDetailLoadFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
      ),
    };
  }

  void selectRole(FamilyMemberRole role) {
    if (!state.canManage ||
        role == FamilyMemberRole.accountOwner ||
        state.step != FamilyMemberDetailStep.edit) {
      return;
    }
    _operationGeneration += 1;
    _pendingIntent = null;
    state = state.copyWith(
      selectedRole: role,
      clearOperation: true,
      clearFailureReason: true,
    );
  }

  bool reviewUpdate() {
    if (!state.canManage || !state.hasRoleChange) {
      return false;
    }
    _operationGeneration += 1;
    _pendingIntent = null;
    state = state.copyWith(
      step: FamilyMemberDetailStep.confirmation,
      operation: FamilyMemberDetailOperation.update,
      clearFailureReason: true,
    );
    return true;
  }

  bool reviewRevoke() {
    if (!state.canManage ||
        state.snapshot?.role == FamilyMemberRole.accountOwner) {
      return false;
    }
    _operationGeneration += 1;
    _pendingIntent = null;
    state = state.copyWith(
      step: FamilyMemberDetailStep.destructiveConfirmation,
      operation: FamilyMemberDetailOperation.revoke,
      clearFailureReason: true,
    );
    return true;
  }

  void edit() {
    if (state.snapshot == null ||
        state.screenState is ApScreenLoading<FamilyMemberDetailSnapshot>) {
      return;
    }
    _operationGeneration += 1;
    _pendingIntent = null;
    state = state.copyWith(
      screenState: ApScreenContent<FamilyMemberDetailSnapshot>(state.snapshot!),
      step: FamilyMemberDetailStep.edit,
      clearOperation: true,
      clearFailureReason: true,
    );
  }

  Future<FamilyMemberDetailSnapshot?> submitUpdate() async {
    final FamilyMemberDetailContext? context = state.context;
    final FamilyMemberDetailSnapshot? snapshot = state.snapshot;
    final FamilyMemberRole? role = state.selectedRole;
    if (context == null ||
        snapshot == null ||
        role == null ||
        !state.hasRoleChange ||
        state.step != FamilyMemberDetailStep.confirmation) {
      return null;
    }
    final HouseholdCommandMetadata metadata = ref
        .read(familyMemberDetailMetadataFactoryProvider)
        .next();
    final FamilyMemberDetailUpdateRequest request =
        FamilyMemberDetailUpdateRequest(
          context: context,
          expectedVersion: snapshot.version,
          role: role,
          childProfileIds: snapshot.childProfileIds,
          correlationId: metadata.correlationId,
          idempotencyKey: metadata.idempotencyKey,
        );
    _pendingIntent = request;
    return _executeUpdate(request);
  }

  Future<FamilyMemberDetailRevokeReceipt?> confirmRevoke() async {
    final FamilyMemberDetailContext? context = state.context;
    final FamilyMemberDetailSnapshot? snapshot = state.snapshot;
    if (context == null ||
        snapshot == null ||
        state.step != FamilyMemberDetailStep.destructiveConfirmation) {
      return null;
    }
    final HouseholdCommandMetadata metadata = ref
        .read(familyMemberDetailMetadataFactoryProvider)
        .next();
    final FamilyMemberDetailRevokeRequest request =
        FamilyMemberDetailRevokeRequest(
          context: context,
          expectedAuthorizationVersion: snapshot.authorizationVersion,
          correlationId: metadata.correlationId,
          idempotencyKey: metadata.idempotencyKey,
        );
    _pendingIntent = request;
    return _executeRevoke(request);
  }

  Future<Object?> retry() {
    return switch (_pendingIntent) {
      final FamilyMemberDetailUpdateRequest request => _executeUpdate(request),
      final FamilyMemberDetailRevokeRequest request => _executeRevoke(request),
      _ => load(),
    };
  }

  FamilyMemberDetailSnapshot _completeLoad(
    FamilyMemberDetailSnapshot snapshot,
  ) {
    _pendingIntent = null;
    state = state.copyWith(
      screenState: snapshot.canManage
          ? ApScreenContent<FamilyMemberDetailSnapshot>(snapshot)
          : ApScreenReadOnly<FamilyMemberDetailSnapshot>(snapshot),
      step: FamilyMemberDetailStep.edit,
      snapshot: snapshot,
      selectedRole: snapshot.role,
      clearOperation: true,
      clearRevokeReceipt: true,
      clearFailureReason: true,
    );
    ref
        .read(familyMemberDetailTelemetryProvider)
        .record('household.member.detail.view.finished', <String, Object?>{
          'screen': 'F-039',
          'outcome': 'success',
          'mode': snapshot.canManage ? 'manage' : 'read_only',
          'child_scope_count': snapshot.childProfileIds.length,
        });
    return snapshot;
  }

  Future<FamilyMemberDetailSnapshot?> _executeUpdate(
    FamilyMemberDetailUpdateRequest request,
  ) async {
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      screenState: const ApScreenLoading<FamilyMemberDetailSnapshot>(),
      operation: FamilyMemberDetailOperation.update,
      clearFailureReason: true,
    );
    final FamilyMemberDetailUpdateResult result = await ref
        .read(familyMemberDetailGatewayProvider)
        .update(request);
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      FamilyMemberDetailUpdateSucceeded(:final snapshot) => _completeUpdate(
        snapshot,
      ),
      FamilyMemberDetailUpdateFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
      ),
    };
  }

  Future<FamilyMemberDetailRevokeReceipt?> _executeRevoke(
    FamilyMemberDetailRevokeRequest request,
  ) async {
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      screenState: const ApScreenLoading<FamilyMemberDetailSnapshot>(),
      operation: FamilyMemberDetailOperation.revoke,
      clearFailureReason: true,
    );
    final FamilyMemberDetailRevokeResult result = await ref
        .read(familyMemberDetailGatewayProvider)
        .revoke(request);
    if (generation != _operationGeneration) {
      return null;
    }
    switch (result) {
      case FamilyMemberDetailRevokeSucceeded(:final receipt):
        return _completeRevoke(receipt);
      case FamilyMemberDetailRevokeFailed(:final reason, :final failure):
        _fail(reason, failure);
        return null;
    }
  }

  FamilyMemberDetailSnapshot _completeUpdate(
    FamilyMemberDetailSnapshot snapshot,
  ) {
    _pendingIntent = null;
    state = state.copyWith(
      screenState: ApScreenContent<FamilyMemberDetailSnapshot>(snapshot),
      step: FamilyMemberDetailStep.success,
      snapshot: snapshot,
      selectedRole: snapshot.role,
      operation: FamilyMemberDetailOperation.update,
      clearFailureReason: true,
    );
    _recordSuccess('update');
    return snapshot;
  }

  FamilyMemberDetailRevokeReceipt _completeRevoke(
    FamilyMemberDetailRevokeReceipt receipt,
  ) {
    _pendingIntent = null;
    state = state.copyWith(
      screenState: ApScreenContent<FamilyMemberDetailSnapshot>(state.snapshot!),
      step: FamilyMemberDetailStep.success,
      operation: FamilyMemberDetailOperation.revoke,
      revokeReceipt: receipt,
      clearFailureReason: true,
    );
    _recordSuccess('revoke');
    return receipt;
  }

  FamilyMemberDetailSnapshot? _fail(
    FamilyMemberDetailFailureReason reason,
    ApFailure failure,
  ) {
    final FamilyMemberDetailSnapshot? cached = state.snapshot;
    final ApScreenState<FamilyMemberDetailSnapshot> nextState =
        switch (reason) {
          FamilyMemberDetailFailureReason.offline when cached != null =>
            ApScreenOfflineWithCache<FamilyMemberDetailSnapshot>(cached),
          FamilyMemberDetailFailureReason.offline =>
            const ApScreenOfflineWithoutCache<FamilyMemberDetailSnapshot>(),
          FamilyMemberDetailFailureReason.accessDenied ||
          FamilyMemberDetailFailureReason.memberNotFound =>
            const ApScreenPermissionDenied<FamilyMemberDetailSnapshot>(),
          FamilyMemberDetailFailureReason.sessionExpired ||
          FamilyMemberDetailFailureReason.recentAuthenticationRequired =>
            const ApScreenSessionExpired<FamilyMemberDetailSnapshot>(),
          FamilyMemberDetailFailureReason.staleVersion ||
          FamilyMemberDetailFailureReason.timeout =>
            ApScreenRecoverableError<FamilyMemberDetailSnapshot>(failure),
          FamilyMemberDetailFailureReason.lastOwnerRequired ||
          FamilyMemberDetailFailureReason.idempotencyConflict ||
          FamilyMemberDetailFailureReason.auditFailed ||
          FamilyMemberDetailFailureReason.unavailable ||
          FamilyMemberDetailFailureReason.malformedProjection ||
          FamilyMemberDetailFailureReason.unknown =>
            ApScreenBlockingError<FamilyMemberDetailSnapshot>(failure),
        };
    state = state.copyWith(screenState: nextState, failureReason: reason);
    ref.read(familyMemberDetailTelemetryProvider).record(
      'household.member.detail.command.finished',
      <String, Object?>{
        'screen': 'F-039',
        'outcome': 'failure',
        'reason': reason.name,
      },
    );
    return null;
  }

  void _recordSuccess(String operation) {
    ref.read(familyMemberDetailTelemetryProvider).record(
      'household.member.detail.command.finished',
      <String, Object?>{
        'screen': 'F-039',
        'outcome': 'success',
        'operation': operation,
      },
    );
  }
}
