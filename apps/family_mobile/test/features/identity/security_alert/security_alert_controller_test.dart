import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/identity/security_alert/application/security_alert_controller.dart';
import 'package:family_mobile/features/identity/security_alert/domain/security_alert.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loads the alert with a fresh correlation identifier', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      loadResults: <SecurityAlertLoadResult>[
        SecurityAlertLoadSucceeded(_snapshot),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final SecurityAlertController controller = container.read(
      securityAlertControllerProvider.notifier,
    );

    controller.begin(_context);
    final SecurityAlertSnapshot? result = await controller.load();

    expect(result, same(_snapshot));
    expect(gateway.loadRequests.single.correlationId.value, 'correlation-1');
    expect(
      container.read(securityAlertControllerProvider).screenState,
      isA<ApScreenContent<SecurityAlertSnapshot>>(),
    );
  });

  test('opening and review are side-effect-free', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      loadResults: <SecurityAlertLoadResult>[
        SecurityAlertLoadSucceeded(_snapshot),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final SecurityAlertController controller = container.read(
      securityAlertControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();
    controller.reviewAcknowledgement();

    expect(
      container.read(securityAlertControllerProvider).step,
      SecurityAlertStep.confirmation,
    );
    expect(gateway.acknowledgeRequests, isEmpty);
  });

  test('acknowledgement sends exact metadata and commits receipt', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      loadResults: <SecurityAlertLoadResult>[
        SecurityAlertLoadSucceeded(_snapshot),
      ],
      acknowledgeResults: <AcknowledgeSecurityAlertResult>[
        AcknowledgeSecurityAlertSucceeded(_receipt),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final SecurityAlertController controller = container.read(
      securityAlertControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();
    controller.reviewAcknowledgement();
    final SecurityAlertAcknowledgementReceipt? result = await controller
        .acknowledge();

    expect(result, same(_receipt));
    final AcknowledgeSecurityAlertRequest request =
        gateway.acknowledgeRequests.single;
    expect(request.alertId, _alertId);
    expect(request.expectedVersion, 4);
    expect(request.correlationId.value, 'command-correlation-1');
    expect(request.idempotencyKey.value, 'mobile-command-1');
    final SecurityAlertModel model = container.read(
      securityAlertControllerProvider,
    );
    expect(model.step, SecurityAlertStep.success);
    expect(model.lastKnown?.isSeen, isTrue);
    expect(model.lastKnown?.version, 5);
  });

  test('uncertain retry reuses the exact acknowledgement command', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      loadResults: <SecurityAlertLoadResult>[
        SecurityAlertLoadSucceeded(_snapshot),
      ],
      acknowledgeResults: <AcknowledgeSecurityAlertResult>[
        AcknowledgeSecurityAlertFailed(
          reason: SecurityAlertFailureReason.timeout,
          failure: ApFailure(
            code: ApErrorCode.timeout,
            message: 'synthetic-timeout',
            retryable: true,
          ),
        ),
        AcknowledgeSecurityAlertSucceeded(_receipt),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final SecurityAlertController controller = container.read(
      securityAlertControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();
    controller.reviewAcknowledgement();
    expect(await controller.acknowledge(), isNull);
    await controller.retry();

    expect(gateway.acknowledgeRequests, hasLength(2));
    expect(
      gateway.acknowledgeRequests[1].correlationId.value,
      gateway.acknowledgeRequests[0].correlationId.value,
    );
    expect(
      gateway.acknowledgeRequests[1].idempotencyKey.value,
      gateway.acknowledgeRequests[0].idempotencyKey.value,
    );
    expect(
      container.read(securityAlertControllerProvider).step,
      SecurityAlertStep.success,
    );
  });

  test('stale version reloads instead of replaying the command', () async {
    final SecurityAlertSnapshot refreshed = SecurityAlertSnapshot(
      alertId: _alertId,
      version: 5,
      deviceId: _deviceId,
      devicePlatform: SecurityAlertDevicePlatform.android,
      occurredAtUtc: DateTime.utc(2026, 7, 28, 9, 42),
      observedAtUtc: DateTime.utc(2026, 7, 28, 9, 50),
      access: SecurityAlertAccess.manage,
    );
    final _RecordingGateway gateway = _RecordingGateway(
      loadResults: <SecurityAlertLoadResult>[
        SecurityAlertLoadSucceeded(_snapshot),
        SecurityAlertLoadSucceeded(refreshed),
      ],
      acknowledgeResults: <AcknowledgeSecurityAlertResult>[
        AcknowledgeSecurityAlertFailed(
          reason: SecurityAlertFailureReason.staleVersion,
          failure: ApFailure(
            code: ApErrorCode.conflict,
            message: 'synthetic-stale',
          ),
        ),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final SecurityAlertController controller = container.read(
      securityAlertControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();
    controller.reviewAcknowledgement();
    await controller.acknowledge();
    await controller.retry();

    expect(gateway.acknowledgeRequests, hasLength(1));
    expect(gateway.loadRequests, hasLength(2));
    expect(
      container.read(securityAlertControllerProvider).lastKnown?.version,
      5,
    );
  });

  test('missing alert projection maps to the empty state', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      loadResults: const <SecurityAlertLoadResult>[
        SecurityAlertLoadSucceeded(null),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final SecurityAlertController controller = container.read(
      securityAlertControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();

    expect(
      container.read(securityAlertControllerProvider).screenState,
      isA<ApScreenEmpty<SecurityAlertSnapshot>>(),
    );
  });

  test('telemetry excludes alert, device and command identifiers', () async {
    final _RecordingBreadcrumbs telemetry = _RecordingBreadcrumbs();
    final ProviderContainer container = _container(
      _RecordingGateway(
        loadResults: <SecurityAlertLoadResult>[
          SecurityAlertLoadSucceeded(_snapshot),
        ],
        acknowledgeResults: <AcknowledgeSecurityAlertResult>[
          AcknowledgeSecurityAlertSucceeded(_receipt),
        ],
      ),
      telemetry: telemetry,
    );
    addTearDown(container.dispose);
    final SecurityAlertController controller = container.read(
      securityAlertControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();
    controller.reviewAcknowledgement();
    await controller.acknowledge();

    final String evidence = telemetry.metadata.toString();
    expect(evidence, isNot(contains(_alertId)));
    expect(evidence, isNot(contains(_deviceId)));
    expect(evidence, isNot(contains('command-correlation-1')));
    expect(evidence, isNot(contains('mobile-command-1')));
  });
}

const String _alertId = '44000000-0000-4000-8000-000000000044';
const String _deviceId = '70000000-0000-4000-8000-000000000042';
const SecurityAlertContext _context = SecurityAlertContext(alertId: _alertId);

final SecurityAlertSnapshot _snapshot = SecurityAlertSnapshot(
  alertId: _alertId,
  version: 4,
  deviceId: _deviceId,
  devicePlatform: SecurityAlertDevicePlatform.android,
  occurredAtUtc: DateTime.utc(2026, 7, 28, 9, 42),
  observedAtUtc: DateTime.utc(2026, 7, 28, 9, 45),
  access: SecurityAlertAccess.manage,
);

final SecurityAlertAcknowledgementReceipt _receipt =
    SecurityAlertAcknowledgementReceipt(
      alertId: _alertId,
      version: 5,
      seenAtUtc: _seenAtUtc,
    );
final DateTime _seenAtUtc = DateTime.utc(2026, 7, 28, 9, 46);

ProviderContainer _container(
  SecurityAlertGateway gateway, {
  BreadcrumbRecorder telemetry = const NoOpBreadcrumbRecorder(),
}) => ProviderContainer(
  overrides: [
    securityAlertGatewayProvider.overrideWithValue(gateway),
    securityAlertCorrelationIdFactoryProvider.overrideWithValue(
      _FixedMetadataFactory(),
    ),
    securityAlertCommandMetadataFactoryProvider.overrideWithValue(
      _FixedMetadataFactory(),
    ),
    securityAlertTelemetryProvider.overrideWithValue(telemetry),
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

final class _RecordingGateway implements SecurityAlertGateway {
  _RecordingGateway({
    this.loadResults = const <SecurityAlertLoadResult>[],
    this.acknowledgeResults = const <AcknowledgeSecurityAlertResult>[],
  });

  final List<SecurityAlertLoadResult> loadResults;
  final List<AcknowledgeSecurityAlertResult> acknowledgeResults;
  final List<SecurityAlertLoadRequest> loadRequests =
      <SecurityAlertLoadRequest>[];
  final List<AcknowledgeSecurityAlertRequest> acknowledgeRequests =
      <AcknowledgeSecurityAlertRequest>[];
  var _loadIndex = 0;
  var _acknowledgeIndex = 0;

  @override
  Future<SecurityAlertLoadResult> load(SecurityAlertLoadRequest request) async {
    loadRequests.add(request);
    return loadResults[_loadIndex++];
  }

  @override
  Future<AcknowledgeSecurityAlertResult> acknowledge(
    AcknowledgeSecurityAlertRequest request,
  ) async {
    acknowledgeRequests.add(request);
    return acknowledgeResults[_acknowledgeIndex++];
  }
}

final class _RecordingBreadcrumbs implements BreadcrumbRecorder {
  final List<Map<String, Object?>> metadata = <Map<String, Object?>>[];

  @override
  void record(String operation, Map<String, Object?> metadata) {
    this.metadata.add(<String, Object?>{'operation': operation, ...metadata});
  }
}
