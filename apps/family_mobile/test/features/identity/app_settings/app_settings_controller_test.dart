import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/domain/household_command.dart';
import 'package:family_mobile/features/identity/app_settings/application/app_settings_controller.dart';
import 'package:family_mobile/features/identity/app_settings/data/app_settings_gateways.dart';
import 'package:family_mobile/features/identity/app_settings/domain/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('review is side-effect-free and save uses command metadata', () async {
    final _RecordingGateway gateway = _RecordingGateway(
      snapshot: syntheticAppSettingsSnapshot,
    );
    final ProviderContainer container = _container(gateway);
    addTearDown(container.dispose);
    final AppSettingsController controller = container.read(
      appSettingsControllerProvider.notifier,
    );

    controller.begin();
    await controller.load();
    controller.updateReduceMotion(true);
    controller.reviewSave();

    expect(gateway.saveRequests, isEmpty);
    expect(
      container.read(appSettingsControllerProvider).step,
      AppSettingsStep.confirmation,
    );

    await controller.save();
    final SaveAppSettingsRequest request = gateway.saveRequests.single;
    expect(request.expectedVersion, 3);
    expect(request.preferences.reduceMotion, isTrue);
    expect(request.correlationId.value, 'command-correlation-1');
    expect(request.idempotencyKey.value, 'mobile-command-1');
    expect(
      container.read(appSettingsControllerProvider).step,
      AppSettingsStep.success,
    );
  });

  test('notification permission is separate from all other choices', () async {
    final AppSettingsSnapshot permissionNeeded = syntheticAppSettingsSnapshot
        .copyWith(
          preferences: syntheticAppSettingsSnapshot.preferences.copyWith(
            deviceNotifications: false,
          ),
          notificationPermission: DeviceNotificationPermission.notDetermined,
        );
    final _RecordingGateway gateway = _RecordingGateway(
      snapshot: permissionNeeded,
    );
    final ProviderContainer container = _container(
      gateway,
      permissionGateway: const SyntheticDeviceNotificationPermissionGateway(),
    );
    addTearDown(container.dispose);
    final AppSettingsController controller = container.read(
      appSettingsControllerProvider.notifier,
    );

    controller.begin();
    await controller.load();
    controller.updateReduceMotion(true);
    controller.updateDeviceNotifications(true);
    controller.reviewSave();

    expect(
      container.read(appSettingsControllerProvider).screenState,
      isA<ApScreenPermissionRequired<AppSettingsSnapshot>>(),
    );
    expect(gateway.saveRequests, isEmpty);
    await controller.requestNotificationPermission();

    final AppSettingsModel model = container.read(
      appSettingsControllerProvider,
    );
    expect(model.step, AppSettingsStep.confirmation);
    expect(model.draft?.reduceMotion, isTrue);
    expect(model.draft?.deviceNotifications, isTrue);
    expect(gateway.saveRequests, isEmpty);
  });

  test('default production provider remains unavailable', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final AppSettingsController controller = container.read(
      appSettingsControllerProvider.notifier,
    );

    controller.begin();
    await controller.load();

    final AppSettingsModel model = container.read(
      appSettingsControllerProvider,
    );
    expect(
      model.screenState,
      isA<ApScreenBlockingError<AppSettingsSnapshot>>(),
    );
    expect(model.failureReason, AppSettingsFailureReason.contractUnavailable);
  });
}

ProviderContainer _container(
  AppSettingsGateway gateway, {
  DeviceNotificationPermissionGateway permissionGateway =
      const SyntheticDeviceNotificationPermissionGateway(),
}) => ProviderContainer(
  overrides: [
    appSettingsGatewayProvider.overrideWithValue(gateway),
    deviceNotificationPermissionGatewayProvider.overrideWithValue(
      permissionGateway,
    ),
    appSettingsCommandMetadataFactoryProvider.overrideWithValue(
      const _MetadataFactory(),
    ),
    appSettingsCorrelationIdFactoryProvider.overrideWithValue(
      const _CorrelationFactory(),
    ),
  ],
);

final class _RecordingGateway implements AppSettingsGateway {
  _RecordingGateway({required this.snapshot});

  AppSettingsSnapshot snapshot;
  final List<SaveAppSettingsRequest> saveRequests = <SaveAppSettingsRequest>[];

  @override
  Future<AppSettingsLoadResult> load(AppSettingsLoadRequest request) async =>
      AppSettingsLoadSucceeded(snapshot);

  @override
  Future<SaveAppSettingsResult> save(SaveAppSettingsRequest request) async {
    saveRequests.add(request);
    snapshot = snapshot.copyWith(
      version: snapshot.version + 1,
      preferences: request.preferences,
    );
    return SaveAppSettingsSucceeded(AppSettingsSaveReceipt(snapshot: snapshot));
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
