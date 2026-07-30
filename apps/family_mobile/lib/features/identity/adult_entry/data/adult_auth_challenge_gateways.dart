import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';

final class UnavailableAdultAuthChallengeGateway
    implements AdultAuthChallengeGateway {
  const UnavailableAdultAuthChallengeGateway();

  @override
  Future<ApResult<AdultAuthChallengeAcknowledgement>> request(
    AdultAuthChallengeRequest request,
  ) async => ApFailed<AdultAuthChallengeAcknowledgement>(
    ApFailure(
      code: ApErrorCode.unavailable,
      message: 'adult-auth-adapter-unavailable',
      retryable: false,
      correlationId: request.correlationId,
    ),
  );
}

final class RuntimeConfiguredAdultAuthChallengeGateway
    implements AdultAuthChallengeGateway {
  RuntimeConfiguredAdultAuthChallengeGateway({
    required ApRuntimeConfigLoader configLoader,
    ApRuntimeConfigValidator validator = const ApRuntimeConfigValidator(),
    ApRawHttpTransport Function()? transportFactory,
  }) : _configLoader = configLoader,
       _validator = validator,
       _transportFactory = transportFactory ?? createApPlatformHttpTransport;

  final ApRuntimeConfigLoader _configLoader;
  final ApRuntimeConfigValidator _validator;
  final ApRawHttpTransport Function() _transportFactory;
  Future<ApApiClient>? _client;

  @override
  Future<ApResult<AdultAuthChallengeAcknowledgement>> request(
    AdultAuthChallengeRequest request,
  ) async {
    try {
      final ApApiClient client = await (_client ??= _buildClient());
      final ApResult<ApApiResponse<Object?>> result = await client
          .send<Object?>(
            ApApiRequest(
              method: ApHttpMethod.post,
              path: '/v1/auth/challenges',
              correlationId: request.correlationId,
              idempotencyKey: request.idempotencyKey,
              body: <String, Object?>{
                'purpose': request.purposeValue,
                'method': request.methodValue,
                'subject': request.email.trim(),
              },
            ),
          );
      if (result case ApFailed<ApApiResponse<Object?>>(:final failure)) {
        return ApFailed<AdultAuthChallengeAcknowledgement>(failure);
      }
      final ApApiResponse<Object?> response =
          (result as ApSuccess<ApApiResponse<Object?>>).value;
      final AdultAuthChallengeAcknowledgement? acknowledgement =
          _acknowledgement(response.body, request);
      if (response.statusCode == 202 && acknowledgement != null) {
        return ApSuccess<AdultAuthChallengeAcknowledgement>(acknowledgement);
      }
      return ApFailed<AdultAuthChallengeAcknowledgement>(
        ApFailure(
          code: response.statusCode == 429
              ? ApErrorCode.conflict
              : response.statusCode >= 500
              ? ApErrorCode.unavailable
              : ApErrorCode.validation,
          message: 'adult-auth-challenge-rejected',
          retryable: response.statusCode == 429 || response.statusCode >= 500,
          correlationId: request.correlationId,
        ),
      );
    } on Object {
      _client = null;
      return ApFailed<AdultAuthChallengeAcknowledgement>(
        ApFailure(
          code: ApErrorCode.unavailable,
          message: 'adult-auth-runtime-composition-invalid',
          retryable: true,
          correlationId: request.correlationId,
        ),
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

  static AdultAuthChallengeAcknowledgement? _acknowledgement(
    Object? body,
    AdultAuthChallengeRequest request,
  ) {
    if (body is! Map) {
      return null;
    }
    final Object? challengeId = body['challenge_id'];
    final Object? expiresAt = body['expires_at'];
    final DateTime? parsedExpiry = expiresAt is String
        ? DateTime.tryParse(expiresAt)?.toUtc()
        : null;
    if (challengeId is! String ||
        !_uuidPattern.hasMatch(challengeId) ||
        parsedExpiry == null ||
        body['accepted'] != true) {
      return null;
    }
    return AdultAuthChallengeAcknowledgement(
      challengeId: challengeId,
      expiresAtUtc: parsedExpiry,
      purpose: request.purpose,
      method: request.method,
      subject: request.email.trim(),
    );
  }

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-'
    r'[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  );
}

/// Deterministic local-only seam. It never contacts an auth provider or stores
/// the submitted adult identifier.
final class SyntheticAdultAuthChallengeGateway
    implements AdultAuthChallengeGateway {
  const SyntheticAdultAuthChallengeGateway({
    this.latency = const Duration(milliseconds: 120),
  });

  final Duration latency;

  @override
  Future<ApResult<AdultAuthChallengeAcknowledgement>> request(
    AdultAuthChallengeRequest request,
  ) async {
    await Future<void>.delayed(latency);
    return ApSuccess<AdultAuthChallengeAcknowledgement>(
      AdultAuthChallengeAcknowledgement(
        challengeId: '00000000-0000-4000-8000-000000000003',
        expiresAtUtc: DateTime.now().toUtc().add(const Duration(minutes: 10)),
        purpose: request.purpose,
        method: request.method,
      ),
    );
  }
}
