import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/household/family_member_detail/application/family_member_detail_controller.dart';
import 'package:family_mobile/features/household/family_member_detail/domain/family_member_detail.dart';
import 'package:family_mobile/features/household/family_member_directory/domain/family_member_directory.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('role selection and review are side-effect free', () async {
    final _Gateway gateway = _Gateway();
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final FamilyMemberDetailController controller = container.read(
      familyMemberDetailControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();
    controller.selectRole(FamilyMemberRole.familyAdmin);
    expect(controller.reviewUpdate(), isTrue);

    expect(gateway.updates, isEmpty);
    expect(
      container.read(familyMemberDetailControllerProvider).step,
      FamilyMemberDetailStep.confirmation,
    );
  });

  test('update retains child scope and exact version guard', () async {
    final _Gateway gateway = _Gateway();
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final FamilyMemberDetailController controller = container.read(
      familyMemberDetailControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();
    controller.selectRole(FamilyMemberRole.familyAdmin);
    controller.reviewUpdate();
    await controller.submitUpdate();

    expect(gateway.updates.single.expectedVersion, 3);
    expect(gateway.updates.single.childProfileIds, const <String>[_childId]);
    expect(
      container.read(familyMemberDetailControllerProvider).step,
      FamilyMemberDetailStep.success,
    );
  });

  test('revoke requires destructive confirmation and auth version', () async {
    final _Gateway gateway = _Gateway();
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final FamilyMemberDetailController controller = container.read(
      familyMemberDetailControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();
    expect(controller.reviewRevoke(), isTrue);
    expect(gateway.revokes, isEmpty);
    await controller.confirmRevoke();

    expect(gateway.revokes.single.expectedAuthorizationVersion, 3);
    expect(
      container.read(familyMemberDetailControllerProvider).operation,
      FamilyMemberDetailOperation.revoke,
    );
  });

  test('timeout retry reuses exact update identifiers and payload', () async {
    final _Gateway gateway = _Gateway(
      updateResults: <FamilyMemberDetailUpdateResult>[
        const FamilyMemberDetailUpdateFailed(
          reason: FamilyMemberDetailFailureReason.timeout,
          failure: ApFailure(
            code: ApErrorCode.timeout,
            message: 'synthetic',
            retryable: true,
          ),
        ),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final FamilyMemberDetailController controller = container.read(
      familyMemberDetailControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();
    controller.selectRole(FamilyMemberRole.familyAdmin);
    controller.reviewUpdate();
    await controller.submitUpdate();
    await controller.retry();

    expect(gateway.updates, hasLength(2));
    expect(
      gateway.updates[1].idempotencyKey.value,
      gateway.updates[0].idempotencyKey.value,
    );
    expect(
      gateway.updates[1].correlationId.value,
      gateway.updates[0].correlationId.value,
    );
  });

  test('read-only target exposes no update or revoke affordance', () async {
    final _Gateway gateway = _Gateway(snapshot: _snapshot(canManage: false));
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final FamilyMemberDetailController controller = container.read(
      familyMemberDetailControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();

    expect(
      container.read(familyMemberDetailControllerProvider).screenState,
      isA<ApScreenReadOnly<FamilyMemberDetailSnapshot>>(),
    );
    expect(controller.reviewUpdate(), isFalse);
    expect(controller.reviewRevoke(), isFalse);
  });

  test(
    'recent-auth failure maps to permission-required state source',
    () async {
      final _Gateway gateway = _Gateway(
        updateResults: <FamilyMemberDetailUpdateResult>[
          const FamilyMemberDetailUpdateFailed(
            reason:
                FamilyMemberDetailFailureReason.recentAuthenticationRequired,
            failure: ApFailure(
              code: ApErrorCode.authorization,
              message: 'AUTH_RECENT_LOGIN_REQUIRED',
            ),
          ),
        ],
      );
      final ProviderContainer container = _container(gateway);
      addTearDown(container.dispose);
      final FamilyMemberDetailController controller = container.read(
        familyMemberDetailControllerProvider.notifier,
      );

      controller.begin(_context);
      await controller.load();
      controller.selectRole(FamilyMemberRole.familyAdmin);
      controller.reviewUpdate();
      await controller.submitUpdate();

      final FamilyMemberDetailModel model = container.read(
        familyMemberDetailControllerProvider,
      );
      expect(
        model.screenState,
        isA<ApScreenSessionExpired<FamilyMemberDetailSnapshot>>(),
      );
      expect(
        model.failureReason,
        FamilyMemberDetailFailureReason.recentAuthenticationRequired,
      );
    },
  );
}

const String _familyId = '70000000-0000-4000-8000-000000000038';
const String _memberId = '72000000-0000-4000-8000-000000000038';
const String _childId = '71000000-0000-4000-8000-000000000040';
const FamilyMemberDetailContext _context = FamilyMemberDetailContext(
  familyId: _familyId,
  memberId: _memberId,
  currentAccountId: '73000000-0000-4000-8000-000000000037',
);

FamilyMemberDetailSnapshot _snapshot({bool canManage = true}) =>
    FamilyMemberDetailSnapshot(
      familyId: _familyId,
      memberId: _memberId,
      accountId: '73000000-0000-4000-8000-000000000038',
      role: FamilyMemberRole.caregiver,
      childProfileIds: const <String>[_childId],
      version: 3,
      authorizationVersion: 3,
      canManage: canManage,
      isCurrentAccount: false,
      displayName: 'Mai An',
    );

ProviderContainer _container(_Gateway gateway) => ProviderContainer(
  overrides: [
    familyMemberDetailGatewayProvider.overrideWithValue(gateway),
    familyMemberDetailMetadataFactoryProvider.overrideWithValue(
      const _FixedMetadataFactory(),
    ),
  ],
);

final class _FixedMetadataFactory implements HouseholdCommandMetadataFactory {
  const _FixedMetadataFactory();

  @override
  HouseholdCommandMetadata next() => const HouseholdCommandMetadata(
    correlationId: ApCorrelationId('75000000-0000-4000-8000-000000000039'),
    idempotencyKey: ApIdempotencyKey('fixed-idempotency-key-0039'),
  );
}

final class _Gateway implements FamilyMemberDetailGateway {
  _Gateway({
    FamilyMemberDetailSnapshot? snapshot,
    List<FamilyMemberDetailUpdateResult>? updateResults,
  }) : snapshot = snapshot ?? _snapshot(),
       updateResults = updateResults ?? <FamilyMemberDetailUpdateResult>[];

  final FamilyMemberDetailSnapshot snapshot;
  final List<FamilyMemberDetailUpdateResult> updateResults;
  final List<FamilyMemberDetailUpdateRequest> updates =
      <FamilyMemberDetailUpdateRequest>[];
  final List<FamilyMemberDetailRevokeRequest> revokes =
      <FamilyMemberDetailRevokeRequest>[];

  @override
  Future<FamilyMemberDetailLoadResult> load(
    FamilyMemberDetailLoadRequest request,
  ) async => FamilyMemberDetailLoadSucceeded(snapshot);

  @override
  Future<FamilyMemberDetailUpdateResult> update(
    FamilyMemberDetailUpdateRequest request,
  ) async {
    updates.add(request);
    if (updateResults.isNotEmpty) {
      return updateResults.removeAt(0);
    }
    return FamilyMemberDetailUpdateSucceeded(
      snapshot.copyWith(
        role: request.role,
        childProfileIds: request.childProfileIds,
        version: request.expectedVersion + 1,
        authorizationVersion: request.expectedVersion + 1,
      ),
    );
  }

  @override
  Future<FamilyMemberDetailRevokeResult> revoke(
    FamilyMemberDetailRevokeRequest request,
  ) async {
    revokes.add(request);
    return FamilyMemberDetailRevokeSucceeded(
      FamilyMemberDetailRevokeReceipt(
        memberId: request.context.memberId,
        version: 4,
        authorizationVersion: request.expectedAuthorizationVersion + 1,
      ),
    );
  }
}
