import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/domain/child_profile_fields.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/household/parent_home/application/parent_home_controller.dart';
import 'package:family_mobile/features/household/parent_home/domain/parent_home.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('successful projection becomes content', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      <ParentHomeGatewayResult>[ParentHomeGatewaySucceeded(_snapshot)],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);

    final ParentHomeSnapshot? result = await container
        .read(parentHomeControllerProvider.notifier)
        .load();

    expect(result, _snapshot);
    expect(
      container.read(parentHomeControllerProvider),
      isA<ApScreenContent<ParentHomeSnapshot>>(),
    );
    expect(gateway.requests.single.correlationId.value, 'correlation-1');
  });

  test('missing household becomes the explicit empty state', () async {
    final ProviderContainer container = _container(
      _RecordingGateway(const <ParentHomeGatewayResult>[
        ParentHomeGatewayFailed(
          reason: ParentHomeFailureReason.noHousehold,
          failure: ApFailure(
            code: ApErrorCode.validation,
            message: 'synthetic-empty',
          ),
        ),
      ]),
    );
    addTearDown(container.dispose);

    await container.read(parentHomeControllerProvider.notifier).load();

    expect(
      container.read(parentHomeControllerProvider),
      isA<ApScreenEmpty<ParentHomeSnapshot>>(),
    );
  });

  test('offline after success keeps only the cached read-only view', () async {
    final ProviderContainer container = _container(
      _RecordingGateway(<ParentHomeGatewayResult>[
        ParentHomeGatewaySucceeded(_snapshot),
        const ParentHomeGatewayFailed(
          reason: ParentHomeFailureReason.offline,
          failure: ApFailure(
            code: ApErrorCode.offline,
            message: 'synthetic-offline',
            retryable: true,
          ),
        ),
      ]),
    );
    addTearDown(container.dispose);
    final ParentHomeController controller = container.read(
      parentHomeControllerProvider.notifier,
    );

    await controller.load();
    await controller.retry();

    expect(
      container.read(parentHomeControllerProvider),
      isA<ApScreenOfflineWithCache<ParentHomeSnapshot>>(),
    );
  });
}

ProviderContainer _container(ParentHomeGateway gateway) => ProviderContainer(
  overrides: [
    parentHomeGatewayProvider.overrideWithValue(gateway),
    parentHomeCorrelationIdFactoryProvider.overrideWithValue(
      _CorrelationFactory(),
    ),
  ],
);

final class _RecordingGateway implements ParentHomeGateway {
  _RecordingGateway(this.results);

  final List<ParentHomeGatewayResult> results;
  final List<ParentHomeRequest> requests = <ParentHomeRequest>[];
  var _index = 0;

  @override
  Future<ParentHomeGatewayResult> load(ParentHomeRequest request) async {
    requests.add(request);
    return results[_index++];
  }
}

final class _CorrelationFactory implements HouseholdCorrelationIdFactory {
  var _sequence = 0;

  @override
  ApCorrelationId nextCorrelationId() =>
      ApCorrelationId('correlation-${++_sequence}');
}

final ParentHomeSnapshot _snapshot = ParentHomeSnapshot(
  accountId: '73000000-0000-4000-8000-000000000037',
  familyId: '71000000-0000-4000-8000-000000000037',
  familyDisplayName: 'Nhà Mây',
  role: ParentHomeRole.accountOwner,
  memberCount: 2,
  pendingInvitationCount: 1,
  children: const <ParentHomeChildSummary>[
    ParentHomeChildSummary(
      childProfileId: '76000000-0000-4000-8000-000000000010',
      nickname: 'Bé Mây',
      ageBand: ChildAgeBand.fortyEightToFiftyNineMonths,
      languageMode: ChildLanguageMode.vietnamese,
      version: 1,
    ),
  ],
  canInvite: true,
  updatedAtUtc: DateTime.utc(2027, 7, 20, 10, 30),
);
