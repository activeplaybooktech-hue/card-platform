import 'dart:async';

import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/child_profile_creation/application/child_profile_creation_controller.dart';
import 'package:family_mobile/features/household/child_profile_creation/domain/child_profile_creation.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('opening and reviewing are side-effect free', () {
    final _RecordingGateway gateway = _RecordingGateway();
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final ChildProfileCreationController controller = container.read(
      childProfileCreationControllerProvider.notifier,
    );

    controller.begin(_context);
    controller.updateAgeBand(ChildAgeBand.thirtySixToFortySevenMonths);
    controller.updateLanguageMode(ChildLanguageMode.vietnamese);
    controller.review();

    expect(gateway.requests, isEmpty);
    expect(
      container.read(childProfileCreationControllerProvider).step,
      ChildProfileCreationStep.confirmation,
    );
  });

  test('requires age and language but keeps nickname optional', () {
    final _RecordingGateway gateway = _RecordingGateway();
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final ChildProfileCreationController controller = container.read(
      childProfileCreationControllerProvider.notifier,
    )..begin(_context);

    controller.review();
    ChildProfileCreationModel model = container.read(
      childProfileCreationControllerProvider,
    );
    expect(model.fieldIssues, {
      ChildProfileFieldIssue.ageRequired,
      ChildProfileFieldIssue.languageRequired,
    });
    expect(
      model.screenState,
      isA<ApScreenRecoverableError<ChildProfileCreationReceipt>>(),
    );

    controller.updateAgeBand(ChildAgeBand.thirtySixToFortySevenMonths);
    controller.updateLanguageMode(ChildLanguageMode.vietnamese);
    controller.review();
    model = container.read(childProfileCreationControllerProvider);
    expect(model.step, ChildProfileCreationStep.confirmation);
    expect(model.draft.nickname, isEmpty);
  });

  test(
    'enforces the released nickname length and normalizes whitespace',
    () async {
      final _RecordingGateway gateway = _RecordingGateway();
      final ProviderContainer container = _container(gateway);
      addTearDown(container.dispose);
      final ChildProfileCreationController controller = container.read(
        childProfileCreationControllerProvider.notifier,
      )..begin(_context);

      controller.updateNickname(List<String>.filled(81, 'a').join());
      expect(
        container.read(childProfileCreationControllerProvider).fieldIssues,
        contains(ChildProfileFieldIssue.nicknameTooLong),
      );
      controller.updateNickname('  Mây  ');
      controller.updateAgeBand(ChildAgeBand.thirtySixToFortySevenMonths);
      controller.updateLanguageMode(ChildLanguageMode.vietnamese);
      controller.review();
      await controller.submit();

      expect(gateway.requests.single.nickname, 'Mây');
      expect(gateway.requests.single.familyId, _context.familyId);
      expect(
        gateway.requests.single.ageBand,
        ChildAgeBand.thirtySixToFortySevenMonths,
      );
      expect(
        gateway.requests.single.languageMode,
        ChildLanguageMode.vietnamese,
      );
    },
  );

  test('locks duplicate submit while the command is unresolved', () async {
    final Completer<ChildProfileCreationGatewayResult> pending =
        Completer<ChildProfileCreationGatewayResult>();
    final _RecordingGateway gateway = _RecordingGateway(pending: pending);
    final ProviderContainer container = _readyContainer(gateway);
    addTearDown(container.dispose);
    final ChildProfileCreationController controller = container.read(
      childProfileCreationControllerProvider.notifier,
    );

    final Future<ChildProfileCreationReceipt?> first = controller.submit();
    final ChildProfileCreationReceipt? second = await controller.submit();

    expect(second, isNull);
    expect(gateway.requests, hasLength(1));
    pending.complete(const ChildProfileCreationGatewaySucceeded(_receipt));
    await first;
  });

  test('same-intent retry reuses idempotency and correlation IDs', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      results: <ChildProfileCreationGatewayResult>[
        const ChildProfileCreationGatewayFailed(
          reason: ChildProfileCreationFailureReason.timeout,
          failure: ApFailure(
            code: ApErrorCode.timeout,
            message: 'synthetic-timeout',
            retryable: true,
          ),
        ),
        const ChildProfileCreationGatewaySucceeded(_receipt),
      ],
    );
    final ProviderContainer container = _readyContainer(gateway);
    addTearDown(container.dispose);
    final ChildProfileCreationController controller = container.read(
      childProfileCreationControllerProvider.notifier,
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

  test('idempotency conflict cannot be retried automatically', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      results: const <ChildProfileCreationGatewayResult>[
        ChildProfileCreationGatewayFailed(
          reason: ChildProfileCreationFailureReason.idempotencyConflict,
          failure: ApFailure(code: ApErrorCode.conflict, message: 'conflict'),
        ),
      ],
    );
    final ProviderContainer container = _readyContainer(gateway);
    addTearDown(container.dispose);
    final ChildProfileCreationController controller = container.read(
      childProfileCreationControllerProvider.notifier,
    );

    await controller.submit();
    await controller.retry();

    expect(gateway.requests, hasLength(1));
  });

  test('begin invalidates stale completion and clears the draft', () async {
    final Completer<ChildProfileCreationGatewayResult> pending =
        Completer<ChildProfileCreationGatewayResult>();
    final _RecordingGateway gateway = _RecordingGateway(pending: pending);
    final ProviderContainer container = _readyContainer(gateway);
    addTearDown(container.dispose);
    final ChildProfileCreationController controller = container.read(
      childProfileCreationControllerProvider.notifier,
    );

    final Future<ChildProfileCreationReceipt?> first = controller.submit();
    controller.begin(_context);
    pending.complete(const ChildProfileCreationGatewaySucceeded(_receipt));

    expect(await first, isNull);
    final ChildProfileCreationModel model = container.read(
      childProfileCreationControllerProvider,
    );
    expect(model.draft.nickname, isEmpty);
    expect(model.step, ChildProfileCreationStep.edit);
  });

  for (final _FailureCase candidate in <_FailureCase>[
    const _FailureCase(
      ChildProfileCreationFailureReason.minimumData,
      ApErrorCode.validation,
      ApScreenRecoverableError<ChildProfileCreationReceipt>,
    ),
    const _FailureCase(
      ChildProfileCreationFailureReason.timeout,
      ApErrorCode.timeout,
      ApScreenRecoverableError<ChildProfileCreationReceipt>,
    ),
    const _FailureCase(
      ChildProfileCreationFailureReason.auditFailed,
      ApErrorCode.unavailable,
      ApScreenBlockingError<ChildProfileCreationReceipt>,
    ),
    const _FailureCase(
      ChildProfileCreationFailureReason.offline,
      ApErrorCode.offline,
      ApScreenOfflineWithoutCache<ChildProfileCreationReceipt>,
    ),
    const _FailureCase(
      ChildProfileCreationFailureReason.accessDenied,
      ApErrorCode.authorization,
      ApScreenPermissionDenied<ChildProfileCreationReceipt>,
    ),
    const _FailureCase(
      ChildProfileCreationFailureReason.sessionExpired,
      ApErrorCode.authorization,
      ApScreenSessionExpired<ChildProfileCreationReceipt>,
    ),
  ]) {
    test('maps ${candidate.reason.name} to ${candidate.expected}', () async {
      final _RecordingGateway gateway = _RecordingGateway(
        results: <ChildProfileCreationGatewayResult>[
          ChildProfileCreationGatewayFailed(
            reason: candidate.reason,
            failure: ApFailure(
              code: candidate.code,
              message: 'synthetic',
              retryable:
                  candidate.reason == ChildProfileCreationFailureReason.timeout,
            ),
          ),
        ],
      );
      final ProviderContainer container = _readyContainer(gateway);
      addTearDown(container.dispose);

      await container
          .read(childProfileCreationControllerProvider.notifier)
          .submit();

      final ChildProfileCreationModel model = container.read(
        childProfileCreationControllerProvider,
      );
      expect(model.screenState.runtimeType, candidate.expected);
      expect(model.failureReason, candidate.reason);
    });
  }

  test(
    'telemetry excludes family ID, profile ID, nickname and selections',
    () async {
      final _RecordingBreadcrumbs telemetry = _RecordingBreadcrumbs();
      final _RecordingGateway gateway = _RecordingGateway();
      final ProviderContainer container = _readyContainer(
        gateway,
        telemetry: telemetry,
        nickname: 'Mây riêng',
      );
      addTearDown(container.dispose);

      await container
          .read(childProfileCreationControllerProvider.notifier)
          .submit();

      final String evidence = telemetry.metadata.toString();
      expect(evidence, isNot(contains(_context.familyId)));
      expect(evidence, isNot(contains(_receipt.childProfileId)));
      expect(evidence, isNot(contains('Mây riêng')));
      expect(evidence, isNot(contains('36_47_MONTHS')));
      expect(evidence, isNot(contains('"VI"')));
      expect(telemetry.operations, <String>[
        'child_profile.create.started',
        'child_profile.create.finished',
      ]);
    },
  );
}

const ChildProfileCreationContext _context = ChildProfileCreationContext(
  familyId: '70000000-0000-4000-8000-000000000010',
);

const ChildProfileCreationReceipt _receipt = ChildProfileCreationReceipt(
  childProfileId: '71000000-0000-4000-8000-000000000010',
  familyId: '70000000-0000-4000-8000-000000000010',
  nickname: 'Mây',
  ageBand: ChildAgeBand.thirtySixToFortySevenMonths,
  languageMode: ChildLanguageMode.vietnamese,
  version: 1,
);

ProviderContainer _readyContainer(
  ChildProfileCreationGateway gateway, {
  BreadcrumbRecorder telemetry = const NoOpBreadcrumbRecorder(),
  String nickname = 'Mây',
}) {
  final ProviderContainer container = _container(gateway, telemetry: telemetry);
  final ChildProfileCreationController controller = container.read(
    childProfileCreationControllerProvider.notifier,
  );
  controller.begin(_context);
  controller.updateNickname(nickname);
  controller.updateAgeBand(ChildAgeBand.thirtySixToFortySevenMonths);
  controller.updateLanguageMode(ChildLanguageMode.vietnamese);
  controller.review();
  return container;
}

ProviderContainer _container(
  ChildProfileCreationGateway gateway, {
  BreadcrumbRecorder telemetry = const NoOpBreadcrumbRecorder(),
}) => ProviderContainer(
  overrides: [
    childProfileCreationGatewayProvider.overrideWithValue(gateway),
    childProfileCreationMetadataFactoryProvider.overrideWithValue(
      const _FixedMetadataFactory(),
    ),
    childProfileCreationTelemetryProvider.overrideWithValue(telemetry),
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

final class _RecordingGateway implements ChildProfileCreationGateway {
  _RecordingGateway({
    this.results = const <ChildProfileCreationGatewayResult>[],
    this.pending,
  });

  final List<ChildProfileCreationGatewayResult> results;
  final Completer<ChildProfileCreationGatewayResult>? pending;
  final List<ChildProfileCreationRequest> requests =
      <ChildProfileCreationRequest>[];
  var _index = 0;

  @override
  Future<ChildProfileCreationGatewayResult> create(
    ChildProfileCreationRequest request,
  ) async {
    requests.add(request);
    if (pending case final Completer<ChildProfileCreationGatewayResult> value) {
      return value.future;
    }
    if (_index < results.length) {
      return results[_index++];
    }
    return const ChildProfileCreationGatewaySucceeded(_receipt);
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

  final ChildProfileCreationFailureReason reason;
  final ApErrorCode code;
  final Type expected;
}
