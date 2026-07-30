import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:family_mobile/features/identity/recent_authentication/data/recent_authentication_gateways.dart';
import 'package:family_mobile/features/identity/recent_authentication/domain/recent_authentication.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Core API adapter creates the shared-device disable intent', () async {
    final _StubApiClient client = _StubApiClient(
      const ApApiResponse<Object?>(
        statusCode: 201,
        body: <String, Object?>{
          'step_up_intent_id': '90000000-0000-4000-8000-000000000055',
          'purpose': 'SHARED_DEVICE_DISABLE',
          'expires_at': '2026-07-29T10:05:00Z',
          'methods': <Object?>['PASSKEY', 'EMAIL_OTP'],
        },
      ),
    );

    final ApResult<RecentAuthenticationIntent> result =
        await CoreApiRecentAuthenticationIntentGateway(client: client).create(
          const RecentAuthenticationIntentRequest(
            request: RecentAuthenticationRequest(
              purpose: RecentAuthenticationPurpose.sharedDeviceDisable,
              returnIntent: 'family/shared-device-mode',
            ),
            correlationId: ApCorrelationId('correlation-intent'),
            idempotencyKey: ApIdempotencyKey('idempotency-intent'),
          ),
        );

    expect(result, isA<ApSuccess<RecentAuthenticationIntent>>());
    final RecentAuthenticationIntent intent =
        (result as ApSuccess<RecentAuthenticationIntent>).value;
    expect(intent.purpose, RecentAuthenticationPurpose.sharedDeviceDisable);
    expect(client.request?.path, '/v1/auth/step-up-intents');
    expect(client.request?.idempotencyKey?.value, 'idempotency-intent');
    expect(client.request?.body, const <String, Object?>{
      'purpose': 'SHARED_DEVICE_DISABLE',
      'return_intent': 'family/shared-device-mode',
    });
  });

  test(
    'adapter fails closed when the server returns another purpose',
    () async {
      final _StubApiClient client = _StubApiClient(
        const ApApiResponse<Object?>(
          statusCode: 201,
          body: <String, Object?>{
            'step_up_intent_id': '90000000-0000-4000-8000-000000000055',
            'purpose': 'FACTOR_CHANGE',
            'expires_at': '2026-07-29T10:05:00Z',
            'methods': <Object?>['PASSKEY'],
          },
        ),
      );

      final ApResult<RecentAuthenticationIntent> result =
          await CoreApiRecentAuthenticationIntentGateway(client: client).create(
            const RecentAuthenticationIntentRequest(
              request: RecentAuthenticationRequest(
                purpose: RecentAuthenticationPurpose.sharedDeviceDisable,
                returnIntent: 'family/shared-device-mode',
              ),
              correlationId: ApCorrelationId('correlation-wrong-purpose'),
              idempotencyKey: ApIdempotencyKey('idempotency-wrong-purpose'),
            ),
          );

      expect(result, isA<ApFailed<RecentAuthenticationIntent>>());
    },
  );
}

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
