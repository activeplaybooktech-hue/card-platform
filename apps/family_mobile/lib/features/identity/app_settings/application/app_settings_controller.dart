import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/identity/app_settings/data/app_settings_gateways.dart';
import 'package:family_mobile/features/identity/app_settings/domain/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppSettingsStep { editing, confirmation, success }

enum AppSettingsOperation { none, load, save, notificationPermission }

final class AppSettingsModel {
  const AppSettingsModel({
    required this.screenState,
    required this.step,
    required this.operation,
    this.lastKnown,
    this.draft,
    this.receipt,
    this.failureReason,
  });

  factory AppSettingsModel.unavailable() => const AppSettingsModel(
    screenState: ApScreenBlockingError<AppSettingsSnapshot>(
      ApFailure(
        code: ApErrorCode.unavailable,
        message: 'app-settings-unavailable',
      ),
    ),
    step: AppSettingsStep.editing,
    operation: AppSettingsOperation.none,
    failureReason: AppSettingsFailureReason.contractUnavailable,
  );

  final ApScreenState<AppSettingsSnapshot> screenState;
  final AppSettingsSnapshot? lastKnown;
  final AppSettingsPreferences? draft;
  final AppSettingsStep step;
  final AppSettingsOperation operation;
  final AppSettingsSaveReceipt? receipt;
  final AppSettingsFailureReason? failureReason;

  bool get isBusy => operation != AppSettingsOperation.none;

  bool get isDirty {
    final AppSettingsSnapshot? snapshot = lastKnown;
    final AppSettingsPreferences? preferences = draft;
    return snapshot != null &&
        preferences != null &&
        !snapshot.preferences.hasSameValues(preferences);
  }

  int get changedFieldCount {
    final AppSettingsSnapshot? snapshot = lastKnown;
    final AppSettingsPreferences? preferences = draft;
    if (snapshot == null || preferences == null) {
      return 0;
    }
    return snapshot.preferences.changedFieldCount(preferences);
  }

  AppSettingsModel copyWith({
    ApScreenState<AppSettingsSnapshot>? screenState,
    AppSettingsSnapshot? lastKnown,
    bool clearLastKnown = false,
    AppSettingsPreferences? draft,
    bool clearDraft = false,
    AppSettingsStep? step,
    AppSettingsOperation? operation,
    AppSettingsSaveReceipt? receipt,
    bool clearReceipt = false,
    AppSettingsFailureReason? failureReason,
    bool clearFailureReason = false,
  }) => AppSettingsModel(
    screenState: screenState ?? this.screenState,
    lastKnown: clearLastKnown ? null : lastKnown ?? this.lastKnown,
    draft: clearDraft ? null : draft ?? this.draft,
    step: step ?? this.step,
    operation: operation ?? this.operation,
    receipt: clearReceipt ? null : receipt ?? this.receipt,
    failureReason: clearFailureReason
        ? null
        : failureReason ?? this.failureReason,
  );
}

final Provider<AppSettingsGateway> appSettingsGatewayProvider =
    Provider<AppSettingsGateway>(
      (Ref ref) => const UnavailableAppSettingsGateway(),
    );

final Provider<DeviceNotificationPermissionGateway>
deviceNotificationPermissionGatewayProvider =
    Provider<DeviceNotificationPermissionGateway>(
      (Ref ref) => const UnavailableDeviceNotificationPermissionGateway(),
    );

final Provider<HouseholdCommandMetadataFactory>
appSettingsCommandMetadataFactoryProvider =
    Provider<HouseholdCommandMetadataFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final Provider<HouseholdCorrelationIdFactory>
appSettingsCorrelationIdFactoryProvider =
    Provider<HouseholdCorrelationIdFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final NotifierProvider<AppSettingsController, AppSettingsModel>
appSettingsControllerProvider =
    NotifierProvider<AppSettingsController, AppSettingsModel>(
      AppSettingsController.new,
    );

final class AppSettingsController extends Notifier<AppSettingsModel> {
  var _operationGeneration = 0;
  SaveAppSettingsRequest? _pendingCommand;

  @override
  AppSettingsModel build() {
    ref.onDispose(() => _operationGeneration += 1);
    return AppSettingsModel.unavailable();
  }

  void begin() {
    _operationGeneration += 1;
    _pendingCommand = null;
    state = const AppSettingsModel(
      screenState: ApScreenInitial<AppSettingsSnapshot>(),
      step: AppSettingsStep.editing,
      operation: AppSettingsOperation.none,
    );
  }

  Future<AppSettingsSnapshot?> load() async {
    if (state.isBusy) {
      return null;
    }
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      screenState: const ApScreenLoading<AppSettingsSnapshot>(),
      step: AppSettingsStep.editing,
      operation: AppSettingsOperation.load,
      clearReceipt: true,
      clearFailureReason: true,
    );
    final AppSettingsLoadResult result = await ref
        .read(appSettingsGatewayProvider)
        .load(
          AppSettingsLoadRequest(
            correlationId: ref
                .read(appSettingsCorrelationIdFactoryProvider)
                .nextCorrelationId(),
          ),
        );
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      AppSettingsLoadSucceeded(:final snapshot) => _completeLoad(snapshot),
      AppSettingsLoadFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
      ),
    };
  }

  void updateTextSize(AppTextSizePreference value) => _updateDraft(
    (AppSettingsPreferences draft) => draft.copyWith(textSize: value),
  );

  void updateReduceMotion(bool value) => _updateDraft(
    (AppSettingsPreferences draft) => draft.copyWith(reduceMotion: value),
  );

  void updateCaptions(bool value) => _updateDraft(
    (AppSettingsPreferences draft) => draft.copyWith(captions: value),
  );

  void updateLanguage(AppLanguagePreference value) => _updateDraft(
    (AppSettingsPreferences draft) => draft.copyWith(language: value),
  );

  void updateDataSaver(bool value) => _updateDraft(
    (AppSettingsPreferences draft) => draft.copyWith(dataSaver: value),
  );

  void updateDeviceNotifications(bool value) => _updateDraft(
    (AppSettingsPreferences draft) =>
        draft.copyWith(deviceNotifications: value),
  );

  void restoreDefaults() {
    if (state.lastKnown?.canEdit != true || state.isBusy) {
      return;
    }
    state = state.copyWith(
      draft: defaultAppSettingsPreferences,
      step: AppSettingsStep.editing,
      clearReceipt: true,
      clearFailureReason: true,
    );
  }

  void reviewSave() {
    final AppSettingsSnapshot? snapshot = state.lastKnown;
    final AppSettingsPreferences? draft = state.draft;
    if (snapshot?.canEdit != true ||
        draft == null ||
        !state.isDirty ||
        state.isBusy) {
      return;
    }
    if (draft.deviceNotifications &&
        snapshot!.notificationPermission !=
            DeviceNotificationPermission.granted) {
      state = state.copyWith(
        screenState: const ApScreenPermissionRequired<AppSettingsSnapshot>(),
        step: AppSettingsStep.editing,
        clearFailureReason: true,
      );
      return;
    }
    state = state.copyWith(
      screenState: ApScreenContent<AppSettingsSnapshot>(snapshot!),
      step: AppSettingsStep.confirmation,
      clearFailureReason: true,
    );
  }

  void cancelReview() {
    final AppSettingsSnapshot? snapshot = state.lastKnown;
    if (snapshot == null || state.isBusy) {
      return;
    }
    state = state.copyWith(
      screenState: snapshot.canEdit
          ? ApScreenContent<AppSettingsSnapshot>(snapshot)
          : ApScreenReadOnly<AppSettingsSnapshot>(snapshot),
      step: AppSettingsStep.editing,
      clearFailureReason: true,
    );
  }

  Future<DeviceNotificationPermission?> requestNotificationPermission() async {
    final AppSettingsSnapshot? snapshot = state.lastKnown;
    if (snapshot == null ||
        state.screenState is! ApScreenPermissionRequired<AppSettingsSnapshot> ||
        state.isBusy) {
      return null;
    }
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      operation: AppSettingsOperation.notificationPermission,
      clearFailureReason: true,
    );
    final DeviceNotificationPermissionResult result = await ref
        .read(deviceNotificationPermissionGatewayProvider)
        .request();
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      DeviceNotificationPermissionResolved(:final permission) =>
        _completePermission(permission),
      DeviceNotificationPermissionFailed(:final failure) => _failPermission(
        failure,
      ),
    };
  }

  Future<AppSettingsSaveReceipt?> save() async {
    final AppSettingsSnapshot? snapshot = state.lastKnown;
    final AppSettingsPreferences? draft = state.draft;
    if (snapshot?.canEdit != true ||
        draft == null ||
        state.step != AppSettingsStep.confirmation ||
        state.isBusy) {
      return null;
    }
    final HouseholdCommandMetadata metadata = ref
        .read(appSettingsCommandMetadataFactoryProvider)
        .next();
    final SaveAppSettingsRequest command = SaveAppSettingsRequest(
      expectedVersion: snapshot!.version,
      preferences: draft,
      correlationId: metadata.correlationId,
      idempotencyKey: metadata.idempotencyKey,
    );
    _pendingCommand = command;
    return _submit(command);
  }

  Future<AppSettingsSaveReceipt?> retry() async {
    final SaveAppSettingsRequest? pending = _pendingCommand;
    final AppSettingsFailureReason? reason = state.failureReason;
    if (pending != null &&
        (reason == AppSettingsFailureReason.auditFailed ||
            reason == AppSettingsFailureReason.offline ||
            reason == AppSettingsFailureReason.timeout ||
            reason == AppSettingsFailureReason.unavailable ||
            reason == AppSettingsFailureReason.unknown)) {
      return _submit(pending);
    }
    await load();
    return null;
  }

  void _updateDraft(
    AppSettingsPreferences Function(AppSettingsPreferences draft) update,
  ) {
    final AppSettingsPreferences? draft = state.draft;
    if (draft == null || state.lastKnown?.canEdit != true || state.isBusy) {
      return;
    }
    state = state.copyWith(
      draft: update(draft),
      step: AppSettingsStep.editing,
      clearReceipt: true,
      clearFailureReason: true,
    );
  }

  AppSettingsSnapshot? _completeLoad(AppSettingsSnapshot snapshot) {
    _pendingCommand = null;
    state = state.copyWith(
      screenState: snapshot.canEdit
          ? ApScreenContent<AppSettingsSnapshot>(snapshot)
          : ApScreenReadOnly<AppSettingsSnapshot>(snapshot),
      lastKnown: snapshot,
      draft: snapshot.preferences,
      step: AppSettingsStep.editing,
      operation: AppSettingsOperation.none,
      clearReceipt: true,
      clearFailureReason: true,
    );
    return snapshot;
  }

  DeviceNotificationPermission? _completePermission(
    DeviceNotificationPermission permission,
  ) {
    final AppSettingsSnapshot snapshot = state.lastKnown!;
    final AppSettingsSnapshot updated = snapshot.copyWith(
      notificationPermission: permission,
    );
    if (permission == DeviceNotificationPermission.granted) {
      state = state.copyWith(
        screenState: ApScreenContent<AppSettingsSnapshot>(updated),
        lastKnown: updated,
        step: AppSettingsStep.confirmation,
        operation: AppSettingsOperation.none,
        clearFailureReason: true,
      );
    } else {
      state = state.copyWith(
        screenState: const ApScreenPermissionDenied<AppSettingsSnapshot>(),
        lastKnown: updated,
        step: AppSettingsStep.editing,
        operation: AppSettingsOperation.none,
        clearFailureReason: true,
      );
    }
    return permission;
  }

  DeviceNotificationPermission? _failPermission(ApFailure failure) {
    state = state.copyWith(
      screenState: failure.code == ApErrorCode.authorization
          ? const ApScreenPermissionDenied<AppSettingsSnapshot>()
          : ApScreenRecoverableError<AppSettingsSnapshot>(failure),
      step: AppSettingsStep.editing,
      operation: AppSettingsOperation.none,
      failureReason: failure.code == ApErrorCode.offline
          ? AppSettingsFailureReason.offline
          : AppSettingsFailureReason.unavailable,
    );
    return null;
  }

  Future<AppSettingsSaveReceipt?> _submit(
    SaveAppSettingsRequest command,
  ) async {
    if (state.isBusy) {
      return null;
    }
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      operation: AppSettingsOperation.save,
      clearFailureReason: true,
    );
    final SaveAppSettingsResult result = await ref
        .read(appSettingsGatewayProvider)
        .save(command);
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      SaveAppSettingsSucceeded(:final receipt)
          when _receiptMatches(command, receipt) =>
        _completeSave(receipt),
      SaveAppSettingsSucceeded() => _fail(
        AppSettingsFailureReason.malformedProjection,
        const ApFailure(
          code: ApErrorCode.validation,
          message: 'app-settings-receipt-invalid',
        ),
      ),
      SaveAppSettingsFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
      ),
    };
  }

  bool _receiptMatches(
    SaveAppSettingsRequest command,
    AppSettingsSaveReceipt receipt,
  ) =>
      receipt.snapshot.version > command.expectedVersion &&
      receipt.snapshot.preferences.hasSameValues(command.preferences);

  AppSettingsSaveReceipt _completeSave(AppSettingsSaveReceipt receipt) {
    _pendingCommand = null;
    state = state.copyWith(
      screenState: ApScreenContent<AppSettingsSnapshot>(receipt.snapshot),
      lastKnown: receipt.snapshot,
      draft: receipt.snapshot.preferences,
      step: AppSettingsStep.success,
      operation: AppSettingsOperation.none,
      receipt: receipt,
      clearFailureReason: true,
    );
    return receipt;
  }

  T? _fail<T>(AppSettingsFailureReason reason, ApFailure failure) {
    final AppSettingsSnapshot? cached = state.lastKnown;
    final ApScreenState<AppSettingsSnapshot> nextState = switch (reason) {
      AppSettingsFailureReason.offline when cached != null =>
        ApScreenOfflineWithCache<AppSettingsSnapshot>(cached),
      AppSettingsFailureReason.offline =>
        const ApScreenOfflineWithoutCache<AppSettingsSnapshot>(),
      AppSettingsFailureReason.accessDenied =>
        const ApScreenPermissionDenied<AppSettingsSnapshot>(),
      AppSettingsFailureReason.sessionExpired =>
        const ApScreenSessionExpired<AppSettingsSnapshot>(),
      AppSettingsFailureReason.malformedProjection ||
      AppSettingsFailureReason.contractUnavailable ||
      AppSettingsFailureReason.idempotencyConflict =>
        ApScreenBlockingError<AppSettingsSnapshot>(failure),
      AppSettingsFailureReason.staleVersion ||
      AppSettingsFailureReason.auditFailed ||
      AppSettingsFailureReason.timeout ||
      AppSettingsFailureReason.unavailable ||
      AppSettingsFailureReason.unknown =>
        ApScreenRecoverableError<AppSettingsSnapshot>(failure),
    };
    state = state.copyWith(
      screenState: nextState,
      step: AppSettingsStep.editing,
      operation: AppSettingsOperation.none,
      failureReason: reason,
      clearReceipt: true,
    );
    if (reason == AppSettingsFailureReason.malformedProjection ||
        reason == AppSettingsFailureReason.contractUnavailable ||
        reason == AppSettingsFailureReason.staleVersion ||
        reason == AppSettingsFailureReason.idempotencyConflict ||
        reason == AppSettingsFailureReason.accessDenied ||
        reason == AppSettingsFailureReason.sessionExpired) {
      _pendingCommand = null;
    }
    return null;
  }
}
