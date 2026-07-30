import 'dart:async';

import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/household/family_member_directory/application/family_member_directory_controller.dart';
import 'package:family_mobile/features/household/family_member_directory/domain/family_member_directory.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'complete managed projection loads content with a new correlation',
    () async {
      final _RecordingGateway gateway = _RecordingGateway(
        results: <FamilyMemberDirectoryGatewayResult>[
          FamilyMemberDirectoryGatewaySucceeded(_snapshot()),
        ],
      );
      final ProviderContainer container = _container(gateway);
      addTearDown(container.dispose);
      final FamilyMemberDirectoryController controller = container.read(
        familyMemberDirectoryControllerProvider.notifier,
      );

      controller.begin(_context);
      final FamilyMemberDirectorySnapshot? result = await controller.load();

      expect(result, isNotNull);
      expect(gateway.requests, hasLength(1));
      expect(gateway.requests.single.familyId, _familyId);
      expect(gateway.requests.single.currentAccountId, _accountId);
      expect(gateway.requests.single.correlationId.value, 'correlation-1');
      expect(
        container.read(familyMemberDirectoryControllerProvider).screenState,
        isA<ApScreenContent<FamilyMemberDirectorySnapshot>>(),
      );
    },
  );

  test('released members-only response is blocked, never rendered', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      results: <FamilyMemberDirectoryGatewayResult>[
        FamilyMemberDirectoryGatewaySucceeded(
          _snapshot(
            completeness: FamilyMemberDirectoryCompleteness.membersOnly,
          ),
        ),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final FamilyMemberDirectoryController controller = container.read(
      familyMemberDirectoryControllerProvider.notifier,
    );

    controller.begin(_context);
    expect(await controller.load(), isNull);

    final FamilyMemberDirectoryModel model = container.read(
      familyMemberDirectoryControllerProvider,
    );
    expect(
      model.screenState,
      isA<ApScreenBlockingError<FamilyMemberDirectorySnapshot>>(),
    );
    expect(
      model.failureReason,
      FamilyMemberDirectoryFailureReason.incompleteProjection,
    );
    expect(model.lastKnown, isNull);
  });

  test('missing user-facing names is blocked', () async {
    final ProviderContainer container = _container(
      _RecordingGateway(
        results: <FamilyMemberDirectoryGatewayResult>[
          FamilyMemberDirectoryGatewaySucceeded(
            _snapshot(
              members: <FamilyMemberSummary>[_member(displayName: null)],
            ),
          ),
        ],
      ),
    );
    addTearDown(container.dispose);
    final FamilyMemberDirectoryController controller = container.read(
      familyMemberDirectoryControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();

    expect(
      container.read(familyMemberDirectoryControllerProvider).screenState,
      isA<ApScreenBlockingError<FamilyMemberDirectorySnapshot>>(),
    );
  });

  test('self-only projection maps to read-only', () async {
    final ProviderContainer container = _container(
      _RecordingGateway(
        results: <FamilyMemberDirectoryGatewayResult>[
          FamilyMemberDirectoryGatewaySucceeded(
            _snapshot(
              members: <FamilyMemberSummary>[_member()],
              pendingInvitations: const <PendingFamilyInvitationSummary>[],
              canInvite: false,
              selfOnly: true,
            ),
          ),
        ],
      ),
    );
    addTearDown(container.dispose);
    final FamilyMemberDirectoryController controller = container.read(
      familyMemberDirectoryControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();

    expect(
      container.read(familyMemberDirectoryControllerProvider).screenState,
      isA<ApScreenReadOnly<FamilyMemberDirectorySnapshot>>(),
    );
  });

  test('offline after a good load keeps a read-only cached snapshot', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      results: <FamilyMemberDirectoryGatewayResult>[
        FamilyMemberDirectoryGatewaySucceeded(_snapshot()),
        const FamilyMemberDirectoryGatewayFailed(
          reason: FamilyMemberDirectoryFailureReason.offline,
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
    final FamilyMemberDirectoryController controller = container.read(
      familyMemberDirectoryControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();
    await controller.retry();

    final FamilyMemberDirectoryModel model = container.read(
      familyMemberDirectoryControllerProvider,
    );
    expect(
      model.screenState,
      isA<ApScreenOfflineWithCache<FamilyMemberDirectorySnapshot>>(),
    );
    expect(model.lastKnown, isNotNull);
    expect(gateway.requests[0].correlationId.value, 'correlation-1');
    expect(gateway.requests[1].correlationId.value, 'correlation-2');
  });

  test('an obsolete completion cannot replace a newly opened family', () async {
    final Completer<FamilyMemberDirectoryGatewayResult> pending =
        Completer<FamilyMemberDirectoryGatewayResult>();
    final _RecordingGateway gateway = _RecordingGateway(pending: pending);
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final FamilyMemberDirectoryController controller = container.read(
      familyMemberDirectoryControllerProvider.notifier,
    );

    controller.begin(_context);
    final Future<FamilyMemberDirectorySnapshot?> first = controller.load();
    controller.begin(
      const FamilyMemberDirectoryContext(
        familyId: _otherFamilyId,
        currentAccountId: _accountId,
      ),
    );
    pending.complete(FamilyMemberDirectoryGatewaySucceeded(_snapshot()));

    expect(await first, isNull);
    final FamilyMemberDirectoryModel model = container.read(
      familyMemberDirectoryControllerProvider,
    );
    expect(model.context?.familyId, _otherFamilyId);
    expect(
      model.screenState,
      isA<ApScreenInitial<FamilyMemberDirectorySnapshot>>(),
    );
  });

  test(
    'telemetry excludes household, account, member, and invite IDs',
    () async {
      final _RecordingBreadcrumbs telemetry = _RecordingBreadcrumbs();
      final ProviderContainer container = _container(
        _RecordingGateway(
          results: <FamilyMemberDirectoryGatewayResult>[
            FamilyMemberDirectoryGatewaySucceeded(_snapshot()),
          ],
        ),
        telemetry: telemetry,
      );
      addTearDown(container.dispose);
      final FamilyMemberDirectoryController controller = container.read(
        familyMemberDirectoryControllerProvider.notifier,
      );

      controller.begin(_context);
      await controller.load();

      final String evidence = telemetry.metadata.toString();
      expect(evidence, isNot(contains(_familyId)));
      expect(evidence, isNot(contains(_accountId)));
      expect(evidence, isNot(contains(_memberId)));
      expect(evidence, isNot(contains(_inviteId)));
    },
  );
}

const String _familyId = '70000000-0000-4000-8000-000000000037';
const String _otherFamilyId = '70000000-0000-4000-8000-000000000099';
const String _accountId = '72000000-0000-4000-8000-000000000037';
const String _memberId = '71000000-0000-4000-8000-000000000037';
const String _inviteId = '74000000-0000-4000-8000-000000000037';
const FamilyMemberDirectoryContext _context = FamilyMemberDirectoryContext(
  familyId: _familyId,
  currentAccountId: _accountId,
);

FamilyMemberSummary _member({String? displayName = 'Bạn'}) =>
    FamilyMemberSummary(
      memberId: _memberId,
      accountId: _accountId,
      role: FamilyMemberRole.accountOwner,
      version: 2,
      authorizationVersion: 2,
      isCurrentAccount: true,
      displayName: displayName,
    );

FamilyMemberDirectorySnapshot _snapshot({
  List<FamilyMemberSummary>? members,
  List<PendingFamilyInvitationSummary>? pendingInvitations,
  bool canInvite = true,
  bool selfOnly = false,
  FamilyMemberDirectoryCompleteness completeness =
      FamilyMemberDirectoryCompleteness.complete,
}) => FamilyMemberDirectorySnapshot(
  familyId: _familyId,
  members:
      members ??
      <FamilyMemberSummary>[
        _member(),
        const FamilyMemberSummary(
          memberId: '71000000-0000-4000-8000-000000000038',
          accountId: '72000000-0000-4000-8000-000000000038',
          role: FamilyMemberRole.familyAdmin,
          version: 1,
          authorizationVersion: 1,
          isCurrentAccount: false,
          displayName: 'Mai An',
        ),
      ],
  pendingInvitations:
      pendingInvitations ??
      <PendingFamilyInvitationSummary>[
        PendingFamilyInvitationSummary(
          inviteId: _inviteId,
          maskedRecipient: 'min***@example.test',
          role: FamilyMemberRole.caregiver,
          expiresAtUtc: DateTime.utc(2027, 7, 20, 13),
          version: 1,
        ),
      ],
  updatedAtUtc: DateTime.utc(2027, 7, 20, 10, 30),
  canInvite: canInvite,
  selfOnly: selfOnly,
  completeness: completeness,
);

ProviderContainer _container(
  FamilyMemberDirectoryGateway gateway, {
  BreadcrumbRecorder telemetry = const NoOpBreadcrumbRecorder(),
}) => ProviderContainer(
  overrides: [
    familyMemberDirectoryGatewayProvider.overrideWithValue(gateway),
    familyMemberDirectoryCorrelationIdFactoryProvider.overrideWithValue(
      _FixedCorrelationFactory(),
    ),
    familyMemberDirectoryTelemetryProvider.overrideWithValue(telemetry),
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

final class _RecordingGateway implements FamilyMemberDirectoryGateway {
  _RecordingGateway({
    this.results = const <FamilyMemberDirectoryGatewayResult>[],
    this.pending,
  });

  final List<FamilyMemberDirectoryGatewayResult> results;
  final Completer<FamilyMemberDirectoryGatewayResult>? pending;
  final List<FamilyMemberDirectoryRequest> requests =
      <FamilyMemberDirectoryRequest>[];
  var _index = 0;

  @override
  Future<FamilyMemberDirectoryGatewayResult> load(
    FamilyMemberDirectoryRequest request,
  ) async {
    requests.add(request);
    if (pending
        case final Completer<FamilyMemberDirectoryGatewayResult> value) {
      return value.future;
    }
    if (_index < results.length) {
      return results[_index++];
    }
    return FamilyMemberDirectoryGatewaySucceeded(_snapshot());
  }
}

final class _RecordingBreadcrumbs implements BreadcrumbRecorder {
  final List<Map<String, Object?>> metadata = <Map<String, Object?>>[];

  @override
  void record(String operation, Map<String, Object?> metadata) {
    this.metadata.add(metadata);
  }
}
