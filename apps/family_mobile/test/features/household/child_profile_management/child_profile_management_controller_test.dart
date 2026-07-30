import 'dart:async';

import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/child_profile_management/application/child_profile_management_controller.dart';
import 'package:family_mobile/features/household/child_profile_management/domain/child_profile_management.dart';
import 'package:family_mobile/features/household/domain/child_profile_fields.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('load is read-only and seeds the released minimal fields', () async {
    final _RecordingGateway gateway = _RecordingGateway();
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final ChildProfileManagementController controller = container.read(
      childProfileManagementControllerProvider.notifier,
    )..begin(_context);

    await controller.load();

    final ChildProfileManagementModel model = container.read(
      childProfileManagementControllerProvider,
    );
    expect(gateway.loadRequests, hasLength(1));
    expect(gateway.updateRequests, isEmpty);
    expect(gateway.archiveRequests, isEmpty);
    expect(model.snapshot, _activeSnapshot);
    expect(model.draft.nickname, 'Mây');
    expect(model.step, ChildProfileManagementStep.edit);
  });

  test(
    'review is side-effect free and update uses optimistic version',
    () async {
      final _RecordingGateway gateway = _RecordingGateway();
      final ProviderContainer container = await _readyContainer(gateway);
      addTearDown(container.dispose);
      final ChildProfileManagementController controller = container.read(
        childProfileManagementControllerProvider.notifier,
      );

      controller.updateNickname('  Mây mới  ');
      controller.updateLanguageMode(ChildLanguageMode.bridgeVietnameseEnglish);
      controller.reviewUpdate();
      expect(gateway.updateRequests, isEmpty);
      expect(
        container.read(childProfileManagementControllerProvider).step,
        ChildProfileManagementStep.updateConfirmation,
      );

      await controller.submitUpdate();

      final ChildProfileUpdateRequest request = gateway.updateRequests.single;
      expect(request.nickname, 'Mây mới');
      expect(request.expectedVersion, 3);
      expect(request.correlationId.value, 'correlation-f054');
      expect(request.idempotencyKey.value, 'test-key');
      expect(
        container.read(childProfileManagementControllerProvider).step,
        ChildProfileManagementStep.updateSuccess,
      );
    },
  );

  test(
    'archive requires a destructive confirmation and recent response',
    () async {
      final _RecordingGateway gateway = _RecordingGateway();
      final ProviderContainer container = await _readyContainer(gateway);
      addTearDown(container.dispose);
      final ChildProfileManagementController controller = container.read(
        childProfileManagementControllerProvider.notifier,
      );

      controller.requestArchive();
      expect(gateway.archiveRequests, isEmpty);
      expect(
        container.read(childProfileManagementControllerProvider).step,
        ChildProfileManagementStep.archiveConfirmation,
      );

      await controller.confirmArchive();

      expect(gateway.archiveRequests.single.expectedVersion, 3);
      final ChildProfileManagementModel model = container.read(
        childProfileManagementControllerProvider,
      );
      expect(model.step, ChildProfileManagementStep.archiveSuccess);
      expect(model.snapshot?.lifecycle, ChildProfileLifecycle.archived);
      expect(model.isReadOnly, isTrue);
    },
  );

  test('returning from update review keeps the unsaved draft', () async {
    final _RecordingGateway gateway = _RecordingGateway();
    final ProviderContainer container = await _readyContainer(gateway);
    addTearDown(container.dispose);
    final ChildProfileManagementController controller = container.read(
      childProfileManagementControllerProvider.notifier,
    );

    controller.updateNickname('Mây mới');
    controller.reviewUpdate();
    controller.continueEditing();

    final ChildProfileManagementModel model = container.read(
      childProfileManagementControllerProvider,
    );
    expect(model.step, ChildProfileManagementStep.edit);
    expect(model.draft.nickname, 'Mây mới');
    expect(gateway.updateRequests, isEmpty);
  });

  test('duplicate command is locked while unresolved', () async {
    final Completer<ChildProfileMutationResult> pending =
        Completer<ChildProfileMutationResult>();
    final _RecordingGateway gateway = _RecordingGateway(pendingUpdate: pending);
    final ProviderContainer container = await _readyContainer(gateway);
    addTearDown(container.dispose);
    final ChildProfileManagementController controller = container.read(
      childProfileManagementControllerProvider.notifier,
    );
    controller.updateNickname('Mây mới');
    controller.reviewUpdate();

    final Future<ChildProfileSnapshot?> first = controller.submitUpdate();
    final ChildProfileSnapshot? second = await controller.submitUpdate();

    expect(second, isNull);
    expect(gateway.updateRequests, hasLength(1));
    pending.complete(const ChildProfileMutationSucceeded(_updatedSnapshot));
    await first;
  });

  test('unknown-outcome retry reuses command safety metadata', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      updateResults: const <ChildProfileMutationResult>[
        ChildProfileMutationFailed(
          reason: ChildProfileManagementFailureReason.timeout,
          failure: ApFailure(
            code: ApErrorCode.timeout,
            message: 'timeout',
            retryable: true,
          ),
        ),
        ChildProfileMutationSucceeded(_updatedSnapshot),
      ],
    );
    final ProviderContainer container = await _readyContainer(gateway);
    addTearDown(container.dispose);
    final ChildProfileManagementController controller = container.read(
      childProfileManagementControllerProvider.notifier,
    );
    controller.updateNickname('Mây mới');
    controller.reviewUpdate();

    await controller.submitUpdate();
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
  });

  test('stale version reloads instead of replaying the old mutation', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      updateResults: const <ChildProfileMutationResult>[
        ChildProfileMutationFailed(
          reason: ChildProfileManagementFailureReason.staleVersion,
          failure: ApFailure(
            code: ApErrorCode.conflict,
            message: 'stale',
            retryable: true,
          ),
        ),
      ],
    );
    final ProviderContainer container = await _readyContainer(gateway);
    addTearDown(container.dispose);
    final ChildProfileManagementController controller = container.read(
      childProfileManagementControllerProvider.notifier,
    );
    controller.updateNickname('Mây mới');
    controller.reviewUpdate();
    await controller.submitUpdate();

    await controller.retry();

    expect(gateway.updateRequests, hasLength(1));
    expect(gateway.loadRequests, hasLength(2));
  });

  test(
    'idempotency conflict reloads instead of replaying the rejected key',
    () async {
      final _RecordingGateway gateway = _RecordingGateway(
        updateResults: const <ChildProfileMutationResult>[
          ChildProfileMutationFailed(
            reason: ChildProfileManagementFailureReason.idempotencyConflict,
            failure: ApFailure(
              code: ApErrorCode.conflict,
              message: 'idempotency-conflict',
              retryable: true,
            ),
          ),
        ],
      );
      final ProviderContainer container = await _readyContainer(gateway);
      addTearDown(container.dispose);
      final ChildProfileManagementController controller = container.read(
        childProfileManagementControllerProvider.notifier,
      );
      controller.updateNickname('Mây mới');
      controller.reviewUpdate();
      await controller.submitUpdate();

      await controller.retry();

      expect(gateway.updateRequests, hasLength(1));
      expect(gateway.loadRequests, hasLength(2));
    },
  );

  for (final _FailureCase candidate in <_FailureCase>[
    const _FailureCase(
      ChildProfileManagementFailureReason.accessDenied,
      ApErrorCode.authorization,
      ApScreenPermissionDenied<ChildProfileSnapshot>,
    ),
    const _FailureCase(
      ChildProfileManagementFailureReason.sessionExpired,
      ApErrorCode.authorization,
      ApScreenSessionExpired<ChildProfileSnapshot>,
    ),
    const _FailureCase(
      ChildProfileManagementFailureReason.recentAuthenticationRequired,
      ApErrorCode.authorization,
      ApScreenSessionExpired<ChildProfileSnapshot>,
    ),
    const _FailureCase(
      ChildProfileManagementFailureReason.offline,
      ApErrorCode.offline,
      ApScreenOfflineWithCache<ChildProfileSnapshot>,
    ),
    const _FailureCase(
      ChildProfileManagementFailureReason.auditFailed,
      ApErrorCode.unavailable,
      ApScreenBlockingError<ChildProfileSnapshot>,
    ),
  ]) {
    test('maps ${candidate.reason.name} to ${candidate.expected}', () async {
      final _RecordingGateway gateway = _RecordingGateway(
        archiveResults: <ChildProfileMutationResult>[
          ChildProfileMutationFailed(
            reason: candidate.reason,
            failure: ApFailure(code: candidate.code, message: 'synthetic'),
          ),
        ],
      );
      final ProviderContainer container = await _readyContainer(gateway);
      addTearDown(container.dispose);
      final ChildProfileManagementController controller = container.read(
        childProfileManagementControllerProvider.notifier,
      );
      controller.requestArchive();
      await controller.confirmArchive();

      final ChildProfileManagementModel model = container.read(
        childProfileManagementControllerProvider,
      );
      expect(model.screenState.runtimeType, candidate.expected);
      expect(model.failureReason, candidate.reason);
    });
  }

  test('telemetry excludes family, child and profile field values', () async {
    final _Breadcrumbs breadcrumbs = _Breadcrumbs();
    final _RecordingGateway gateway = _RecordingGateway();
    final ProviderContainer container = await _readyContainer(
      gateway,
      breadcrumbs: breadcrumbs,
    );
    addTearDown(container.dispose);
    final ChildProfileManagementController controller = container.read(
      childProfileManagementControllerProvider.notifier,
    );
    controller.updateNickname('Tên riêng không được ghi');
    controller.reviewUpdate();
    await controller.submitUpdate();

    final String evidence = breadcrumbs.metadata.toString();
    expect(evidence, isNot(contains(_context.familyId)));
    expect(evidence, isNot(contains(_context.childProfileId)));
    expect(evidence, isNot(contains('Tên riêng không được ghi')));
    expect(evidence, isNot(contains('36_47_MONTHS')));
  });
}

const ChildProfileManagementContext _context = ChildProfileManagementContext(
  familyId: '70000000-0000-4000-8000-000000000054',
  childProfileId: '71000000-0000-4000-8000-000000000054',
);

const ChildProfileSnapshot _activeSnapshot = ChildProfileSnapshot(
  childProfileId: '71000000-0000-4000-8000-000000000054',
  familyId: '70000000-0000-4000-8000-000000000054',
  nickname: 'Mây',
  ageBand: ChildAgeBand.thirtySixToFortySevenMonths,
  languageMode: ChildLanguageMode.vietnamese,
  lifecycle: ChildProfileLifecycle.active,
  version: 3,
);

const ChildProfileSnapshot _updatedSnapshot = ChildProfileSnapshot(
  childProfileId: '71000000-0000-4000-8000-000000000054',
  familyId: '70000000-0000-4000-8000-000000000054',
  nickname: 'Mây mới',
  ageBand: ChildAgeBand.thirtySixToFortySevenMonths,
  languageMode: ChildLanguageMode.bridgeVietnameseEnglish,
  lifecycle: ChildProfileLifecycle.active,
  version: 4,
);

const ChildProfileSnapshot _archivedSnapshot = ChildProfileSnapshot(
  childProfileId: '71000000-0000-4000-8000-000000000054',
  familyId: '70000000-0000-4000-8000-000000000054',
  nickname: 'Mây',
  ageBand: ChildAgeBand.thirtySixToFortySevenMonths,
  languageMode: ChildLanguageMode.vietnamese,
  lifecycle: ChildProfileLifecycle.archived,
  version: 4,
);

Future<ProviderContainer> _readyContainer(
  _RecordingGateway gateway, {
  BreadcrumbRecorder breadcrumbs = const NoOpBreadcrumbRecorder(),
}) async {
  final ProviderContainer container = _container(
    gateway,
    breadcrumbs: breadcrumbs,
  );
  final ChildProfileManagementController controller = container.read(
    childProfileManagementControllerProvider.notifier,
  )..begin(_context);
  await controller.load();
  return container;
}

ProviderContainer _container(
  ChildProfileManagementGateway gateway, {
  BreadcrumbRecorder breadcrumbs = const NoOpBreadcrumbRecorder(),
}) => ProviderContainer(
  overrides: [
    childProfileManagementGatewayProvider.overrideWithValue(gateway),
    childProfileManagementMetadataFactoryProvider.overrideWithValue(
      const _FixedMetadataFactory(),
    ),
    childProfileManagementCorrelationFactoryProvider.overrideWithValue(
      const _FixedCorrelationFactory(),
    ),
    childProfileManagementTelemetryProvider.overrideWithValue(breadcrumbs),
  ],
);

final class _FixedMetadataFactory implements HouseholdCommandMetadataFactory {
  const _FixedMetadataFactory();

  @override
  HouseholdCommandMetadata next() => const HouseholdCommandMetadata(
    correlationId: ApCorrelationId('correlation-f054'),
    idempotencyKey: ApIdempotencyKey('test-key'),
  );
}

final class _FixedCorrelationFactory implements HouseholdCorrelationIdFactory {
  const _FixedCorrelationFactory();

  @override
  ApCorrelationId nextCorrelationId() =>
      const ApCorrelationId('load-correlation-f054');
}

final class _RecordingGateway implements ChildProfileManagementGateway {
  _RecordingGateway({
    this.updateResults = const <ChildProfileMutationResult>[],
    this.archiveResults = const <ChildProfileMutationResult>[],
    this.pendingUpdate,
  });

  final List<ChildProfileMutationResult> updateResults;
  final List<ChildProfileMutationResult> archiveResults;
  final Completer<ChildProfileMutationResult>? pendingUpdate;
  final List<ChildProfileLoadRequest> loadRequests =
      <ChildProfileLoadRequest>[];
  final List<ChildProfileUpdateRequest> updateRequests =
      <ChildProfileUpdateRequest>[];
  final List<ChildProfileArchiveRequest> archiveRequests =
      <ChildProfileArchiveRequest>[];
  var _updateIndex = 0;
  var _archiveIndex = 0;

  @override
  Future<ChildProfileLoadResult> load(ChildProfileLoadRequest request) async {
    loadRequests.add(request);
    return const ChildProfileLoadSucceeded(_activeSnapshot);
  }

  @override
  Future<ChildProfileMutationResult> update(
    ChildProfileUpdateRequest request,
  ) async {
    updateRequests.add(request);
    if (pendingUpdate case final Completer<ChildProfileMutationResult> value) {
      return value.future;
    }
    if (_updateIndex < updateResults.length) {
      return updateResults[_updateIndex++];
    }
    return const ChildProfileMutationSucceeded(_updatedSnapshot);
  }

  @override
  Future<ChildProfileMutationResult> archive(
    ChildProfileArchiveRequest request,
  ) async {
    archiveRequests.add(request);
    if (_archiveIndex < archiveResults.length) {
      return archiveResults[_archiveIndex++];
    }
    return const ChildProfileMutationSucceeded(_archivedSnapshot);
  }
}

final class _FailureCase {
  const _FailureCase(this.reason, this.code, this.expected);

  final ChildProfileManagementFailureReason reason;
  final ApErrorCode code;
  final Type expected;
}

final class _Breadcrumbs implements BreadcrumbRecorder {
  final List<Map<String, Object?>> metadata = <Map<String, Object?>>[];

  @override
  void record(String operation, [Map<String, Object?> data = const {}]) {
    metadata.add(<String, Object?>{'operation': operation, ...data});
  }
}
