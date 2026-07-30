import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/identity/device_access_detail/application/device_access_detail_controller.dart';
import 'package:family_mobile/features/identity/device_access_detail/domain/device_access_detail.dart';
import 'package:family_mobile/features/identity/device_list/domain/device_list.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loads the safe detail projection with a fresh correlation', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      loadResults: <DeviceAccessDetailLoadResult>[
        DeviceAccessDetailLoadSucceeded(_snapshot),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final DeviceAccessDetailController controller = container.read(
      deviceAccessDetailControllerProvider.notifier,
    );

    controller.begin(_context);
    final DeviceAccessDetailSnapshot? result = await controller.load();

    expect(result, same(_snapshot));
    expect(gateway.loadRequests.single.correlationId.value, 'correlation-1');
    expect(
      container.read(deviceAccessDetailControllerProvider).screenState,
      isA<ApScreenContent<DeviceAccessDetailSnapshot>>(),
    );
  });

  test('both confirmation steps are side-effect-free', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      loadResults: <DeviceAccessDetailLoadResult>[
        DeviceAccessDetailLoadSucceeded(_snapshot),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final DeviceAccessDetailController controller = container.read(
      deviceAccessDetailControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();
    controller.reviewImpact();
    expect(
      container.read(deviceAccessDetailControllerProvider).step,
      DeviceAccessDetailStep.impactConfirmation,
    );
    controller.continueToFinalConfirmation();
    expect(
      container.read(deviceAccessDetailControllerProvider).step,
      DeviceAccessDetailStep.destructiveConfirmation,
    );
    expect(gateway.revokeRequests, isEmpty);
  });

  test(
    'confirmed revoke uses exact metadata and commits only on success',
    () async {
      final _RecordingGateway gateway = _RecordingGateway(
        loadResults: <DeviceAccessDetailLoadResult>[
          DeviceAccessDetailLoadSucceeded(_snapshot),
        ],
        revokeResults: const <DeviceAccessRevokeResult>[
          DeviceAccessRevokeSucceeded(_receipt),
        ],
      );
      final ProviderContainer container = _container(gateway);
      addTearDown(container.dispose);
      final DeviceAccessDetailController controller = container.read(
        deviceAccessDetailControllerProvider.notifier,
      );

      controller.begin(_context);
      await controller.load();
      controller.reviewImpact();
      controller.continueToFinalConfirmation();
      final DeviceAccessRevokeReceipt? result = await controller
          .confirmRevoke();

      expect(result, same(_receipt));
      final DeviceAccessRevokeRequest request = gateway.revokeRequests.single;
      expect(request.expectedAuthorizationVersion, 4);
      expect(request.reasonCode, 'USER_REQUEST');
      expect(request.correlationId.value, 'command-correlation-1');
      expect(request.idempotencyKey.value, 'mobile-command-1');
      final DeviceAccessDetailModel model = container.read(
        deviceAccessDetailControllerProvider,
      );
      expect(model.step, DeviceAccessDetailStep.success);
      expect(model.receipt, same(_receipt));
    },
  );

  test('retry after an uncertain failure reuses the same command', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      loadResults: <DeviceAccessDetailLoadResult>[
        DeviceAccessDetailLoadSucceeded(_snapshot),
      ],
      revokeResults: const <DeviceAccessRevokeResult>[
        DeviceAccessRevokeFailed(
          reason: DeviceAccessDetailFailureReason.timeout,
          failure: ApFailure(
            code: ApErrorCode.timeout,
            message: 'synthetic-timeout',
            retryable: true,
          ),
        ),
        DeviceAccessRevokeSucceeded(_receipt),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final DeviceAccessDetailController controller = container.read(
      deviceAccessDetailControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();
    controller.reviewImpact();
    controller.continueToFinalConfirmation();
    expect(await controller.confirmRevoke(), isNull);
    expect(
      container.read(deviceAccessDetailControllerProvider).step,
      DeviceAccessDetailStep.detail,
    );
    await controller.retry();

    expect(gateway.revokeRequests, hasLength(2));
    expect(
      gateway.revokeRequests[1].idempotencyKey.value,
      gateway.revokeRequests[0].idempotencyKey.value,
    );
    expect(
      gateway.revokeRequests[1].correlationId.value,
      gateway.revokeRequests[0].correlationId.value,
    );
    expect(
      container.read(deviceAccessDetailControllerProvider).step,
      DeviceAccessDetailStep.success,
    );
  });

  test(
    'recent-auth rejection remains recoverable and does not claim success',
    () async {
      final _RecordingGateway gateway = _RecordingGateway(
        loadResults: <DeviceAccessDetailLoadResult>[
          DeviceAccessDetailLoadSucceeded(_snapshot),
        ],
        revokeResults: const <DeviceAccessRevokeResult>[
          DeviceAccessRevokeFailed(
            reason:
                DeviceAccessDetailFailureReason.recentAuthenticationRequired,
            failure: ApFailure(
              code: ApErrorCode.authorization,
              message: 'AUTH_RECENT_LOGIN_REQUIRED',
            ),
          ),
        ],
      );
      final ProviderContainer container = _container(gateway);
      addTearDown(container.dispose);
      final DeviceAccessDetailController controller = container.read(
        deviceAccessDetailControllerProvider.notifier,
      );

      controller.begin(_context);
      await controller.load();
      controller.reviewImpact();
      controller.continueToFinalConfirmation();
      await controller.confirmRevoke();

      final DeviceAccessDetailModel model = container.read(
        deviceAccessDetailControllerProvider,
      );
      expect(
        model.screenState,
        isA<ApScreenRecoverableError<DeviceAccessDetailSnapshot>>(),
      );
      expect(
        model.failureReason,
        DeviceAccessDetailFailureReason.recentAuthenticationRequired,
      );
      expect(model.receipt, isNull);
    },
  );

  test('telemetry excludes target identifiers and device names', () async {
    final _RecordingBreadcrumbs telemetry = _RecordingBreadcrumbs();
    final ProviderContainer container = _container(
      _RecordingGateway(
        loadResults: <DeviceAccessDetailLoadResult>[
          DeviceAccessDetailLoadSucceeded(_snapshot),
        ],
      ),
      telemetry: telemetry,
    );
    addTearDown(container.dispose);
    final DeviceAccessDetailController controller = container.read(
      deviceAccessDetailControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();

    final String evidence = telemetry.metadata.toString();
    expect(evidence, isNot(contains(_otherDeviceId)));
    expect(evidence, isNot(contains(_otherSessionId)));
    expect(evidence, isNot(contains('Máy tính gia đình')));
  });
}

const String _currentDeviceId = '70000000-0000-4000-8000-000000000041';
const String _otherDeviceId = '70000000-0000-4000-8000-000000000042';
const String _otherSessionId = '72000000-0000-4000-8000-000000000042';

const DeviceAccessDetailContext _context = DeviceAccessDetailContext(
  targetKind: DeviceAccessTargetKind.device,
  targetId: _otherDeviceId,
  currentDeviceId: _currentDeviceId,
);

final AdultDeviceSummary _device = AdultDeviceSummary(
  deviceId: _otherDeviceId,
  displayName: 'Máy tính gia đình',
  platform: AdultDevicePlatform.web,
  appVersion: '1.1.0',
  trustState: AdultDeviceTrustState.untrusted,
  lastSeenAtUtc: DateTime.utc(2027, 7, 19, 14, 15),
  version: 4,
  authorizationVersion: 4,
  isCurrentDevice: false,
);

final AdultSessionSummary _session = AdultSessionSummary(
  sessionId: _otherSessionId,
  deviceId: _otherDeviceId,
  state: AdultSessionState.active,
  issuedAtUtc: DateTime.utc(2027, 7, 10, 14, 15),
  lastSeenAtUtc: DateTime.utc(2027, 7, 19, 14, 15),
  expiresAtUtc: DateTime.utc(2027, 8, 10, 14, 15),
  authorizationVersion: 4,
  version: 4,
  isCurrentSession: false,
);

final DeviceAccessDetailSnapshot _snapshot = DeviceAccessDetailSnapshot(
  context: _context,
  device: _device,
  session: null,
  linkedSessions: <AdultSessionSummary>[_session],
  updatedAtUtc: DateTime.utc(2027, 7, 20, 1, 42),
);

const DeviceAccessRevokeReceipt _receipt = DeviceAccessRevokeReceipt(
  targetKind: DeviceAccessTargetKind.device,
  resourceId: _otherDeviceId,
  version: 5,
  authorizationVersion: 5,
  wasCurrentTarget: false,
);

ProviderContainer _container(
  DeviceAccessDetailGateway gateway, {
  BreadcrumbRecorder telemetry = const NoOpBreadcrumbRecorder(),
}) => ProviderContainer(
  overrides: [
    deviceAccessDetailGatewayProvider.overrideWithValue(gateway),
    deviceAccessDetailCorrelationIdFactoryProvider.overrideWithValue(
      _FixedMetadataFactory(),
    ),
    deviceAccessDetailCommandMetadataFactoryProvider.overrideWithValue(
      _FixedMetadataFactory(),
    ),
    deviceAccessDetailTelemetryProvider.overrideWithValue(telemetry),
  ],
);

final class _FixedMetadataFactory
    implements HouseholdCommandMetadataFactory, HouseholdCorrelationIdFactory {
  var _correlationSequence = 0;
  var _commandSequence = 0;

  @override
  ApCorrelationId nextCorrelationId() {
    _correlationSequence += 1;
    return ApCorrelationId('correlation-$_correlationSequence');
  }

  @override
  HouseholdCommandMetadata next() {
    _commandSequence += 1;
    return HouseholdCommandMetadata(
      correlationId: ApCorrelationId('command-correlation-$_commandSequence'),
      idempotencyKey: ApIdempotencyKey('mobile-command-$_commandSequence'),
    );
  }
}

final class _RecordingGateway implements DeviceAccessDetailGateway {
  _RecordingGateway({
    this.loadResults = const <DeviceAccessDetailLoadResult>[],
    this.revokeResults = const <DeviceAccessRevokeResult>[],
  });

  final List<DeviceAccessDetailLoadResult> loadResults;
  final List<DeviceAccessRevokeResult> revokeResults;
  final List<DeviceAccessDetailLoadRequest> loadRequests =
      <DeviceAccessDetailLoadRequest>[];
  final List<DeviceAccessRevokeRequest> revokeRequests =
      <DeviceAccessRevokeRequest>[];
  var _loadIndex = 0;
  var _revokeIndex = 0;

  @override
  Future<DeviceAccessDetailLoadResult> load(
    DeviceAccessDetailLoadRequest request,
  ) async {
    loadRequests.add(request);
    return loadResults[_loadIndex++];
  }

  @override
  Future<DeviceAccessRevokeResult> revoke(
    DeviceAccessRevokeRequest request,
  ) async {
    revokeRequests.add(request);
    return revokeResults[_revokeIndex++];
  }
}

final class _RecordingBreadcrumbs implements BreadcrumbRecorder {
  final List<Map<String, Object?>> metadata = <Map<String, Object?>>[];

  @override
  void record(String operation, Map<String, Object?> metadata) {
    this.metadata.add(<String, Object?>{'operation': operation, ...metadata});
  }
}
