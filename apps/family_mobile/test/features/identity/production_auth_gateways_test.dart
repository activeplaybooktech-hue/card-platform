import 'dart:convert';

import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/identity/account_recovery/data/account_recovery_gateways.dart';
import 'package:family_mobile/features/identity/account_recovery/domain/account_recovery.dart';
import 'package:family_mobile/features/identity/adult_entry/data/adult_auth_challenge_gateways.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/email_otp_verification/data/email_otp_verification_gateways.dart';
import 'package:family_mobile/features/identity/email_otp_verification/domain/email_otp_verification.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'challenge adapter sends the released provider-neutral command',
    () async {
      final _RecordingTransport transport = _RecordingTransport(
        const ApRawHttpResponse(
          statusCode: 202,
          body:
              '{"challenge_id":"$_challengeId",'
              '"accepted":true,"expires_at":"2026-07-29T10:15:00.000Z"}',
        ),
      );
      final RuntimeConfiguredAdultAuthChallengeGateway gateway =
          RuntimeConfiguredAdultAuthChallengeGateway(
            configLoader: const _FixedConfigLoader(),
            transportFactory: () => transport,
          );

      final ApResult<AdultAuthChallengeAcknowledgement> result = await gateway
          .request(
            const AdultAuthChallengeRequest(
              email: ' adult@example.test ',
              purpose: AdultAuthPurpose.login,
              method: AdultAuthMethod.emailOtp,
              correlationId: ApCorrelationId('correlation-challenge'),
              idempotencyKey: ApIdempotencyKey('idempotency-challenge'),
            ),
          );

      expect(result, isA<ApSuccess<AdultAuthChallengeAcknowledgement>>());
      final AdultAuthChallengeAcknowledgement acknowledgement =
          (result as ApSuccess<AdultAuthChallengeAcknowledgement>).value;
      expect(acknowledgement.subject, 'adult@example.test');
      expect(transport.request?.uri.path, '/v1/auth/challenges');
      expect(transport.request?.headers['authorization'], isNull);
      expect(
        transport.request?.headers['idempotency-key'],
        'idempotency-challenge',
      );
      expect(
        jsonDecode(transport.request!.body!) as Map<String, Object?>,
        <String, Object?>{
          'purpose': 'LOGIN',
          'method': 'EMAIL_OTP',
          'subject': 'adult@example.test',
        },
      );
    },
  );

  test('OTP adapter stores only the Core API opaque session token', () async {
    final _RecordingTransport transport = _RecordingTransport(
      const ApRawHttpResponse(
        statusCode: 200,
        body:
            '{"account_id":"$_accountId","session_id":"$_sessionId",'
            '"authorization_version":7,"access_token":"$_accessToken",'
            '"expires_at":"2026-07-30T10:00:00.000Z"}',
      ),
    );
    final EphemeralApBearerTokenProvider sessionStore =
        EphemeralApBearerTokenProvider();
    final RuntimeConfiguredEmailOtpVerificationGateway gateway =
        RuntimeConfiguredEmailOtpVerificationGateway(
          configLoader: const _FixedConfigLoader(),
          sessionStore: sessionStore,
          transportFactory: () => transport,
        );

    final EmailOtpGatewayResult result = await gateway.verify(
      EmailOtpVerificationRequest(
        challenge: _challenge(),
        code: '123456',
        correlationId: const ApCorrelationId('correlation-verify'),
        idempotencyKey: const ApIdempotencyKey('idempotency-verify'),
      ),
    );

    expect(result, isA<EmailOtpGatewaySucceeded>());
    expect((await sessionStore.currentToken())?.value, _accessToken);
    expect(
      transport.request?.uri.path,
      '/v1/auth/challenges/$_challengeId/verify',
    );
    expect(transport.request?.headers['authorization'], isNull);
    expect(
      jsonDecode(transport.request!.body!) as Map<String, Object?>,
      <String, Object?>{'proof': '123456', 'subject': 'adult@example.test'},
    );
  });

  test(
    'recovery adapter completes through Core API and rotates session',
    () async {
      final _RecordingTransport transport = _RecordingTransport(
        const ApRawHttpResponse(
          statusCode: 200,
          body:
              '{"account_id":"$_accountId","session_id":"$_recoverySessionId",'
              '"authorization_version":8,"access_token":"$_recoveryAccessToken",'
              '"expires_at":"2026-07-30T11:00:00.000Z"}',
        ),
      );
      final EphemeralApBearerTokenProvider sessionStore =
          EphemeralApBearerTokenProvider();
      final RuntimeConfiguredAccountRecoveryCompletionGateway gateway =
          RuntimeConfiguredAccountRecoveryCompletionGateway(
            configLoader: const _FixedConfigLoader(),
            sessionStore: sessionStore,
            transportFactory: () => transport,
          );

      final AccountRecoveryGatewayResult result = await gateway.complete(
        const AccountRecoveryCompletionRequest(
          recoveryId: _recoveryId,
          verificationReference: _recoveryId,
          expectedVersion: 2,
          correlationId: ApCorrelationId('correlation-recovery'),
          idempotencyKey: ApIdempotencyKey('idempotency-recovery'),
        ),
      );

      expect(result, isA<AccountRecoveryGatewaySucceeded>());
      expect((await sessionStore.currentToken())?.value, _recoveryAccessToken);
      expect(
        transport.request?.uri.path,
        '/v1/account-recovery/$_recoveryId/complete',
      );
      expect(
        jsonDecode(transport.request!.body!) as Map<String, Object?>,
        <String, Object?>{
          'verification_reference': _recoveryId,
          'expected_version': 2,
        },
      );
    },
  );
}

AdultAuthChallengeAcknowledgement _challenge() =>
    AdultAuthChallengeAcknowledgement(
      challengeId: _challengeId,
      expiresAtUtc: DateTime.utc(2026, 7, 29, 10, 15),
      purpose: AdultAuthPurpose.login,
      method: AdultAuthMethod.emailOtp,
      subject: 'adult@example.test',
    );

const String _challengeId = '10000000-0000-4000-8000-000000000001';
const String _accountId = '10000000-0000-4000-8000-000000000002';
const String _sessionId = '10000000-0000-4000-8000-000000000003';
const String _recoveryId = '10000000-0000-4000-8000-000000000004';
const String _recoverySessionId = '10000000-0000-4000-8000-000000000005';
const String _accessToken =
    'ap_session_0000000000000000000000000000000000000001';
const String _recoveryAccessToken =
    'ap_session_0000000000000000000000000000000000000002';

final class _FixedConfigLoader implements ApRuntimeConfigLoader {
  const _FixedConfigLoader();

  @override
  Future<ApRuntimeConfig> load() async => ApRuntimeConfig(
    environment: ApEnvironment.prod,
    flavor: ApFlavor.prod,
    endpoint: ApEndpointConfig(
      apiBaseUrl: Uri.parse('https://api.example.test'),
    ),
    buildInfo: const ApBuildInfo(
      version: '1.0.0',
      buildNumber: '1',
      commit: 'test',
    ),
    featureFlagNamespace: 'active-playbook.test',
    observabilityEnvironment: 'test',
    allowMockProviders: false,
    minimumVersionSource: 'test',
  );
}

final class _RecordingTransport implements ApRawHttpTransport {
  _RecordingTransport(this.response);

  final ApRawHttpResponse response;
  ApRawHttpRequest? request;

  @override
  Future<ApRawHttpResponse> send(ApRawHttpRequest request) async {
    this.request = request;
    return response;
  }
}
