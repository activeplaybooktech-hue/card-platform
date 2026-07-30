import 'dart:async';

import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/household/household_creation/application/household_creation_controller.dart';
import 'package:family_mobile/features/household/household_creation/domain/household_creation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('opening F-008 is side-effect free', () {
    final _RecordingGateway gateway = _RecordingGateway();
    final ProviderContainer container = _container(gateway: gateway);
    addTearDown(container.dispose);

    expect(
      container.read(householdCreationControllerProvider).screenState,
      isA<ApScreenInitial<HouseholdCreationReceipt>>(),
    );
    expect(gateway.requests, isEmpty);
  });

  test(
    'blank optional name sends only a null display name and command IDs',
    () async {
      final _RecordingGateway gateway = _RecordingGateway(
        results: <HouseholdCreationGatewayResult>[
          const HouseholdCreationGatewaySucceeded(
            HouseholdCreationReceipt(familyId: 'family-test'),
          ),
        ],
      );
      final ProviderContainer container = _container(gateway: gateway);
      addTearDown(container.dispose);

      final HouseholdCreationReceipt? receipt = await container
          .read(householdCreationControllerProvider.notifier)
          .submit();

      expect(receipt?.familyId, 'family-test');
      expect(gateway.requests, hasLength(1));
      expect(gateway.requests.single.displayName, isNull);
      expect(gateway.requests.single.correlationId.value, 'correlation-test');
      expect(gateway.requests.single.idempotencyKey.value, 'idempotency-test');
      expect(
        container.read(householdCreationControllerProvider).screenState,
        isA<ApScreenContent<HouseholdCreationReceipt>>(),
      );
    },
  );

  test(
    'normalizes the optional name without sending region or language',
    () async {
      final _RecordingGateway gateway = _RecordingGateway();
      final ProviderContainer container = _container(gateway: gateway);
      addTearDown(container.dispose);
      final HouseholdCreationController controller = container.read(
        householdCreationControllerProvider.notifier,
      );

      controller.updateDisplayName('  Nhà Hoa Nắng  ');
      await controller.submit();

      expect(gateway.requests.single.displayName, 'Nhà Hoa Nắng');
      expect(
        container.read(householdCreationControllerProvider).draft.region,
        HouseholdRegion.vietnam,
      );
      expect(
        container.read(householdCreationControllerProvider).draft.language,
        HouseholdLanguage.vietnamese,
      );
    },
  );

  test(
    'rejects a display name longer than the released 120 character limit',
    () async {
      final _RecordingGateway gateway = _RecordingGateway();
      final ProviderContainer container = _container(gateway: gateway);
      addTearDown(container.dispose);
      final HouseholdCreationController controller = container.read(
        householdCreationControllerProvider.notifier,
      );

      controller.updateDisplayName(List<String>.filled(121, 'a').join());
      await controller.submit();

      expect(gateway.requests, isEmpty);
      expect(
        container.read(householdCreationControllerProvider).displayNameIssue,
        HouseholdDisplayNameIssue.tooLong,
      );
    },
  );

  test('locks duplicate submission while one command is unresolved', () async {
    final Completer<HouseholdCreationGatewayResult> pending =
        Completer<HouseholdCreationGatewayResult>();
    final _RecordingGateway gateway = _RecordingGateway(pending: pending);
    final ProviderContainer container = _container(gateway: gateway);
    addTearDown(container.dispose);
    final HouseholdCreationController controller = container.read(
      householdCreationControllerProvider.notifier,
    );

    final Future<HouseholdCreationReceipt?> first = controller.submit();
    final HouseholdCreationReceipt? second = await controller.submit();

    expect(second, isNull);
    expect(gateway.requests, hasLength(1));
    pending.complete(
      const HouseholdCreationGatewaySucceeded(
        HouseholdCreationReceipt(familyId: 'family-test'),
      ),
    );
    await first;
  });

  test('retry reuses the exact idempotency and correlation intent', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      results: <HouseholdCreationGatewayResult>[
        const HouseholdCreationGatewayFailed(
          reason: HouseholdCreationFailureReason.timeout,
          failure: ApFailure(
            code: ApErrorCode.timeout,
            message: 'synthetic-timeout',
            retryable: true,
          ),
        ),
        const HouseholdCreationGatewaySucceeded(
          HouseholdCreationReceipt(familyId: 'family-test'),
        ),
      ],
    );
    final ProviderContainer container = _container(gateway: gateway);
    addTearDown(container.dispose);
    final HouseholdCreationController controller = container.read(
      householdCreationControllerProvider.notifier,
    );

    await controller.submit();
    await controller.retry();

    expect(gateway.requests, hasLength(2));
    expect(
      gateway.requests[1].idempotencyKey.value,
      gateway.requests[0].idempotencyKey.value,
    );
    expect(
      gateway.requests[1].correlationId.value,
      gateway.requests[0].correlationId.value,
    );
  });

  test(
    'editing the draft invalidates an unresolved result and old intent',
    () async {
      final Completer<HouseholdCreationGatewayResult> pending =
          Completer<HouseholdCreationGatewayResult>();
      final _RecordingGateway gateway = _RecordingGateway(pending: pending);
      final ProviderContainer container = _container(gateway: gateway);
      addTearDown(container.dispose);
      final HouseholdCreationController controller = container.read(
        householdCreationControllerProvider.notifier,
      );

      final Future<HouseholdCreationReceipt?> first = controller.submit();
      controller.begin();
      controller.updateDisplayName('Nhà Mới');
      pending.complete(
        const HouseholdCreationGatewaySucceeded(
          HouseholdCreationReceipt(familyId: 'stale-family'),
        ),
      );
      expect(await first, isNull);

      final HouseholdCreationModel model = container.read(
        householdCreationControllerProvider,
      );
      expect(model.draft.displayName, 'Nhà Mới');
      expect(
        model.screenState,
        isA<ApScreenInitial<HouseholdCreationReceipt>>(),
      );
    },
  );

  for (final _FailureCase candidate in <_FailureCase>[
    const _FailureCase(
      HouseholdCreationFailureReason.offline,
      ApErrorCode.offline,
      ApScreenOfflineWithoutCache<HouseholdCreationReceipt>,
    ),
    const _FailureCase(
      HouseholdCreationFailureReason.accessDenied,
      ApErrorCode.authorization,
      ApScreenPermissionDenied<HouseholdCreationReceipt>,
    ),
    const _FailureCase(
      HouseholdCreationFailureReason.sessionExpired,
      ApErrorCode.authorization,
      ApScreenSessionExpired<HouseholdCreationReceipt>,
    ),
    const _FailureCase(
      HouseholdCreationFailureReason.memberLimit,
      ApErrorCode.conflict,
      ApScreenBlockingError<HouseholdCreationReceipt>,
    ),
    const _FailureCase(
      HouseholdCreationFailureReason.auditFailed,
      ApErrorCode.unavailable,
      ApScreenBlockingError<HouseholdCreationReceipt>,
    ),
    const _FailureCase(
      HouseholdCreationFailureReason.unavailable,
      ApErrorCode.unavailable,
      ApScreenBlockingError<HouseholdCreationReceipt>,
    ),
    const _FailureCase(
      HouseholdCreationFailureReason.duplicateUnconfirmed,
      ApErrorCode.conflict,
      ApScreenRecoverableError<HouseholdCreationReceipt>,
    ),
    const _FailureCase(
      HouseholdCreationFailureReason.idempotencyConflict,
      ApErrorCode.conflict,
      ApScreenRecoverableError<HouseholdCreationReceipt>,
    ),
  ]) {
    test('maps ${candidate.reason.name} to ${candidate.expected}', () async {
      final _RecordingGateway gateway = _RecordingGateway(
        results: <HouseholdCreationGatewayResult>[
          HouseholdCreationGatewayFailed(
            reason: candidate.reason,
            failure: ApFailure(
              code: candidate.code,
              message: 'synthetic',
              retryable:
                  candidate.reason ==
                  HouseholdCreationFailureReason.duplicateUnconfirmed,
            ),
          ),
        ],
      );
      final ProviderContainer container = _container(gateway: gateway);
      addTearDown(container.dispose);

      await container
          .read(householdCreationControllerProvider.notifier)
          .submit();

      final HouseholdCreationModel model = container.read(
        householdCreationControllerProvider,
      );
      expect(model.screenState.runtimeType, candidate.expected);
      expect(model.failureReason, candidate.reason);
    });
  }

  test(
    'telemetry records allowlisted outcome without raw draft or receipt',
    () async {
      final _RecordingBreadcrumbs telemetry = _RecordingBreadcrumbs();
      final _RecordingGateway gateway = _RecordingGateway(
        results: <HouseholdCreationGatewayResult>[
          const HouseholdCreationGatewaySucceeded(
            HouseholdCreationReceipt(familyId: 'family-secret'),
          ),
        ],
      );
      final ProviderContainer container = _container(
        gateway: gateway,
        telemetry: telemetry,
      );
      addTearDown(container.dispose);
      final HouseholdCreationController controller = container.read(
        householdCreationControllerProvider.notifier,
      );

      controller.updateDisplayName('Nhà Riêng');
      await controller.submit();

      final String evidence = telemetry.metadata.toString();
      expect(evidence, isNot(contains('Nhà Riêng')));
      expect(evidence, isNot(contains('family-secret')));
      expect(telemetry.operations, <String>[
        'household.create.started',
        'household.create.finished',
      ]);
    },
  );
}

ProviderContainer _container({
  required HouseholdCreationGateway gateway,
  BreadcrumbRecorder telemetry = const NoOpBreadcrumbRecorder(),
}) => ProviderContainer(
  overrides: [
    householdCreationGatewayProvider.overrideWithValue(gateway),
    householdCommandMetadataFactoryProvider.overrideWithValue(
      const _FixedMetadataFactory(),
    ),
    householdCreationTelemetryProvider.overrideWithValue(telemetry),
  ],
);

final class _FixedMetadataFactory implements HouseholdCommandMetadataFactory {
  const _FixedMetadataFactory();

  @override
  HouseholdCommandMetadata next() => const HouseholdCommandMetadata(
    correlationId: ApCorrelationId('correlation-test'),
    idempotencyKey: ApIdempotencyKey('idempotency-test'),
  );
}

final class _RecordingGateway implements HouseholdCreationGateway {
  _RecordingGateway({
    this.results = const <HouseholdCreationGatewayResult>[],
    this.pending,
  });

  final List<HouseholdCreationGatewayResult> results;
  final Completer<HouseholdCreationGatewayResult>? pending;
  final List<HouseholdCreationRequest> requests = <HouseholdCreationRequest>[];
  var _resultIndex = 0;

  @override
  Future<HouseholdCreationGatewayResult> create(
    HouseholdCreationRequest request,
  ) async {
    requests.add(request);
    if (pending case final Completer<HouseholdCreationGatewayResult> value) {
      return value.future;
    }
    if (_resultIndex < results.length) {
      return results[_resultIndex++];
    }
    return const HouseholdCreationGatewaySucceeded(
      HouseholdCreationReceipt(familyId: 'family-default'),
    );
  }
}

final class _RecordingBreadcrumbs implements BreadcrumbRecorder {
  final List<String> operations = <String>[];
  final List<Map<String, Object?>> metadata = <Map<String, Object?>>[];

  @override
  void record(String operation, Map<String, Object?> metadata) {
    operations.add(operation);
    this.metadata.add(metadata);
  }
}

final class _FailureCase {
  const _FailureCase(this.reason, this.code, this.expected);

  final HouseholdCreationFailureReason reason;
  final ApErrorCode code;
  final Type expected;
}
