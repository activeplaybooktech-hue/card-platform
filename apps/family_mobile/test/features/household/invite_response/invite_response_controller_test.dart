import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/household/family_invitation/domain/family_invitation.dart';
import 'package:family_mobile/features/household/invite_response/application/invite_response_controller.dart';
import 'package:family_mobile/features/household/invite_response/domain/invite_response.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('opening and reviewing acceptance do not send a command', () async {
    final _Gateway gateway = _Gateway();
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final InviteResponseController controller = container.read(
      inviteResponseControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();
    expect(controller.reviewAcceptance(), isTrue);

    expect(gateway.commands, isEmpty);
    expect(
      container.read(inviteResponseControllerProvider).step,
      InviteResponseStep.confirmation,
    );
  });

  test(
    'accept sends the reviewed family with opaque command metadata',
    () async {
      final _Gateway gateway = _Gateway();
      final ProviderContainer container = _container(gateway);
      addTearDown(container.dispose);
      final InviteResponseController controller = container.read(
        inviteResponseControllerProvider.notifier,
      );

      controller.begin(_context);
      await controller.load();
      controller.reviewAcceptance();
      await controller.accept();

      expect(gateway.commands, hasLength(1));
      expect(gateway.commands.single.expectedFamilyId, _familyId);
      expect(gateway.commands.single.decision, InviteResponseDecision.accept);
      expect(
        gateway.commands.single.idempotencyKey.value,
        'fixed-idempotency-key-0009',
      );
    },
  );

  test('decline is explicit and reaches a terminal success', () async {
    final _Gateway gateway = _Gateway();
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final InviteResponseController controller = container.read(
      inviteResponseControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();
    final InviteResponseReceipt? receipt = await controller.decline();

    expect(receipt?.decision, InviteResponseDecision.decline);
    expect(
      container.read(inviteResponseControllerProvider).step,
      InviteResponseStep.success,
    );
  });

  test('retry reuses the exact command after an unconfirmed timeout', () async {
    final _Gateway gateway = _Gateway(
      commandResults: <InviteResponseCommandResult>[
        const InviteResponseCommandFailed(
          reason: InviteResponseFailureReason.timeout,
          failure: ApFailure(
            code: ApErrorCode.timeout,
            message: 'synthetic-timeout',
            retryable: true,
          ),
        ),
      ],
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final InviteResponseController controller = container.read(
      inviteResponseControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();
    controller.reviewAcceptance();
    await controller.accept();
    await controller.retry();

    expect(gateway.commands, hasLength(2));
    expect(
      gateway.commands[1].idempotencyKey.value,
      gateway.commands[0].idempotencyKey.value,
    );
    expect(
      gateway.commands[1].correlationId.value,
      gateway.commands[0].correlationId.value,
    );
  });

  test('terminal invitation preview becomes read only', () async {
    final _Gateway gateway = _Gateway(
      snapshot: InviteResponseSnapshot(
        inviteId: _inviteId,
        familyId: _familyId,
        role: FamilyInviteRole.caregiver,
        childProfileIds: const <String>[],
        state: InviteResponseState.expired,
        expiresAtUtc: DateTime.utc(2027, 7, 20),
        version: 2,
      ),
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final InviteResponseController controller = container.read(
      inviteResponseControllerProvider.notifier,
    );

    controller.begin(_context);
    await controller.load();

    expect(
      container.read(inviteResponseControllerProvider).screenState,
      isA<ApScreenReadOnly<InviteResponseSnapshot>>(),
    );
    expect(controller.reviewAcceptance(), isFalse);
  });
}

const String _inviteId = '74000000-0000-4000-8000-000000000009';
const String _familyId = '76000000-0000-4000-8000-000000000009';
const InviteResponseContext _context = InviteResponseContext(
  inviteId: _inviteId,
  inviteProof: 'purpose-bound-proof-000000000000000009',
);

ProviderContainer _container(_Gateway gateway) => ProviderContainer(
  overrides: [
    inviteResponseGatewayProvider.overrideWithValue(gateway),
    inviteResponseMetadataFactoryProvider.overrideWithValue(
      const _FixedMetadataFactory(),
    ),
  ],
);

final class _FixedMetadataFactory implements HouseholdCommandMetadataFactory {
  const _FixedMetadataFactory();

  @override
  HouseholdCommandMetadata next() => const HouseholdCommandMetadata(
    correlationId: ApCorrelationId('75000000-0000-4000-8000-000000000009'),
    idempotencyKey: ApIdempotencyKey('fixed-idempotency-key-0009'),
  );
}

final class _Gateway implements InviteResponseGateway {
  _Gateway({
    InviteResponseSnapshot? snapshot,
    List<InviteResponseCommandResult>? commandResults,
  }) : snapshot =
           snapshot ??
           InviteResponseSnapshot(
             inviteId: _inviteId,
             familyId: _familyId,
             role: FamilyInviteRole.caregiver,
             childProfileIds: const <String>[
               '71000000-0000-4000-8000-000000000040',
             ],
             state: InviteResponseState.pending,
             expiresAtUtc: DateTime.utc(2027, 7, 20),
             version: 1,
           ),
       commandResults = commandResults ?? <InviteResponseCommandResult>[];

  final InviteResponseSnapshot snapshot;
  final List<InviteResponseCommandResult> commandResults;
  final List<InviteResponseCommandRequest> commands =
      <InviteResponseCommandRequest>[];

  @override
  Future<InviteResponseLoadResult> load(
    InviteResponseLoadRequest request,
  ) async => InviteResponseLoadSucceeded(snapshot);

  @override
  Future<InviteResponseCommandResult> respond(
    InviteResponseCommandRequest request,
  ) async {
    commands.add(request);
    if (commandResults.isNotEmpty) {
      return commandResults.removeAt(0);
    }
    return InviteResponseCommandSucceeded(
      InviteResponseReceipt(
        inviteId: request.context.inviteId,
        familyId: request.expectedFamilyId,
        decision: request.decision,
        version: 2,
        authorizationVersion: request.decision == InviteResponseDecision.accept
            ? 1
            : null,
      ),
    );
  }
}
