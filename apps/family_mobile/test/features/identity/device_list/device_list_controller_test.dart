import 'dart:async';

import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/identity/device_list/application/device_list_controller.dart';
import 'package:family_mobile/features/identity/device_list/domain/device_list.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'loads content with a new correlation and no command metadata',
    () async {
      final _RecordingGateway gateway = _RecordingGateway(
        results: <DeviceListGatewayResult>[
          DeviceListGatewaySucceeded(_snapshot()),
        ],
      );
      final ProviderContainer container = _container(gateway);
      addTearDown(container.dispose);
      final DeviceListController controller = container.read(
        deviceListControllerProvider.notifier,
      );

      controller.begin(_context);
      final DeviceListSnapshot? result = await controller.load();

      expect(result, isNotNull);
      expect(gateway.requests, hasLength(1));
      expect(gateway.requests.single.correlationId.value, 'correlation-1');
      expect(
        container.read(deviceListControllerProvider).screenState,
        isA<ApScreenContent<DeviceListSnapshot>>(),
      );
    },
  );

  test('empty projection maps to the explicit empty state', () async {
    final ProviderContainer container = _container(
      _RecordingGateway(
        results: <DeviceListGatewayResult>[
          DeviceListGatewaySucceeded(
            DeviceListSnapshot(
              devices: const <AdultDeviceSummary>[],
              updatedAtUtc: DateTime.utc(2027, 7, 20),
              canManageDevices: true,
            ),
          ),
        ],
      ),
    );
    addTearDown(container.dispose);
    final DeviceListController controller = container.read(
      deviceListControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();

    expect(
      container.read(deviceListControllerProvider).screenState,
      isA<ApScreenEmpty<DeviceListSnapshot>>(),
    );
  });

  test('read-only projection hides management actions', () async {
    final ProviderContainer container = _container(
      _RecordingGateway(
        results: <DeviceListGatewayResult>[
          DeviceListGatewaySucceeded(_snapshot(canManageDevices: false)),
        ],
      ),
    );
    addTearDown(container.dispose);
    final DeviceListController controller = container.read(
      deviceListControllerProvider.notifier,
    );

    controller.begin(
      const DeviceListContext(
        currentDeviceId: _currentDeviceId,
        canManageDevices: false,
      ),
    );
    await controller.load();

    expect(
      container.read(deviceListControllerProvider).screenState,
      isA<ApScreenReadOnly<DeviceListSnapshot>>(),
    );
  });

  test('offline after a good load keeps a view-only cached list', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      results: <DeviceListGatewayResult>[
        DeviceListGatewaySucceeded(_snapshot()),
        const DeviceListGatewayFailed(
          reason: DeviceListFailureReason.offline,
          failure: ApFailure(
            code: ApErrorCode.offline,
            message: 'synthetic-offline',
            retryable: true,
          ),
        ),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final DeviceListController controller = container.read(
      deviceListControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();
    await controller.retry();

    final DeviceListModel model = container.read(deviceListControllerProvider);
    expect(
      model.screenState,
      isA<ApScreenOfflineWithCache<DeviceListSnapshot>>(),
    );
    expect(model.lastKnown, isNotNull);
    expect(gateway.requests[1].correlationId.value, 'correlation-2');
  });

  test('revoked current installation exits to expired sign-in state', () async {
    final ProviderContainer container = _container(
      _RecordingGateway(
        results: <DeviceListGatewayResult>[
          DeviceListGatewaySucceeded(
            _snapshot(
              devices: <AdultDeviceSummary>[
                _currentDevice(trustState: AdultDeviceTrustState.revoked),
              ],
            ),
          ),
        ],
      ),
    );
    addTearDown(container.dispose);
    final DeviceListController controller = container.read(
      deviceListControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();

    expect(
      container.read(deviceListControllerProvider).screenState,
      isA<ApScreenSessionExpired<DeviceListSnapshot>>(),
    );
  });

  test(
    'selection and sign-out request are side-effect-free view steps',
    () async {
      final _RecordingGateway gateway = _RecordingGateway(
        results: <DeviceListGatewayResult>[
          DeviceListGatewaySucceeded(_snapshot()),
        ],
      );
      final ProviderContainer container = _container(gateway);
      addTearDown(container.dispose);
      final DeviceListController controller = container.read(
        deviceListControllerProvider.notifier,
      );

      controller.begin(_context);
      await controller.load();
      controller.selectForReview(_otherDevice);
      expect(
        container.read(deviceListControllerProvider).step,
        DeviceListViewStep.confirmation,
      );
      controller.cancelConfirmation();
      controller.requestSignOutOthers();
      expect(
        container.read(deviceListControllerProvider).step,
        DeviceListViewStep.destructiveConfirmation,
      );
      expect(gateway.requests, hasLength(1));
    },
  );

  test('an obsolete completion cannot replace a reopened screen', () async {
    final Completer<DeviceListGatewayResult> pending =
        Completer<DeviceListGatewayResult>();
    final _RecordingGateway gateway = _RecordingGateway(pending: pending);
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final DeviceListController controller = container.read(
      deviceListControllerProvider.notifier,
    );

    controller.begin(_context);
    final Future<DeviceListSnapshot?> first = controller.load();
    controller.begin(const DeviceListContext());
    pending.complete(DeviceListGatewaySucceeded(_snapshot()));

    expect(await first, isNull);
    expect(
      container.read(deviceListControllerProvider).screenState,
      isA<ApScreenInitial<DeviceListSnapshot>>(),
    );
  });

  test('telemetry excludes device names and identifiers', () async {
    final _RecordingBreadcrumbs telemetry = _RecordingBreadcrumbs();
    final ProviderContainer container = _container(
      _RecordingGateway(
        results: <DeviceListGatewayResult>[
          DeviceListGatewaySucceeded(_snapshot()),
        ],
      ),
      telemetry: telemetry,
    );
    addTearDown(container.dispose);
    final DeviceListController controller = container.read(
      deviceListControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();

    final String evidence = telemetry.metadata.toString();
    expect(evidence, isNot(contains(_currentDeviceId)));
    expect(evidence, isNot(contains(_otherDeviceId)));
    expect(evidence, isNot(contains('Điện thoại của An')));
  });
}

const String _currentDeviceId = '70000000-0000-4000-8000-000000000041';
const String _otherDeviceId = '70000000-0000-4000-8000-000000000042';
const DeviceListContext _context = DeviceListContext(
  currentDeviceId: _currentDeviceId,
);

AdultDeviceSummary _currentDevice({
  AdultDeviceTrustState trustState = AdultDeviceTrustState.trusted,
}) => AdultDeviceSummary(
  deviceId: _currentDeviceId,
  displayName: 'Điện thoại của An',
  platform: AdultDevicePlatform.android,
  appVersion: '1.1.0',
  trustState: trustState,
  lastSeenAtUtc: DateTime.utc(2027, 7, 20, 1, 42),
  version: 2,
  authorizationVersion: 2,
  isCurrentDevice: true,
);

final AdultDeviceSummary _otherDevice = AdultDeviceSummary(
  deviceId: _otherDeviceId,
  displayName: 'Máy tính gia đình',
  platform: AdultDevicePlatform.web,
  appVersion: '1.1.0',
  trustState: AdultDeviceTrustState.untrusted,
  lastSeenAtUtc: DateTime.utc(2027, 7, 19, 14, 15),
  version: 1,
  authorizationVersion: 1,
  isCurrentDevice: false,
);

DeviceListSnapshot _snapshot({
  List<AdultDeviceSummary>? devices,
  bool canManageDevices = true,
}) => DeviceListSnapshot(
  devices: devices ?? <AdultDeviceSummary>[_currentDevice(), _otherDevice],
  updatedAtUtc: DateTime.utc(2027, 7, 20, 1, 42),
  canManageDevices: canManageDevices,
);

ProviderContainer _container(
  DeviceListGateway gateway, {
  BreadcrumbRecorder telemetry = const NoOpBreadcrumbRecorder(),
}) => ProviderContainer(
  overrides: [
    deviceListGatewayProvider.overrideWithValue(gateway),
    deviceListCorrelationIdFactoryProvider.overrideWithValue(
      _FixedCorrelationFactory(),
    ),
    deviceListTelemetryProvider.overrideWithValue(telemetry),
  ],
);

final class _FixedCorrelationFactory implements HouseholdCorrelationIdFactory {
  var _sequence = 0;

  @override
  ApCorrelationId nextCorrelationId() {
    _sequence += 1;
    return ApCorrelationId('correlation-$_sequence');
  }
}

final class _RecordingGateway implements DeviceListGateway {
  _RecordingGateway({
    this.results = const <DeviceListGatewayResult>[],
    this.pending,
  });

  final List<DeviceListGatewayResult> results;
  final Completer<DeviceListGatewayResult>? pending;
  final List<DeviceListRequest> requests = <DeviceListRequest>[];
  var _index = 0;

  @override
  Future<DeviceListGatewayResult> load(DeviceListRequest request) async {
    requests.add(request);
    if (pending case final Completer<DeviceListGatewayResult> value) {
      return value.future;
    }
    if (_index < results.length) {
      return results[_index++];
    }
    return DeviceListGatewaySucceeded(_snapshot());
  }
}

final class _RecordingBreadcrumbs implements BreadcrumbRecorder {
  final List<Map<String, Object?>> metadata = <Map<String, Object?>>[];

  @override
  void record(String operation, Map<String, Object?> metadata) {
    this.metadata.add(<String, Object?>{'operation': operation, ...metadata});
  }
}
