import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:family_mobile/features/identity/app_settings/data/app_settings_gateways.dart';
import 'package:family_mobile/features/identity/app_settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('unconfigured production gateway fails closed', () async {
    const UnavailableAppSettingsGateway gateway =
        UnavailableAppSettingsGateway();

    final AppSettingsLoadResult load = await gateway.load(
      const AppSettingsLoadRequest(
        correlationId: ApCorrelationId('correlation-1'),
      ),
    );
    final SaveAppSettingsResult save = await gateway.save(
      const SaveAppSettingsRequest(
        expectedVersion: 3,
        preferences: defaultAppSettingsPreferences,
        correlationId: ApCorrelationId('correlation-2'),
        idempotencyKey: ApIdempotencyKey('command-1'),
      ),
    );

    expect(load, isA<AppSettingsLoadFailed>());
    expect(
      (load as AppSettingsLoadFailed).reason,
      AppSettingsFailureReason.contractUnavailable,
    );
    expect(save, isA<SaveAppSettingsFailed>());
    expect(
      (save as SaveAppSettingsFailed).reason,
      AppSettingsFailureReason.contractUnavailable,
    );
  });

  test('Core API adapter loads the released account projection', () async {
    final _StubApiClient client = _StubApiClient(
      const ApApiResponse<Object?>(statusCode: 200, body: _settingsBody),
    );

    final AppSettingsLoadResult result =
        await CoreApiAppSettingsGateway(client: client).load(
          const AppSettingsLoadRequest(
            correlationId: ApCorrelationId('correlation-load'),
          ),
        );

    expect(result, isA<AppSettingsLoadSucceeded>());
    final AppSettingsSnapshot snapshot =
        (result as AppSettingsLoadSucceeded).snapshot;
    expect(snapshot.preferences.reduceMotion, isTrue);
    expect(snapshot.preferences.deviceNotifications, isFalse);
    expect(
      snapshot.notificationPermission,
      DeviceNotificationPermission.notDetermined,
    );
    expect(client.request?.method, ApHttpMethod.get);
    expect(client.request?.path, '/v1/me/preferences');
  });

  test(
    'Core API adapter saves account preferences and keeps OS permission local',
    () async {
      final _StubApiClient client = _StubApiClient(
        const ApApiResponse<Object?>(statusCode: 200, body: _savedSettingsBody),
      );
      const AppSettingsPreferences preferences = AppSettingsPreferences(
        textSize: AppTextSizePreference.large,
        reduceMotion: true,
        captions: true,
        language: AppLanguagePreference.english,
        dataSaver: true,
        deviceNotifications: true,
      );

      final SaveAppSettingsResult result =
          await CoreApiAppSettingsGateway(client: client).save(
            const SaveAppSettingsRequest(
              expectedVersion: 3,
              preferences: preferences,
              correlationId: ApCorrelationId('correlation-save'),
              idempotencyKey: ApIdempotencyKey('idempotency-save'),
            ),
          );

      expect(result, isA<SaveAppSettingsSucceeded>());
      final AppSettingsSnapshot snapshot =
          (result as SaveAppSettingsSucceeded).receipt.snapshot;
      expect(snapshot.preferences.deviceNotifications, isTrue);
      expect(client.request?.method, ApHttpMethod.post);
      expect(client.request?.path, '/v1/me/preferences');
      expect(client.request?.idempotencyKey?.value, 'idempotency-save');
      expect(client.request?.body, const <String, Object?>{
        'text_size': 'LARGE',
        'reduce_motion': true,
        'captions': true,
        'language': 'EN',
        'data_saver': true,
        'expected_version': 3,
      });
    },
  );

  test(
    'synthetic fixture keeps settings in memory and enforces versioning',
    () async {
      final SyntheticAppSettingsGateway gateway = SyntheticAppSettingsGateway(
        latency: Duration.zero,
      );
      final SaveAppSettingsResult first = await gateway.save(
        SaveAppSettingsRequest(
          expectedVersion: 3,
          preferences: defaultAppSettingsPreferences.copyWith(
            reduceMotion: true,
          ),
          correlationId: const ApCorrelationId('correlation-1'),
          idempotencyKey: const ApIdempotencyKey('command-1'),
        ),
      );
      final SaveAppSettingsResult stale = await gateway.save(
        const SaveAppSettingsRequest(
          expectedVersion: 3,
          preferences: defaultAppSettingsPreferences,
          correlationId: ApCorrelationId('correlation-2'),
          idempotencyKey: ApIdempotencyKey('command-2'),
        ),
      );

      expect(first, isA<SaveAppSettingsSucceeded>());
      expect((first as SaveAppSettingsSucceeded).receipt.snapshot.version, 4);
      expect(first.receipt.snapshot.preferences.reduceMotion, isTrue);
      expect(stale, isA<SaveAppSettingsFailed>());
      expect(
        (stale as SaveAppSettingsFailed).reason,
        AppSettingsFailureReason.staleVersion,
      );
    },
  );
}

const Map<String, Object?> _settingsBody = <String, Object?>{
  'text_size': 'LARGE',
  'reduce_motion': true,
  'captions': false,
  'language': 'VI',
  'data_saver': true,
  'version': 3,
  'access': 'MANAGE',
};

const Map<String, Object?> _savedSettingsBody = <String, Object?>{
  'text_size': 'LARGE',
  'reduce_motion': true,
  'captions': false,
  'language': 'VI',
  'data_saver': true,
  'version': 4,
  'access': 'MANAGE',
};

final class _StubApiClient implements ApApiClient {
  _StubApiClient(this.response);

  final ApApiResponse<Object?> response;
  ApApiRequest? request;

  @override
  Future<ApResult<ApApiResponse<T>>> send<T>(ApApiRequest request) async {
    this.request = request;
    return ApSuccess<ApApiResponse<T>>(
      ApApiResponse<T>(
        statusCode: response.statusCode,
        body: response.body as T,
      ),
    );
  }
}
