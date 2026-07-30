import 'dart:async';

import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/caregiver_child_access/application/caregiver_child_access_controller.dart';
import 'package:family_mobile/features/household/caregiver_child_access/domain/caregiver_child_access.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('load exposes a complete editable projection', () async {
    final _RecordingGateway gateway = _RecordingGateway();
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final CaregiverChildAccessController controller = container.read(
      caregiverChildAccessControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();

    final CaregiverChildAccessModel model = container.read(
      caregiverChildAccessControllerProvider,
    );
    expect(
      model.screenState,
      isA<ApScreenContent<CaregiverChildAccessSnapshot>>(),
    );
    expect(model.selectedChildProfileIds, const <String>{_childMay});
    expect(gateway.loadRequests.single.correlationId.value, 'view-correlation');
  });

  test(
    'selection and confirmation are side-effect free until submit',
    () async {
      final _RecordingGateway gateway = _RecordingGateway();
      final ProviderContainer container = _container(gateway);
      addTearDown(container.dispose);
      final CaregiverChildAccessController controller = container.read(
        caregiverChildAccessControllerProvider.notifier,
      );
      controller.begin(_context);
      await controller.load();

      controller.toggleChild(_childNang);
      expect(controller.review(), isTrue);

      expect(gateway.updateRequests, isEmpty);
      expect(
        container.read(caregiverChildAccessControllerProvider).step,
        CaregiverChildAccessStep.confirmation,
      );
    },
  );

  test(
    'submit sends sorted explicit scope and versioned command metadata',
    () async {
      final _RecordingGateway gateway = _RecordingGateway();
      final ProviderContainer container = _container(gateway);
      addTearDown(container.dispose);
      final CaregiverChildAccessController controller = container.read(
        caregiverChildAccessControllerProvider.notifier,
      );
      controller.begin(_context);
      await controller.load();

      controller.toggleChild(_childNang);
      controller.review();
      final CaregiverChildAccessReceipt? receipt = await controller.submit();

      expect(receipt, isNotNull);
      expect(gateway.updateRequests, hasLength(1));
      expect(gateway.updateRequests.single.familyId, _familyId);
      expect(gateway.updateRequests.single.memberId, _memberId);
      expect(gateway.updateRequests.single.expectedVersion, 3);
      expect(gateway.updateRequests.single.childProfileIds, <String>[
        _childMay,
        _childNang,
      ]);
      expect(
        gateway.updateRequests.single.correlationId.value,
        'command-correlation',
      );
      expect(
        gateway.updateRequests.single.idempotencyKey.value,
        'command-idempotency',
      );
      final CaregiverChildAccessModel model = container.read(
        caregiverChildAccessControllerProvider,
      );
      expect(model.step, CaregiverChildAccessStep.success);
      expect(model.snapshot?.memberVersion, 4);
    },
  );

  test('unknown child ID cannot be selected', () async {
    final _RecordingGateway gateway = _RecordingGateway();
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final CaregiverChildAccessController controller = container.read(
      caregiverChildAccessControllerProvider.notifier,
    );
    controller.begin(_context);
    await controller.load();

    controller.toggleChild('not-an-allowed-child');

    expect(
      container
          .read(caregiverChildAccessControllerProvider)
          .selectedChildProfileIds,
      const <String>{_childMay},
    );
    expect(controller.review(), isFalse);
  });

  test('timeout retry reuses the exact command intent', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      updateResults: <CaregiverChildAccessUpdateResult>[
        const CaregiverChildAccessUpdateFailed(
          reason: CaregiverChildAccessFailureReason.timeout,
          failure: ApFailure(
            code: ApErrorCode.timeout,
            message: 'synthetic-timeout',
            retryable: true,
          ),
        ),
        CaregiverChildAccessUpdateSucceeded(_receipt()),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final CaregiverChildAccessController controller = container.read(
      caregiverChildAccessControllerProvider.notifier,
    );
    controller.begin(_context);
    await controller.load();
    controller.toggleChild(_childNang);
    controller.review();

    await controller.submit();
    await controller.retry();

    expect(gateway.updateRequests, hasLength(2));
    expect(
      gateway.updateRequests[1].correlationId.value,
      gateway.updateRequests[0].correlationId.value,
    );
    expect(
      gateway.updateRequests[1].idempotencyKey.value,
      gateway.updateRequests[0].idempotencyKey.value,
    );
    expect(
      gateway.updateRequests[1].childProfileIds,
      gateway.updateRequests[0].childProfileIds,
    );
  });

  test(
    'stale version recovery reloads instead of replaying the command',
    () async {
      final _RecordingGateway gateway = _RecordingGateway(
        updateResults: const <CaregiverChildAccessUpdateResult>[
          CaregiverChildAccessUpdateFailed(
            reason: CaregiverChildAccessFailureReason.staleVersion,
            failure: ApFailure(
              code: ApErrorCode.conflict,
              message: 'synthetic-stale',
            ),
          ),
        ],
      );
      final ProviderContainer container = _container(gateway);
      addTearDown(container.dispose);
      final CaregiverChildAccessController controller = container.read(
        caregiverChildAccessControllerProvider.notifier,
      );
      controller.begin(_context);
      await controller.load();
      controller.toggleChild(_childNang);
      controller.review();

      await controller.submit();
      await controller.retry();

      expect(gateway.updateRequests, hasLength(1));
      expect(gateway.loadRequests, hasLength(2));
      expect(
        container
            .read(caregiverChildAccessControllerProvider)
            .selectedChildProfileIds,
        const <String>{_childMay},
      );
    },
  );

  test(
    'an incomplete projection is blocked before it becomes editable',
    () async {
      final CaregiverChildAccessSnapshot incomplete = _snapshot(
        completeness: CaregiverChildAccessCompleteness.memberScopeOnly,
      );
      final _RecordingGateway gateway = _RecordingGateway(
        loadResults: <CaregiverChildAccessLoadResult>[
          CaregiverChildAccessLoadSucceeded(incomplete),
        ],
      );
      final ProviderContainer container = _container(gateway);
      addTearDown(container.dispose);
      final CaregiverChildAccessController controller = container.read(
        caregiverChildAccessControllerProvider.notifier,
      );

      controller.begin(_context);
      await controller.load();

      expect(
        container.read(caregiverChildAccessControllerProvider).screenState,
        isA<ApScreenBlockingError<CaregiverChildAccessSnapshot>>(),
      );
    },
  );

  for (final _FailureCase candidate in <_FailureCase>[
    const _FailureCase(
      CaregiverChildAccessFailureReason.offline,
      ApScreenOfflineWithCache<CaregiverChildAccessSnapshot>,
    ),
    const _FailureCase(
      CaregiverChildAccessFailureReason.accessDenied,
      ApScreenPermissionDenied<CaregiverChildAccessSnapshot>,
    ),
    const _FailureCase(
      CaregiverChildAccessFailureReason.recentAuthenticationRequired,
      ApScreenSessionExpired<CaregiverChildAccessSnapshot>,
    ),
    const _FailureCase(
      CaregiverChildAccessFailureReason.auditFailed,
      ApScreenBlockingError<CaregiverChildAccessSnapshot>,
    ),
    const _FailureCase(
      CaregiverChildAccessFailureReason.childScopeInvalid,
      ApScreenRecoverableError<CaregiverChildAccessSnapshot>,
    ),
  ]) {
    test('maps ${candidate.reason.name} to ${candidate.expected}', () async {
      final _RecordingGateway gateway = _RecordingGateway(
        updateResults: <CaregiverChildAccessUpdateResult>[
          CaregiverChildAccessUpdateFailed(
            reason: candidate.reason,
            failure: const ApFailure(
              code: ApErrorCode.unknown,
              message: 'synthetic',
            ),
          ),
        ],
      );
      final ProviderContainer container = _container(gateway);
      addTearDown(container.dispose);
      final CaregiverChildAccessController controller = container.read(
        caregiverChildAccessControllerProvider.notifier,
      );
      controller.begin(_context);
      await controller.load();
      controller.toggleChild(_childNang);
      controller.review();

      await controller.submit();

      expect(
        container
            .read(caregiverChildAccessControllerProvider)
            .screenState
            .runtimeType,
        candidate.expected,
      );
    });
  }

  test(
    'a superseded asynchronous load cannot overwrite the new context',
    () async {
      final Completer<CaregiverChildAccessLoadResult> pending =
          Completer<CaregiverChildAccessLoadResult>();
      final _RecordingGateway gateway = _RecordingGateway(pendingLoad: pending);
      final ProviderContainer container = _container(gateway);
      addTearDown(container.dispose);
      final CaregiverChildAccessController controller = container.read(
        caregiverChildAccessControllerProvider.notifier,
      );
      controller.begin(_context);
      final Future<CaregiverChildAccessSnapshot?> first = controller.load();

      controller.begin(
        const CaregiverChildAccessContext(
          familyId: '70000000-0000-4000-8000-000000000049',
          memberId: '72000000-0000-4000-8000-000000000049',
        ),
      );
      pending.complete(CaregiverChildAccessLoadSucceeded(_snapshot()));

      expect(await first, isNull);
      expect(
        container
            .read(caregiverChildAccessControllerProvider)
            .context
            ?.memberId,
        '72000000-0000-4000-8000-000000000049',
      );
    },
  );

  test('telemetry excludes family, member, child IDs and names', () async {
    final _RecordingBreadcrumbs telemetry = _RecordingBreadcrumbs();
    final _RecordingGateway gateway = _RecordingGateway();
    final ProviderContainer container = _container(
      gateway,
      telemetry: telemetry,
    );
    addTearDown(container.dispose);
    final CaregiverChildAccessController controller = container.read(
      caregiverChildAccessControllerProvider.notifier,
    );
    controller.begin(_context);
    await controller.load();
    controller.toggleChild(_childNang);
    controller.review();
    await controller.submit();

    final String evidence = telemetry.metadata.toString();
    expect(evidence, isNot(contains(_familyId)));
    expect(evidence, isNot(contains(_memberId)));
    expect(evidence, isNot(contains(_childMay)));
    expect(evidence, isNot(contains(_childNang)));
    expect(evidence, isNot(contains('Mai An')));
    expect(evidence, isNot(contains('Bé Mây')));
  });
}

const String _familyId = '70000000-0000-4000-8000-000000000040';
const String _memberId = '72000000-0000-4000-8000-000000000040';
const String _childMay = '71000000-0000-4000-8000-000000000040';
const String _childNang = '71000000-0000-4000-8000-000000000041';

const CaregiverChildAccessContext _context = CaregiverChildAccessContext(
  familyId: _familyId,
  memberId: _memberId,
);

CaregiverChildAccessSnapshot _snapshot({
  CaregiverChildAccessCompleteness completeness =
      CaregiverChildAccessCompleteness.complete,
}) => CaregiverChildAccessSnapshot(
  familyId: _familyId,
  memberId: _memberId,
  caregiverDisplayName: 'Mai An',
  memberVersion: 3,
  authorizationVersion: 3,
  childOptions: const <CaregiverChildOption>[
    CaregiverChildOption(
      childProfileId: _childMay,
      nickname: 'Bé Mây',
      ageBand: CaregiverChildAgeBand.thirtySixToFortySevenMonths,
      languageMode: CaregiverChildLanguageMode.vietnamese,
      version: 2,
    ),
    CaregiverChildOption(
      childProfileId: _childNang,
      nickname: 'Bé Nắng',
      ageBand: CaregiverChildAgeBand.fortyEightToFiftyNineMonths,
      languageMode: CaregiverChildLanguageMode.vietnamese,
      version: 1,
    ),
  ],
  selectedChildProfileIds: const <String>{_childMay},
  updatedAtUtc: DateTime.utc(2027, 7, 20, 10, 30),
  canManage: true,
  completeness: completeness,
);

CaregiverChildAccessReceipt _receipt() => const CaregiverChildAccessReceipt(
  familyId: _familyId,
  memberId: _memberId,
  childProfileIds: <String>[_childMay, _childNang],
  version: 4,
  authorizationVersion: 4,
);

ProviderContainer _container(
  CaregiverChildAccessGateway gateway, {
  BreadcrumbRecorder telemetry = const NoOpBreadcrumbRecorder(),
}) => ProviderContainer(
  overrides: [
    caregiverChildAccessGatewayProvider.overrideWithValue(gateway),
    caregiverChildAccessCorrelationIdFactoryProvider.overrideWithValue(
      const _FixedCorrelationFactory(),
    ),
    caregiverChildAccessCommandMetadataFactoryProvider.overrideWithValue(
      const _FixedMetadataFactory(),
    ),
    caregiverChildAccessTelemetryProvider.overrideWithValue(telemetry),
  ],
);

final class _FixedCorrelationFactory implements HouseholdCorrelationIdFactory {
  const _FixedCorrelationFactory();

  @override
  ApCorrelationId nextCorrelationId() =>
      const ApCorrelationId('view-correlation');
}

final class _FixedMetadataFactory implements HouseholdCommandMetadataFactory {
  const _FixedMetadataFactory();

  @override
  HouseholdCommandMetadata next() => const HouseholdCommandMetadata(
    correlationId: ApCorrelationId('command-correlation'),
    idempotencyKey: ApIdempotencyKey('command-idempotency'),
  );
}

final class _RecordingGateway implements CaregiverChildAccessGateway {
  _RecordingGateway({
    this.loadResults = const <CaregiverChildAccessLoadResult>[],
    this.updateResults = const <CaregiverChildAccessUpdateResult>[],
    this.pendingLoad,
  });

  final List<CaregiverChildAccessLoadResult> loadResults;
  final List<CaregiverChildAccessUpdateResult> updateResults;
  final Completer<CaregiverChildAccessLoadResult>? pendingLoad;
  final List<CaregiverChildAccessLoadRequest> loadRequests =
      <CaregiverChildAccessLoadRequest>[];
  final List<CaregiverChildAccessUpdateRequest> updateRequests =
      <CaregiverChildAccessUpdateRequest>[];
  var _loadIndex = 0;
  var _updateIndex = 0;

  @override
  Future<CaregiverChildAccessLoadResult> load(
    CaregiverChildAccessLoadRequest request,
  ) async {
    loadRequests.add(request);
    if (pendingLoad
        case final Completer<CaregiverChildAccessLoadResult> value) {
      return value.future;
    }
    if (_loadIndex < loadResults.length) {
      return loadResults[_loadIndex++];
    }
    return CaregiverChildAccessLoadSucceeded(_snapshot());
  }

  @override
  Future<CaregiverChildAccessUpdateResult> update(
    CaregiverChildAccessUpdateRequest request,
  ) async {
    updateRequests.add(request);
    if (_updateIndex < updateResults.length) {
      return updateResults[_updateIndex++];
    }
    return CaregiverChildAccessUpdateSucceeded(_receipt());
  }
}

final class _RecordingBreadcrumbs implements BreadcrumbRecorder {
  final List<Map<String, Object?>> metadata = <Map<String, Object?>>[];

  @override
  void record(String operation, Map<String, Object?> metadata) {
    this.metadata.add(metadata);
  }
}

final class _FailureCase {
  const _FailureCase(this.reason, this.expected);

  final CaregiverChildAccessFailureReason reason;
  final Type expected;
}
