import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/identity/account_recovery/domain/account_recovery.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';

final class UnavailableAccountRecoveryCompletionGateway
    implements AccountRecoveryCompletionGateway {
  const UnavailableAccountRecoveryCompletionGateway();

  @override
  Future<AccountRecoveryGatewayResult> complete(
    AccountRecoveryCompletionRequest request,
  ) async => AccountRecoveryGatewayFailed(
    reason: AccountRecoveryFailureReason.providerUnavailable,
    failure: ApFailure(
      code: ApErrorCode.unavailable,
      message: 'account-recovery-adapter-unavailable',
      retryable: false,
      correlationId: request.correlationId,
    ),
  );
}

final class RuntimeConfiguredAccountRecoveryCompletionGateway
    implements AccountRecoveryCompletionGateway {
  RuntimeConfiguredAccountRecoveryCompletionGateway({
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
  Future<AccountRecoveryGatewayResult> complete(
    AccountRecoveryCompletionRequest request,
  ) async {
    if (!_uuidPattern.hasMatch(request.recoveryId) ||
        request.verificationReference != request.recoveryId ||
        request.expectedVersion < 1) {
      return _failure(
        request,
        AccountRecoveryFailureReason.invalidVerification,
        ApErrorCode.validation,
        'account-recovery-context-invalid',
      );
    }
    try {
      final ApApiClient client = await (_client ??= _buildClient());
      final ApResult<ApApiResponse<Object?>> result = await client
          .send<Object?>(
            ApApiRequest(
              method: ApHttpMethod.post,
              path: '/v1/account-recovery/${request.recoveryId}/complete',
              correlationId: request.correlationId,
              idempotencyKey: request.idempotencyKey,
              body: <String, Object?>{
                'verification_reference': request.verificationReference,
                'expected_version': request.expectedVersion,
              },
            ),
          );
      if (result case ApFailed<ApApiResponse<Object?>>(:final failure)) {
        return AccountRecoveryGatewayFailed(
          reason: AccountRecoveryFailureReason.providerUnavailable,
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
            AccountRecoveryFailureReason.providerUnavailable,
            ApErrorCode.unknown,
            'account-recovery-session-response-invalid',
          );
        }
        _sessionStore.replace(ApBearerToken(token));
        return AccountRecoveryGatewaySucceeded(session);
      }
      final Object? codeValue = body?['code'];
      final String? errorCode = codeValue is String ? codeValue : null;
      if (errorCode == 'AUTH_RECOVERY_CONFLICT' || response.statusCode == 409) {
        return _failure(
          request,
          AccountRecoveryFailureReason.conflict,
          ApErrorCode.conflict,
          errorCode ?? 'account-recovery-conflict',
        );
      }
      if (errorCode == 'AUTH_ACCOUNT_SUSPENDED') {
        return _failure(
          request,
          AccountRecoveryFailureReason.accountSuspended,
          ApErrorCode.authorization,
          errorCode!,
        );
      }
      if (response.statusCode == 429) {
        return _failure(
          request,
          AccountRecoveryFailureReason.rateLimited,
          ApErrorCode.conflict,
          errorCode ?? 'account-recovery-rate-limited',
        );
      }
      return _failure(
        request,
        response.statusCode >= 500
            ? AccountRecoveryFailureReason.auditUnavailable
            : AccountRecoveryFailureReason.unknown,
        response.statusCode >= 500
            ? ApErrorCode.unavailable
            : ApErrorCode.unknown,
        errorCode ?? 'account-recovery-rejected',
      );
    } on Object {
      _client = null;
      return _failure(
        request,
        AccountRecoveryFailureReason.providerUnavailable,
        ApErrorCode.unavailable,
        'account-recovery-runtime-composition-invalid',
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

  static AccountRecoveryGatewayFailed _failure(
    AccountRecoveryCompletionRequest request,
    AccountRecoveryFailureReason reason,
    ApErrorCode code,
    String message,
  ) => AccountRecoveryGatewayFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable:
          reason == AccountRecoveryFailureReason.providerUnavailable ||
          reason == AccountRecoveryFailureReason.auditUnavailable,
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
/// Opaque recovery references are consumed in memory and never persisted.
final class SyntheticAccountRecoveryCompletionGateway
    implements AccountRecoveryCompletionGateway {
  const SyntheticAccountRecoveryCompletionGateway({
    this.latency = const Duration(milliseconds: 160),
  });

  final Duration latency;

  @override
  Future<AccountRecoveryGatewayResult> complete(
    AccountRecoveryCompletionRequest request,
  ) async {
    await Future<void>.delayed(latency);
    if (request.recoveryId.isEmpty ||
        request.verificationReference != request.recoveryId ||
        request.expectedVersion < 1) {
      return AccountRecoveryGatewayFailed(
        reason: AccountRecoveryFailureReason.conflict,
        failure: ApFailure(
          code: ApErrorCode.conflict,
          message: 'account-recovery-context-invalid',
          retryable: true,
          correlationId: request.correlationId,
        ),
      );
    }
    return AccountRecoveryGatewaySucceeded(
      AdultAuthSessionResult(
        accountId: '00000000-0000-4000-8000-000000000106',
        sessionId: '00000000-0000-4000-8000-000000000206',
        authorizationVersion: request.expectedVersion + 1,
      ),
    );
  }
}
