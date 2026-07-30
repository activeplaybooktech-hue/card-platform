import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/identity/shared_device_mode/application/shared_device_mode_controller.dart';
import 'package:family_mobile/features/identity/shared_device_mode/domain/shared_device_mode.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'confirmation is side-effect-free and submit carries metadata',
    () async {
      final _RecordingGateway gateway = _RecordingGateway(snapshot: null);
      final ProviderContainer container = _container(gateway);
      addTearDown(container.dispose);
      final SharedDeviceModeController controller = container.read(
        sharedDeviceModeControllerProvider.notifier,
      );

      controller.begin(syntheticSharedDeviceModeContext);
      await controller.load();
      controller.reviewEnable();

      expect(gateway.commands, isEmpty);
      expect(
        container.read(sharedDeviceModeControllerProvider).step,
        SharedDeviceModeStep.confirmation,
      );

      await controller.confirm();
      final SharedDeviceModeCommandRequest request = gateway.commands.single;
      expect(request.transition, SharedDeviceModeTransition.enable);
      expect(request.expectedVersion, isNull);
      expect(request.correlationId.value, 'command-correlation-1');
      expect(request.idempotencyKey.value, 'mobile-command-1');
    },
  );

  test('disable is gated by a purpose-bound recent authentication', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      snapshot: syntheticSharedDeviceModeSnapshot,
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final SharedDeviceModeController controller = container.read(
      sharedDeviceModeControllerProvider.notifier,
    );

    controller.begin(syntheticSharedDeviceModeContext);
    await controller.load();
    final bool ready = controller.reviewDisable();

    expect(ready, isFalse);
    expect(gateway.commands, isEmpty);
    expect(
      container.read(sharedDeviceModeControllerProvider).screenState,
      isA<ApScreenPermissionRequired<SharedDeviceModeSnapshot>>(),
    );
  });

  test('retry reuses the exact command identity after timeout', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      snapshot: syntheticSharedDeviceModeSnapshot,
      failFirstCommand: true,
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final SharedDeviceModeController controller = container.read(
      sharedDeviceModeControllerProvider.notifier,
    );

    controller.begin(syntheticSharedDeviceModeContext);
    await controller.load();
    await controller.enterParentMode();
    await controller.retry();

    expect(gateway.commands, hasLength(2));
    expect(
      gateway.commands[1].idempotencyKey,
      gateway.commands[0].idempotencyKey,
    );
    expect(
      gateway.commands[1].correlationId,
      gateway.commands[0].correlationId,
    );
    expect(gateway.commands[1].expectedVersion, 3);
  });

  test('safe exit locks locally even when server cannot be reached', () async {
    final SharedDeviceModeSnapshot parentMode =
        syntheticSharedDeviceModeSnapshot.copyWith(
          state: SharedDeviceModeState.parentMode,
          parentModeExpiresAtUtc: DateTime.now().toUtc().add(
            const Duration(minutes: 5),
          ),
        );
    final _RecordingGateway gateway = _RecordingGateway(
      snapshot: parentMode,
      alwaysOffline: true,
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final SharedDeviceModeController controller = container.read(
      sharedDeviceModeControllerProvider.notifier,
    );

    controller.begin(syntheticSharedDeviceModeContext);
    await controller.load();
    await controller.safeExitParentMode();

    final SharedDeviceModeModel model = container.read(
      sharedDeviceModeControllerProvider,
    );
    expect(model.lastKnown?.state, SharedDeviceModeState.adultReady);
    expect(model.lastKnown?.localSafeExitOnly, isTrue);
    expect(
      model.screenState,
      isA<ApScreenOfflineWithCache<SharedDeviceModeSnapshot>>(),
    );
  });
}

ProviderContainer _container(SharedDeviceModeGateway gateway) =>
    ProviderContainer(
      overrides: [
        sharedDeviceModeGatewayProvider.overrideWithValue(gateway),
        sharedDeviceModeCommandMetadataFactoryProvider.overrideWithValue(
          const _MetadataFactory(),
        ),
        sharedDeviceModeCorrelationIdFactoryProvider.overrideWithValue(
          const _CorrelationFactory(),
        ),
      ],
    );

final class _RecordingGateway implements SharedDeviceModeGateway {
  _RecordingGateway({
    required this.snapshot,
    this.failFirstCommand = false,
    this.alwaysOffline = false,
  });

  SharedDeviceModeSnapshot? snapshot;
  final bool failFirstCommand;
  final bool alwaysOffline;
  final List<SharedDeviceModeCommandRequest> commands =
      <SharedDeviceModeCommandRequest>[];

  @override
  Future<SharedDeviceModeLoadResult> load(
    SharedDeviceModeLoadRequest request,
  ) async => SharedDeviceModeLoadSucceeded(snapshot);

  @override
  Future<SharedDeviceModeCommandResult> submit(
    SharedDeviceModeCommandRequest request,
  ) async {
    commands.add(request);
    if (alwaysOffline) {
      return SharedDeviceModeCommandFailed(
        reason: SharedDeviceModeFailureReason.offline,
        failure: ApFailure(
          code: ApErrorCode.offline,
          message: 'offline',
          correlationId: request.correlationId,
        ),
      );
    }
    if (failFirstCommand && commands.length == 1) {
      return SharedDeviceModeCommandFailed(
        reason: SharedDeviceModeFailureReason.timeout,
        failure: ApFailure(
          code: ApErrorCode.timeout,
          message: 'timeout',
          correlationId: request.correlationId,
        ),
      );
    }
    final SharedDeviceModeState nextState = switch (request.transition) {
      SharedDeviceModeTransition.enable ||
      SharedDeviceModeTransition.exitParent => SharedDeviceModeState.adultReady,
      SharedDeviceModeTransition.enterParent =>
        SharedDeviceModeState.parentMode,
      SharedDeviceModeTransition.disable => SharedDeviceModeState.disabled,
    };
    final SharedDeviceModeSnapshot next =
        (snapshot ?? syntheticSharedDeviceModeSnapshot).copyWith(
          state: nextState,
          parentModeExpiresAtUtc: nextState == SharedDeviceModeState.parentMode
              ? DateTime.now().toUtc().add(const Duration(minutes: 5))
              : null,
          clearParentModeExpiry: nextState != SharedDeviceModeState.parentMode,
          version: (snapshot?.version ?? 0) + 1,
        );
    snapshot = next;
    return SharedDeviceModeCommandSucceeded(
      SharedDeviceModeReceipt(transition: request.transition, snapshot: next),
    );
  }
}

final class _MetadataFactory implements HouseholdCommandMetadataFactory {
  const _MetadataFactory();

  @override
  HouseholdCommandMetadata next() => const HouseholdCommandMetadata(
    correlationId: ApCorrelationId('command-correlation-1'),
    idempotencyKey: ApIdempotencyKey('mobile-command-1'),
  );
}

final class _CorrelationFactory implements HouseholdCorrelationIdFactory {
  const _CorrelationFactory();

  @override
  ApCorrelationId nextCorrelationId() =>
      const ApCorrelationId('load-correlation-1');
}
