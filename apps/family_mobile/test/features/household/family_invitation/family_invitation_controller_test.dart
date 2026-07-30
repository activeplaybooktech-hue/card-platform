import 'dart:async';

import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/household/family_invitation/application/family_invitation_controller.dart';
import 'package:family_mobile/features/household/family_invitation/domain/family_invitation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('opening and reviewing F-038 are side-effect free', () {
    final _RecordingGateway gateway = _RecordingGateway();
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final FamilyInvitationController controller = container.read(
      familyInvitationControllerProvider.notifier,
    );

    controller.begin(_context());
    expect(controller.review(), isTrue);

    expect(gateway.requests, isEmpty);
    expect(
      container.read(familyInvitationControllerProvider).step,
      FamilyInvitationStep.confirmation,
    );
  });

  test('submit normalizes recipient and sends the reviewed scope', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      results: <FamilyInvitationGatewayResult>[
        FamilyInvitationGatewaySucceeded(_receipt()),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final FamilyInvitationController controller = container.read(
      familyInvitationControllerProvider.notifier,
    );

    controller.begin(_context());
    controller.updateRecipient('  Minh@Example.Test  ');
    expect(controller.review(), isTrue);
    await controller.submit();

    expect(gateway.requests, hasLength(1));
    expect(gateway.requests.single.recipient, 'minh@example.test');
    expect(gateway.requests.single.role, FamilyInviteRole.caregiver);
    expect(gateway.requests.single.childProfileIds, <String>[_childId]);
    expect(gateway.requests.single.correlationId.value, 'correlation-test');
    expect(gateway.requests.single.idempotencyKey.value, 'idempotency-test');
  });

  test('invalid email stays editable and does not call the gateway', () {
    final _RecordingGateway gateway = _RecordingGateway();
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final FamilyInvitationController controller = container.read(
      familyInvitationControllerProvider.notifier,
    );

    controller.begin(_context());
    controller.updateRecipient('not-an-email');

    expect(controller.review(), isFalse);
    expect(
      container.read(familyInvitationControllerProvider).fieldIssue,
      FamilyInvitationFieldIssue.recipientInvalid,
    );
    expect(gateway.requests, isEmpty);
  });

  test('family admin clears child scope before review', () {
    final ProviderContainer container = _container(_RecordingGateway());
    addTearDown(container.dispose);
    final FamilyInvitationController controller = container.read(
      familyInvitationControllerProvider.notifier,
    );

    controller.begin(_context());
    controller.updateRole(FamilyInviteRole.familyAdmin);

    expect(
      container.read(familyInvitationControllerProvider).draft?.childProfileIds,
      isEmpty,
    );
  });

  test('retry reuses exact command identifiers and payload', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      results: <FamilyInvitationGatewayResult>[
        const FamilyInvitationGatewayFailed(
          reason: FamilyInvitationFailureReason.timeout,
          failure: ApFailure(
            code: ApErrorCode.timeout,
            message: 'synthetic-timeout',
            retryable: true,
          ),
        ),
        FamilyInvitationGatewaySucceeded(_receipt()),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final FamilyInvitationController controller = container.read(
      familyInvitationControllerProvider.notifier,
    );

    controller.begin(_context());
    controller.review();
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
    expect(gateway.requests[1].recipient, gateway.requests[0].recipient);
  });

  test('editing invalidates an unresolved result', () async {
    final Completer<FamilyInvitationGatewayResult> pending =
        Completer<FamilyInvitationGatewayResult>();
    final _RecordingGateway gateway = _RecordingGateway(pending: pending);
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final FamilyInvitationController controller = container.read(
      familyInvitationControllerProvider.notifier,
    );

    controller.begin(_context());
    controller.review();
    final Future<FamilyInvitationReceipt?> first = controller.submit();
    controller.begin(_context());
    pending.complete(FamilyInvitationGatewaySucceeded(_receipt()));

    expect(await first, isNull);
    expect(
      container.read(familyInvitationControllerProvider).screenState,
      isA<ApScreenInitial<FamilyInvitationReceipt>>(),
    );
  });

  for (final _FailureCase candidate in <_FailureCase>[
    const _FailureCase(
      FamilyInvitationFailureReason.offline,
      ApScreenOfflineWithoutCache<FamilyInvitationReceipt>,
    ),
    const _FailureCase(
      FamilyInvitationFailureReason.accessDenied,
      ApScreenPermissionDenied<FamilyInvitationReceipt>,
    ),
    const _FailureCase(
      FamilyInvitationFailureReason.recentAuthenticationRequired,
      ApScreenSessionExpired<FamilyInvitationReceipt>,
    ),
    const _FailureCase(
      FamilyInvitationFailureReason.memberLimit,
      ApScreenBlockingError<FamilyInvitationReceipt>,
    ),
    const _FailureCase(
      FamilyInvitationFailureReason.rateLimited,
      ApScreenBlockingError<FamilyInvitationReceipt>,
    ),
    const _FailureCase(
      FamilyInvitationFailureReason.duplicateUnconfirmed,
      ApScreenRecoverableError<FamilyInvitationReceipt>,
    ),
  ]) {
    test('maps ${candidate.reason.name} to ${candidate.expected}', () async {
      final _RecordingGateway gateway = _RecordingGateway(
        results: <FamilyInvitationGatewayResult>[
          FamilyInvitationGatewayFailed(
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
      final FamilyInvitationController controller = container.read(
        familyInvitationControllerProvider.notifier,
      );

      controller.begin(_context());
      controller.review();
      await controller.submit();

      expect(
        container
            .read(familyInvitationControllerProvider)
            .screenState
            .runtimeType,
        candidate.expected,
      );
    });
  }

  test('telemetry excludes recipient, family, child, and invite IDs', () async {
    final _RecordingBreadcrumbs telemetry = _RecordingBreadcrumbs();
    final _RecordingGateway gateway = _RecordingGateway(
      results: <FamilyInvitationGatewayResult>[
        FamilyInvitationGatewaySucceeded(_receipt()),
      ],
    );
    final ProviderContainer container = _container(
      gateway,
      telemetry: telemetry,
    );
    addTearDown(container.dispose);
    final FamilyInvitationController controller = container.read(
      familyInvitationControllerProvider.notifier,
    );

    controller.begin(_context());
    controller.review();
    await controller.submit();

    final String evidence = telemetry.metadata.toString();
    expect(evidence, isNot(contains('minh@example.test')));
    expect(evidence, isNot(contains(_familyId)));
    expect(evidence, isNot(contains(_childId)));
    expect(evidence, isNot(contains(_inviteId)));
  });
}

const String _familyId = '70000000-0000-4000-8000-000000000038';
const String _childId = '71000000-0000-4000-8000-000000000038';
const String _inviteId = '70000000-0000-4000-8000-000000000039';

FamilyInvitationContext _context() => FamilyInvitationContext(
  familyId: _familyId,
  initialRecipient: 'minh@example.test',
  initialRole: FamilyInviteRole.caregiver,
  childOptions: const <FamilyInviteChildOption>[
    FamilyInviteChildOption(id: _childId, label: 'Bé Mây'),
  ],
  initialChildProfileIds: const <String>{_childId},
  expiresInHours: 24,
  previewExpiresAtUtc: DateTime.utc(2027, 7, 20, 13),
);

FamilyInvitationReceipt _receipt() => FamilyInvitationReceipt(
  inviteId: _inviteId,
  familyId: _familyId,
  role: FamilyInviteRole.caregiver,
  childProfileIds: const <String>[_childId],
  expiresAtUtc: DateTime.utc(2027, 7, 20, 13),
  version: 1,
);

ProviderContainer _container(
  FamilyInvitationGateway gateway, {
  BreadcrumbRecorder telemetry = const NoOpBreadcrumbRecorder(),
}) => ProviderContainer(
  overrides: [
    familyInvitationGatewayProvider.overrideWithValue(gateway),
    familyInvitationCommandMetadataFactoryProvider.overrideWithValue(
      const _FixedMetadataFactory(),
    ),
    familyInvitationTelemetryProvider.overrideWithValue(telemetry),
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

final class _RecordingGateway implements FamilyInvitationGateway {
  _RecordingGateway({
    this.results = const <FamilyInvitationGatewayResult>[],
    this.pending,
  });

  final List<FamilyInvitationGatewayResult> results;
  final Completer<FamilyInvitationGatewayResult>? pending;
  final List<FamilyInvitationRequest> requests = <FamilyInvitationRequest>[];
  var _index = 0;

  @override
  Future<FamilyInvitationGatewayResult> create(
    FamilyInvitationRequest request,
  ) async {
    requests.add(request);
    if (pending case final Completer<FamilyInvitationGatewayResult> value) {
      return value.future;
    }
    if (_index < results.length) {
      return results[_index++];
    }
    return FamilyInvitationGatewaySucceeded(_receipt());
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

  final FamilyInvitationFailureReason reason;
  final Type expected;
}
