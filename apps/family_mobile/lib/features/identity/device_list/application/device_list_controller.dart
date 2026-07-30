import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/data/household_api_providers.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/identity/device_list/data/device_list_gateways.dart';
import 'package:family_mobile/features/identity/device_list/domain/device_list.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum DeviceListViewStep { list, confirmation, destructiveConfirmation, success }

final class DeviceListModel {
  const DeviceListModel({
    required this.context,
    required this.screenState,
    required this.step,
    this.lastKnown,
    this.selectedDevice,
    this.failureReason,
  });

  factory DeviceListModel.unavailable() => const DeviceListModel(
    context: null,
    screenState: ApScreenBlockingError<DeviceListSnapshot>(
      ApFailure(
        code: ApErrorCode.unavailable,
        message: 'device-list-unavailable',
      ),
    ),
    step: DeviceListViewStep.list,
    failureReason: DeviceListFailureReason.unavailable,
  );

  final DeviceListContext? context;
  final ApScreenState<DeviceListSnapshot> screenState;
  final DeviceListSnapshot? lastKnown;
  final DeviceListViewStep step;
  final AdultDeviceSummary? selectedDevice;
  final DeviceListFailureReason? failureReason;

  DeviceListModel copyWith({
    DeviceListContext? context,
    ApScreenState<DeviceListSnapshot>? screenState,
    DeviceListSnapshot? lastKnown,
    bool clearLastKnown = false,
    DeviceListViewStep? step,
    AdultDeviceSummary? selectedDevice,
    bool clearSelectedDevice = false,
    DeviceListFailureReason? failureReason,
    bool clearFailureReason = false,
  }) => DeviceListModel(
    context: context ?? this.context,
    screenState: screenState ?? this.screenState,
    lastKnown: clearLastKnown ? null : lastKnown ?? this.lastKnown,
    step: step ?? this.step,
    selectedDevice: clearSelectedDevice
        ? null
        : selectedDevice ?? this.selectedDevice,
    failureReason: clearFailureReason
        ? null
        : failureReason ?? this.failureReason,
  );
}

final Provider<DeviceListGateway> deviceListGatewayProvider =
    Provider<DeviceListGateway>(
      (Ref ref) => RuntimeConfiguredDeviceListGateway(
        configLoader: ref.watch(householdRuntimeConfigLoaderProvider),
        tokenProvider: ref.watch(householdBearerTokenProvider),
      ),
    );

final Provider<HouseholdCorrelationIdFactory>
deviceListCorrelationIdFactoryProvider =
    Provider<HouseholdCorrelationIdFactory>(
      (Ref ref) => SecureHouseholdCommandMetadataFactory(),
    );

final Provider<BreadcrumbRecorder> deviceListTelemetryProvider =
    Provider<BreadcrumbRecorder>((Ref ref) => const NoOpBreadcrumbRecorder());

final NotifierProvider<DeviceListController, DeviceListModel>
deviceListControllerProvider =
    NotifierProvider<DeviceListController, DeviceListModel>(
      DeviceListController.new,
    );

final class DeviceListController extends Notifier<DeviceListModel> {
  var _operationGeneration = 0;

  @override
  DeviceListModel build() {
    ref.onDispose(() => _operationGeneration += 1);
    return DeviceListModel.unavailable();
  }

  void begin(DeviceListContext context) {
    _operationGeneration += 1;
    state = DeviceListModel(
      context: context,
      screenState: const ApScreenInitial<DeviceListSnapshot>(),
      step: DeviceListViewStep.list,
    );
  }

  Future<DeviceListSnapshot?> load() async {
    final DeviceListContext? context = state.context;
    if (context == null ||
        state.screenState is ApScreenLoading<DeviceListSnapshot>) {
      return null;
    }
    final int generation = ++_operationGeneration;
    state = state.copyWith(
      screenState: const ApScreenLoading<DeviceListSnapshot>(),
      step: DeviceListViewStep.list,
      clearSelectedDevice: true,
      clearFailureReason: true,
    );
    final ApCorrelationId correlationId = ref
        .read(deviceListCorrelationIdFactoryProvider)
        .nextCorrelationId();
    final DeviceListGatewayResult result = await ref
        .read(deviceListGatewayProvider)
        .load(
          DeviceListRequest(context: context, correlationId: correlationId),
        );
    if (generation != _operationGeneration) {
      return null;
    }
    return switch (result) {
      DeviceListGatewaySucceeded(:final snapshot) => _complete(snapshot),
      DeviceListGatewayFailed(:final reason, :final failure) => _fail(
        reason,
        failure,
      ),
    };
  }

  Future<DeviceListSnapshot?> retry() => load();

  void selectForReview(AdultDeviceSummary device) {
    if (device.isRevoked || state.lastKnown == null) {
      return;
    }
    state = state.copyWith(
      step: DeviceListViewStep.confirmation,
      selectedDevice: device,
    );
  }

  void requestSignOutOthers() {
    final DeviceListSnapshot? snapshot = state.lastKnown;
    if (snapshot == null ||
        !snapshot.canManageDevices ||
        snapshot.devices
            .where(
              (AdultDeviceSummary device) =>
                  !device.isCurrentDevice && !device.isRevoked,
            )
            .isEmpty) {
      return;
    }
    state = state.copyWith(
      step: DeviceListViewStep.destructiveConfirmation,
      clearSelectedDevice: true,
    );
  }

  void cancelConfirmation() {
    state = state.copyWith(
      step: DeviceListViewStep.list,
      clearSelectedDevice: true,
    );
  }

  DeviceListSnapshot? _complete(DeviceListSnapshot snapshot) {
    if (snapshot.currentDevice?.isRevoked == true) {
      return _fail(
        DeviceListFailureReason.sessionExpired,
        const ApFailure(
          code: ApErrorCode.authorization,
          message: 'device-list-current-device-revoked',
        ),
      );
    }
    final ApScreenState<DeviceListSnapshot> nextState = snapshot.devices.isEmpty
        ? const ApScreenEmpty<DeviceListSnapshot>()
        : snapshot.canManageDevices
        ? ApScreenContent<DeviceListSnapshot>(snapshot)
        : ApScreenReadOnly<DeviceListSnapshot>(snapshot);
    state = state.copyWith(
      screenState: nextState,
      lastKnown: snapshot,
      step: DeviceListViewStep.list,
      clearSelectedDevice: true,
      clearFailureReason: true,
    );
    ref
        .read(deviceListTelemetryProvider)
        .record('device_list_view', <String, Object?>{
          'screen': 'F-041',
          'outcome': 'shown',
          'device_count_band': _deviceCountBand(snapshot.devices.length),
          'access': snapshot.canManageDevices ? 'manage' : 'read_only',
        });
    return snapshot;
  }

  DeviceListSnapshot? _fail(DeviceListFailureReason reason, ApFailure failure) {
    final DeviceListSnapshot? cached = state.lastKnown;
    final ApScreenState<DeviceListSnapshot> nextState = switch (reason) {
      DeviceListFailureReason.offline when cached != null =>
        ApScreenOfflineWithCache<DeviceListSnapshot>(cached),
      DeviceListFailureReason.offline =>
        const ApScreenOfflineWithoutCache<DeviceListSnapshot>(),
      DeviceListFailureReason.accessDenied =>
        const ApScreenPermissionDenied<DeviceListSnapshot>(),
      DeviceListFailureReason.sessionExpired =>
        const ApScreenSessionExpired<DeviceListSnapshot>(),
      DeviceListFailureReason.malformedProjection =>
        ApScreenBlockingError<DeviceListSnapshot>(failure),
      DeviceListFailureReason.timeout ||
      DeviceListFailureReason.unavailable ||
      DeviceListFailureReason.unknown =>
        ApScreenRecoverableError<DeviceListSnapshot>(failure),
    };
    state = state.copyWith(
      screenState: nextState,
      step: DeviceListViewStep.list,
      clearSelectedDevice: true,
      failureReason: reason,
    );
    ref
        .read(deviceListTelemetryProvider)
        .record('device_list_view', <String, Object?>{
          'screen': 'F-041',
          'outcome': 'failed',
          'reason': reason.name,
          'has_last_known': cached != null,
        });
    return null;
  }

  static String _deviceCountBand(int count) => switch (count) {
    0 => 'none',
    1 => 'one',
    2 || 3 => 'two_to_three',
    _ => 'four_or_more',
  };
}
