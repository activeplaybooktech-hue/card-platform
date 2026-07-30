import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/identity/security_alert/data/security_alert_gateways.dart';
import 'package:family_mobile/features/identity/security_alert/domain/security_alert.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SecurityAlertStep { overview, confirmation, success }

enum SecurityAlertOperation { none, load, acknowledge }

final class SecurityAlertModel {
  const SecurityAlertModel({
    required this.context,
    required this.screenState,
    required this.step,
    required this.operation,
    this.lastKnown,
    this.receipt,
    this.failureReason,
  });

  factory SecurityAlertModel.unavailable() => const SecurityAlertModel(
    context: null,
    screenState: ApScreenBlockingError<SecurityAlertSnapshot>(
      ApFailure(
        code: ApErrorCode.unavailable,
        message: 'security-alert-unavailable',
      ),
    ),
    step: SecurityAlertStep.overview,
    operation: SecurityAlertOperation.none,
    failureReason: SecurityAlertFailureReason.contractUnavailable,
  );

  final SecurityAlertContext? context;
  final ApScreenState<SecurityAlertSnapshot> screenState;
  final SecurityAlertSnapshot? lastKnown;
  final SecurityAlertStep step;
  final SecurityAlertOperation operation;
  final SecurityAlertAcknowledgementReceipt? receipt;
  final SecurityAlertFailureReason? failureReason;

  bool get isBusy => operation != SecurityAlertOperation.none;

  SecurityAlertModel copyWith({
    SecurityAlertContext? context,
    ApScreenState<SecurityAlertSnapshot>? screenState,
    SecurityAlertSnapshot? lastKnown,
    bool clearLastKnown = false,
    SecurityAlertStep? step,
    SecurityAlertOperation? operation,
    SecurityAlertAcknowledgementReceipt? receipt,
    bool clearReceipt = false,
    SecurityAlertFailureReason? failureReason,
    bool clearFailureReason = false,
  }) => SecurityAlertModel(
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

final Provider<SecurityAlertGateway> securityAlertGatewayProvider =
    Provider<SecurityAlertGateway>(
      (Ref ref) => const UnavailableSecurityAlertGateway(),
    );

final Provider<HouseholdCommandMetadataFactory>
securityAlertCommandMetadataFactoryProvider =
    Provider<HouseholdCommandMetadataFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final Provider<HouseholdCorrelationIdFactory>
securityAlertCorrelationIdFactoryProvider =
    Provider<HouseholdCorrelationIdFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final Provider<BreadcrumbRecorder> securityAlertTelemetryProvider =
    Provider<BreadcrumbRecorder>((Ref ref) => const NoOpBreadcrumbRecorder());

final NotifierProvider<SecurityAlertController, SecurityAlertModel>
securityAlertControllerProvider =
    NotifierProvider<SecurityAlertController, SecurityAlertModel>(
      SecurityAlertController.new,
    );

final class SecurityAlertController extends Notifier<SecurityAlertModel> {
  var _operationGeneration = 0;
  AcknowledgeSecurityAlertRequest? _pendingCommand;

  @override
  SecurityAlertModel build() {
    ref.onDispose(() => _operationGeneration += 1);
    return SecurityAlertModel.unavailable();
  }

  void begin(SecurityAlertContext context) {
    _operationGeneration += 1;
    _pendingCommand = null;
    state = SecurityAlertModel(
      context: context,
      screenState: const ApScreenInitial<SecurityAlertSnapshot>(),
      step: SecurityAlertStep.overview,
      operation: SecurityAlertOperation.none,
    );
  }

  Future<SecurityAlertSnapshot?> load() async {
    final SecurityAlertContext? context = state.context;
    if (context == null || state.isBusy) {
      return null;
    }
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      screenState: const ApScreenLoading<SecurityAlertSnapshot>(),
      step: SecurityAlertStep.overview,
      operation: SecurityAlertOperation.load,
      clearReceipt: true,
      clearFailureReason: true,
    );
    final ApCorrelationId correlationId = ref
        .read(securityAlertCorrelationIdFactoryProvider)
        .nextCorrelationId();
    final SecurityAlertLoadResult result = await ref
        .read(securityAlertGatewayProvider)
        .load(
          SecurityAlertLoadRequest(
            context: context,
            correlationId: correlationId,
          ),
        );
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      SecurityAlertLoadSucceeded(:final snapshot) => _completeLoad(snapshot),
      SecurityAlertLoadFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
        operation: SecurityAlertOperation.load,
      ),
    };
  }

  void reviewAcknowledgement() {
    if (state.lastKnown?.canAcknowledge != true || state.isBusy) {
      return;
    }
    state = state.copyWith(
      step: SecurityAlertStep.confirmation,
      clearFailureReason: true,
    );
  }

  void cancelAcknowledgement() {
    if (state.isBusy) {
      return;
    }
    final SecurityAlertSnapshot? snapshot = state.lastKnown;
    state = state.copyWith(
      screenState: snapshot == null
          ? const ApScreenInitial<SecurityAlertSnapshot>()
          : snapshot.access == SecurityAlertAccess.readOnly
          ? ApScreenReadOnly<SecurityAlertSnapshot>(snapshot)
          : ApScreenContent<SecurityAlertSnapshot>(snapshot),
      step: SecurityAlertStep.overview,
      clearFailureReason: true,
    );
  }

  Future<SecurityAlertAcknowledgementReceipt?> acknowledge() async {
    final SecurityAlertSnapshot? snapshot = state.lastKnown;
    if (snapshot == null ||
        state.step != SecurityAlertStep.confirmation ||
        !snapshot.canAcknowledge ||
        state.isBusy) {
      return null;
    }
    final HouseholdCommandMetadata metadata = ref
        .read(securityAlertCommandMetadataFactoryProvider)
        .next();
    final AcknowledgeSecurityAlertRequest command =
        AcknowledgeSecurityAlertRequest(
          alertId: snapshot.alertId,
          expectedVersion: snapshot.version,
          correlationId: metadata.correlationId,
          idempotencyKey: metadata.idempotencyKey,
        );
    _pendingCommand = command;
    return _submit(command);
  }

  Future<SecurityAlertAcknowledgementReceipt?> retry() async {
    final SecurityAlertFailureReason? reason = state.failureReason;
    final AcknowledgeSecurityAlertRequest? pending = _pendingCommand;
    if (pending != null &&
        (reason == SecurityAlertFailureReason.offline ||
            reason == SecurityAlertFailureReason.timeout ||
            reason == SecurityAlertFailureReason.auditFailed ||
            reason == SecurityAlertFailureReason.unavailable ||
            reason == SecurityAlertFailureReason.unknown)) {
      return _submit(pending);
    }
    await load();
    return null;
  }

  SecurityAlertSnapshot? _completeLoad(SecurityAlertSnapshot? snapshot) {
    _pendingCommand = null;
    if (snapshot == null) {
      state = state.copyWith(
        screenState: const ApScreenEmpty<SecurityAlertSnapshot>(),
        clearLastKnown: true,
        step: SecurityAlertStep.overview,
        operation: SecurityAlertOperation.none,
        clearReceipt: true,
        clearFailureReason: true,
      );
      _recordView(outcome: 'empty');
      return null;
    }
    state = state.copyWith(
      screenState: snapshot.access == SecurityAlertAccess.readOnly
          ? ApScreenReadOnly<SecurityAlertSnapshot>(snapshot)
          : ApScreenContent<SecurityAlertSnapshot>(snapshot),
      lastKnown: snapshot,
      step: SecurityAlertStep.overview,
      operation: SecurityAlertOperation.none,
      clearReceipt: true,
      clearFailureReason: true,
    );
    _recordView(
      outcome: 'shown',
      access: snapshot.access == SecurityAlertAccess.manage
          ? 'manage'
          : 'read_only',
      seen: snapshot.isSeen,
    );
    return snapshot;
  }

  Future<SecurityAlertAcknowledgementReceipt?> _submit(
    AcknowledgeSecurityAlertRequest command,
  ) async {
    if (state.isBusy) {
      return null;
    }
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      operation: SecurityAlertOperation.acknowledge,
      clearFailureReason: true,
    );
    final AcknowledgeSecurityAlertResult result = await ref
        .read(securityAlertGatewayProvider)
        .acknowledge(command);
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      AcknowledgeSecurityAlertSucceeded(:final receipt)
          when _receiptMatches(receipt) =>
        _completeAcknowledgement(receipt),
      AcknowledgeSecurityAlertSucceeded() => _fail(
        SecurityAlertFailureReason.malformedProjection,
        const ApFailure(
          code: ApErrorCode.validation,
          message: 'security-alert-receipt-invalid',
        ),
        operation: SecurityAlertOperation.acknowledge,
      ),
      AcknowledgeSecurityAlertFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
        operation: SecurityAlertOperation.acknowledge,
      ),
    };
  }

  bool _receiptMatches(SecurityAlertAcknowledgementReceipt receipt) {
    final SecurityAlertSnapshot? snapshot = state.lastKnown;
    return snapshot != null &&
        receipt.alertId == snapshot.alertId &&
        receipt.version > snapshot.version &&
        receipt.seenAtUtc.isUtc;
  }

  SecurityAlertAcknowledgementReceipt _completeAcknowledgement(
    SecurityAlertAcknowledgementReceipt receipt,
  ) {
    _pendingCommand = null;
    final SecurityAlertSnapshot updated = state.lastKnown!.markSeen(
      nextVersion: receipt.version,
      seenAtUtc: receipt.seenAtUtc,
    );
    state = state.copyWith(
      screenState: ApScreenContent<SecurityAlertSnapshot>(updated),
      lastKnown: updated,
      step: SecurityAlertStep.success,
      operation: SecurityAlertOperation.none,
      receipt: receipt,
      clearFailureReason: true,
    );
    ref.read(securityAlertTelemetryProvider).record(
      'security_alert_acknowledge',
      <String, Object?>{
        'screen': 'F-044',
        'outcome': 'confirmed',
        'target_kind': 'device',
      },
    );
    return receipt;
  }

  T? _fail<T>(
    SecurityAlertFailureReason reason,
    ApFailure failure, {
    required SecurityAlertOperation operation,
  }) {
    final SecurityAlertSnapshot? cached = state.lastKnown;
    final ApScreenState<SecurityAlertSnapshot> nextState = switch (reason) {
      SecurityAlertFailureReason.offline when cached != null =>
        ApScreenOfflineWithCache<SecurityAlertSnapshot>(cached),
      SecurityAlertFailureReason.offline =>
        const ApScreenOfflineWithoutCache<SecurityAlertSnapshot>(),
      SecurityAlertFailureReason.accessDenied =>
        const ApScreenPermissionDenied<SecurityAlertSnapshot>(),
      SecurityAlertFailureReason.sessionExpired =>
        const ApScreenSessionExpired<SecurityAlertSnapshot>(),
      SecurityAlertFailureReason.invalidContext ||
      SecurityAlertFailureReason.malformedProjection ||
      SecurityAlertFailureReason.contractUnavailable ||
      SecurityAlertFailureReason.notFound ||
      SecurityAlertFailureReason.idempotencyConflict =>
        ApScreenBlockingError<SecurityAlertSnapshot>(failure),
      SecurityAlertFailureReason.staleVersion ||
      SecurityAlertFailureReason.auditFailed ||
      SecurityAlertFailureReason.timeout ||
      SecurityAlertFailureReason.unavailable ||
      SecurityAlertFailureReason.unknown =>
        ApScreenRecoverableError<SecurityAlertSnapshot>(failure),
    };
    state = state.copyWith(
      screenState: nextState,
      step: SecurityAlertStep.overview,
      operation: SecurityAlertOperation.none,
      failureReason: reason,
      clearReceipt: true,
    );
    if (reason == SecurityAlertFailureReason.invalidContext ||
        reason == SecurityAlertFailureReason.malformedProjection ||
        reason == SecurityAlertFailureReason.contractUnavailable ||
        reason == SecurityAlertFailureReason.notFound ||
        reason == SecurityAlertFailureReason.staleVersion ||
        reason == SecurityAlertFailureReason.idempotencyConflict ||
        reason == SecurityAlertFailureReason.accessDenied ||
        reason == SecurityAlertFailureReason.sessionExpired) {
      _pendingCommand = null;
    }
    ref.read(securityAlertTelemetryProvider).record(
      operation == SecurityAlertOperation.acknowledge
          ? 'security_alert_acknowledge'
          : 'security_alert_view',
      <String, Object?>{
        'screen': 'F-044',
        'outcome': 'failed',
        'reason': reason.name,
        'has_last_known': cached != null,
      },
    );
    return null;
  }

  void _recordView({required String outcome, String? access, bool? seen}) {
    ref
        .read(securityAlertTelemetryProvider)
        .record('security_alert_view', <String, Object?>{
          'screen': 'F-044',
          'outcome': outcome,
          if (access != null) 'access': access,
          if (seen != null) 'seen': seen,
        });
  }
}
