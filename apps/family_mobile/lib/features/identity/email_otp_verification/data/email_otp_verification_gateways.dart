import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/email_otp_verification/domain/email_otp_verification.dart';

final class UnavailableEmailOtpVerificationGateway
    implements EmailOtpVerificationGateway {
  const UnavailableEmailOtpVerificationGateway();

  @override
  Future<EmailOtpGatewayResult> verify(
    EmailOtpVerificationRequest request,
  ) async => EmailOtpGatewayFailed(
    reason: EmailOtpVerificationFailureReason.providerUnavailable,
    failure: ApFailure(
      code: ApErrorCode.unavailable,
      message: 'email-otp-verification-adapter-unavailable',
      retryable: false,
      correlationId: request.correlationId,
    ),
  );
}

final class RuntimeConfiguredEmailOtpVerificationGateway
    implements EmailOtpVerificationGateway {
  RuntimeConfiguredEmailOtpVerificationGateway({
    required ApRuntimeConfigLoader configLoader,
    required EphemeralApBearerTokenProvider sessionStore,
    ApRuntimeConfigValidator validator = const ApRuntimeConfigValidator(),
    ApRawHttpTransport Function()? transportFactory,
  }) : _configLoader = configLoader,
       _sessionStore = sessionStore,
       _validator = validator,
       _transportFactory = transportFactory ?? createApPlatformHttpTransport;

  final ApRuntimeConfigLoader _configLoader;
  final EphemeralApBearerTokenProvider _sessionStore;
  final ApRuntimeConfigValidator _validator;
  final ApRawHttpTransport Function() _transportFactory;
  Future<ApApiClient>? _client;

  @override
  Future<EmailOtpGatewayResult> verify(
    EmailOtpVerificationRequest request,
  ) async {
    final String? subject = request.challenge.subject;
    if (subject == null ||
        request.code.isEmpty ||
        !RegExp(r'^\d+$', unicode: true).hasMatch(request.code)) {
      return _failure(
        request,
        EmailOtpVerificationFailureReason.invalidCode,
        ApErrorCode.validation,
        'email-otp-proof-invalid',
      );
    }
    try {
      final ApApiClient client = await (_client ??= _buildClient());
      final ApResult<ApApiResponse<Object?>>
      result = await client.send<Object?>(
        ApApiRequest(
          method: ApHttpMethod.post,
          path: '/v1/auth/challenges/${request.challenge.challengeId}/verify',
          correlationId: request.correlationId,
          idempotencyKey: request.idempotencyKey,
          body: <String, Object?>{'proof': request.code, 'subject': subject},
        ),
      );
      if (result case ApFailed<ApApiResponse<Object?>>(:final failure)) {
        return EmailOtpGatewayFailed(
          reason: failure.code == ApErrorCode.timeout
              ? EmailOtpVerificationFailureReason.providerUnavailable
              : EmailOtpVerificationFailureReason.unknown,
          failure: failure,
        );
      }
      final ApApiResponse<Object?> response =
          (result as ApSuccess<ApApiResponse<Object?>>).value;
      final Map<String, Object?>? body = _objectMap(response.body);
      if (response.statusCode == 200) {
        final AdultAuthSessionResult? session = _session(body);
        final Object? token = body?['access_token'];
        if (session == null || token is! String || token.length < 32) {
          return _failure(
            request,
            EmailOtpVerificationFailureReason.providerUnavailable,
            ApErrorCode.unknown,
            'email-otp-session-response-invalid',
          );
        }
        _sessionStore.replace(ApBearerToken(token));
        return EmailOtpGatewaySucceeded(session);
      }
      final Object? codeValue = body?['code'];
      final String? errorCode = codeValue is String ? codeValue : null;
      if (errorCode == 'AUTH_OTP_EXPIRED' || response.statusCode == 410) {
        return _failure(
          request,
          EmailOtpVerificationFailureReason.expired,
          ApErrorCode.validation,
          errorCode ?? 'email-otp-expired',
        );
      }
      if (errorCode == 'AUTH_OTP_REPLAYED' || response.statusCode == 409) {
        return _failure(
          request,
          EmailOtpVerificationFailureReason.replayed,
          ApErrorCode.conflict,
          errorCode ?? 'email-otp-replayed',
        );
      }
      if (response.statusCode == 429) {
        return _failure(
          request,
          EmailOtpVerificationFailureReason.rateLimited,
          ApErrorCode.conflict,
          errorCode ?? 'email-otp-rate-limited',
        );
      }
      if (errorCode == 'AUTH_ACCOUNT_SUSPENDED') {
        return _failure(
          request,
          EmailOtpVerificationFailureReason.accountSuspended,
          ApErrorCode.authorization,
          errorCode!,
        );
      }
      if (errorCode == 'AUDIT_WRITE_FAILED' || response.statusCode >= 500) {
        return _failure(
          request,
          EmailOtpVerificationFailureReason.auditUnavailable,
          ApErrorCode.unavailable,
          errorCode ?? 'email-otp-provider-unavailable',
        );
      }
      return _failure(
        request,
        EmailOtpVerificationFailureReason.invalidCode,
        ApErrorCode.validation,
        errorCode ?? 'email-otp-invalid',
      );
    } on Object {
      _client = null;
      return _failure(
        request,
        EmailOtpVerificationFailureReason.providerUnavailable,
        ApErrorCode.unavailable,
        'email-otp-runtime-composition-invalid',
      );
    }
  }

  Future<ApApiClient> _buildClient() async {
    final ApRuntimeConfig config = await _configLoader.load();
    _validator.validate(config);
    return ApJsonApiClient(
      baseUrl: config.endpoint.apiBaseUrl,
      authInterceptor: const ApNoAuthInterceptor(),
      transport: _transportFactory(),
    );
  }

  static AdultAuthSessionResult? _session(Map<String, Object?>? body) {
    final Object? accountId = body?['account_id'];
    final Object? sessionId = body?['session_id'];
    final Object? authorizationVersion = body?['authorization_version'];
    if (accountId is! String ||
        !_uuidPattern.hasMatch(accountId) ||
        sessionId is! String ||
        !_uuidPattern.hasMatch(sessionId) ||
        authorizationVersion is! int ||
        authorizationVersion < 1) {
      return null;
    }
    return AdultAuthSessionResult(
      accountId: accountId,
      sessionId: sessionId,
      authorizationVersion: authorizationVersion,
    );
  }

  static Map<String, Object?>? _objectMap(Object? value) {
    if (value is! Map) {
      return null;
    }
    return <String, Object?>{
      for (final MapEntry<Object?, Object?> entry in value.entries)
        if (entry.key is String) entry.key as String: entry.value,
    };
  }

  static EmailOtpGatewayFailed _failure(
    EmailOtpVerificationRequest request,
    EmailOtpVerificationFailureReason reason,
    ApErrorCode code,
    String message,
  ) => EmailOtpGatewayFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable:
          reason == EmailOtpVerificationFailureReason.providerUnavailable ||
          reason == EmailOtpVerificationFailureReason.auditUnavailable,
      correlationId: request.correlationId,
    ),
  );

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-'
    r'[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  );
}

/// Deterministic development-only Core API seam.
///
/// It accepts a non-empty numeric proof so local UI flows can be exercised,
/// then discards the proof immediately. Production composition remains
/// fail-closed until an approved Core API adapter is supplied.
final class SyntheticEmailOtpVerificationGateway
    implements EmailOtpVerificationGateway {
  const SyntheticEmailOtpVerificationGateway({
    this.latency = const Duration(milliseconds: 140),
  });

  final Duration latency;

  @override
  Future<EmailOtpGatewayResult> verify(
    EmailOtpVerificationRequest request,
  ) async {
    await Future<void>.delayed(latency);
    if (request.code.isEmpty ||
        !RegExp(r'^\d+$', unicode: true).hasMatch(request.code)) {
      return EmailOtpGatewayFailed(
        reason: EmailOtpVerificationFailureReason.invalidCode,
        failure: ApFailure(
          code: ApErrorCode.validation,
          message: 'email-otp-proof-invalid',
          retryable: true,
          correlationId: request.correlationId,
        ),
      );
    }
    return const EmailOtpGatewaySucceeded(
      AdultAuthSessionResult(
        accountId: '00000000-0000-4000-8000-000000000105',
        sessionId: '00000000-0000-4000-8000-000000000205',
        authorizationVersion: 1,
      ),
    );
  }
}
