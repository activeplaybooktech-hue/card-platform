import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/household/household_creation/domain/household_creation.dart';

/// Explicit fail-closed fixture for tests that need an unavailable adapter.
final class UnavailableHouseholdCreationGateway
    implements HouseholdCreationGateway {
  const UnavailableHouseholdCreationGateway();

  @override
  Future<HouseholdCreationGatewayResult> create(
    HouseholdCreationRequest request,
  ) async => HouseholdCreationGatewayFailed(
    reason: HouseholdCreationFailureReason.unavailable,
    failure: ApFailure(
      code: ApErrorCode.unavailable,
      message: 'household-creation-adapter-unavailable',
      retryable: false,
      correlationId: request.correlationId,
    ),
  );
}

/// Production Core API adapter for `POST /v1/families`.
///
/// It sends only the released optional `display_name` field. Authentication
/// and transport behavior are owned by [ApApiClient].
final class CoreApiHouseholdCreationGateway
    implements HouseholdCreationGateway {
  const CoreApiHouseholdCreationGateway({required ApApiClient client})
    : _client = client;

  final ApApiClient _client;

  @override
  Future<HouseholdCreationGatewayResult> create(
    HouseholdCreationRequest request,
  ) async {
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.post,
        path: '/v1/families',
        correlationId: request.correlationId,
        idempotencyKey: request.idempotencyKey,
        body: <String, Object?>{
          if (request.displayName case final String displayName)
            'display_name': displayName,
        },
      ),
    );
    return switch (result) {
      ApSuccess<ApApiResponse<Object?>>(
        value: final ApApiResponse<Object?> response,
      ) =>
        _mapResponse(request, response),
      ApFailed<ApApiResponse<Object?>>(failure: final ApFailure failure) =>
        _mapClientFailure(request, failure),
    };
  }

  HouseholdCreationGatewayResult _mapResponse(
    HouseholdCreationRequest request,
    ApApiResponse<Object?> response,
  ) {
    final Map<String, Object?>? body = _objectMap(response.body);
    if (response.statusCode == 201) {
      final Object? familyId = body?['family_id'];
      if (familyId is String && _uuidPattern.hasMatch(familyId)) {
        return HouseholdCreationGatewaySucceeded(
          HouseholdCreationReceipt(familyId: familyId),
        );
      }
      return _failure(
        request,
        reason: HouseholdCreationFailureReason.unknown,
        code: ApErrorCode.unknown,
        message: 'create-family-response-invalid',
        retryable: true,
      );
    }

    final Object? errorCodeValue = body?['code'];
    final String? errorCode = errorCodeValue is String ? errorCodeValue : null;
    if (response.statusCode == 401) {
      return _failure(
        request,
        reason: HouseholdCreationFailureReason.sessionExpired,
        code: ApErrorCode.authorization,
        message: errorCode ?? 'create-family-session-expired',
      );
    }
    if (response.statusCode == 403) {
      return _failure(
        request,
        reason: HouseholdCreationFailureReason.accessDenied,
        code: ApErrorCode.authorization,
        message: errorCode ?? 'create-family-access-denied',
      );
    }
    if (errorCode == 'FAMILY_MEMBER_LIMIT') {
      return _failure(
        request,
        reason: HouseholdCreationFailureReason.memberLimit,
        code: ApErrorCode.conflict,
        message: errorCode!,
      );
    }
    if (errorCode == 'IDEMPOTENCY_KEY_REUSED') {
      return _failure(
        request,
        reason: HouseholdCreationFailureReason.idempotencyConflict,
        code: ApErrorCode.conflict,
        message: errorCode!,
      );
    }
    if (errorCode == 'AUDIT_WRITE_FAILED') {
      return _failure(
        request,
        reason: HouseholdCreationFailureReason.auditFailed,
        code: ApErrorCode.unavailable,
        message: errorCode!,
      );
    }
    if (response.statusCode == 409) {
      return _failure(
        request,
        reason: HouseholdCreationFailureReason.duplicateUnconfirmed,
        code: ApErrorCode.conflict,
        message: errorCode ?? 'create-family-conflict',
        retryable: true,
      );
    }
    if (response.statusCode == 408 ||
        response.statusCode == 425 ||
        response.statusCode == 429 ||
        response.statusCode == 502 ||
        response.statusCode == 504) {
      return _failure(
        request,
        reason: HouseholdCreationFailureReason.timeout,
        code: ApErrorCode.timeout,
        message: errorCode ?? 'create-family-temporarily-unconfirmed',
        retryable: true,
      );
    }
    if (response.statusCode >= 500) {
      return _failure(
        request,
        reason: HouseholdCreationFailureReason.unavailable,
        code: ApErrorCode.unavailable,
        message: errorCode ?? 'create-family-service-unavailable',
      );
    }
    return _failure(
      request,
      reason: HouseholdCreationFailureReason.unknown,
      code: response.statusCode == 400 || response.statusCode == 422
          ? ApErrorCode.validation
          : ApErrorCode.unknown,
      message: errorCode ?? 'create-family-request-rejected',
      retryable: false,
    );
  }

  HouseholdCreationGatewayResult _mapClientFailure(
    HouseholdCreationRequest request,
    ApFailure failure,
  ) => HouseholdCreationGatewayFailed(
    reason: switch (failure.code) {
      ApErrorCode.offline => HouseholdCreationFailureReason.offline,
      ApErrorCode.timeout => HouseholdCreationFailureReason.timeout,
      ApErrorCode.authorization =>
        HouseholdCreationFailureReason.sessionExpired,
      ApErrorCode.conflict =>
        HouseholdCreationFailureReason.duplicateUnconfirmed,
      ApErrorCode.unavailable => HouseholdCreationFailureReason.unavailable,
      ApErrorCode.validation ||
      ApErrorCode.unknown => HouseholdCreationFailureReason.unknown,
    },
    failure: ApFailure(
      code: failure.code,
      message: failure.message,
      retryable: failure.retryable,
      correlationId: failure.correlationId ?? request.correlationId,
    ),
  );

  HouseholdCreationGatewayFailed _failure(
    HouseholdCreationRequest request, {
    required HouseholdCreationFailureReason reason,
    required ApErrorCode code,
    required String message,
    bool retryable = false,
  }) => HouseholdCreationGatewayFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable: retryable,
      correlationId: request.correlationId,
    ),
  );

  static Map<String, Object?>? _objectMap(Object? value) {
    if (value is! Map) {
      return null;
    }
    return <String, Object?>{
      for (final MapEntry<Object?, Object?> entry in value.entries)
        if (entry.key is String) entry.key as String: entry.value,
    };
  }

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-'
    r'[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  );
}

/// Lazy production composition. Runtime configuration is validated before the
/// first command and the resulting client is reused for safe same-intent retry.
final class RuntimeConfiguredHouseholdCreationGateway
    implements HouseholdCreationGateway {
  RuntimeConfiguredHouseholdCreationGateway({
    required ApRuntimeConfigLoader configLoader,
    required ApBearerTokenProvider tokenProvider,
    ApRuntimeConfigValidator validator = const ApRuntimeConfigValidator(),
    ApRawHttpTransport Function()? transportFactory,
  }) : _configLoader = configLoader,
       _tokenProvider = tokenProvider,
       _validator = validator,
       _transportFactory = transportFactory ?? createApPlatformHttpTransport;

  final ApRuntimeConfigLoader _configLoader;
  final ApBearerTokenProvider _tokenProvider;
  final ApRuntimeConfigValidator _validator;
  final ApRawHttpTransport Function() _transportFactory;
  Future<CoreApiHouseholdCreationGateway>? _gateway;

  @override
  Future<HouseholdCreationGatewayResult> create(
    HouseholdCreationRequest request,
  ) async {
    try {
      final CoreApiHouseholdCreationGateway gateway = await (_gateway ??=
          _buildGateway());
      return await gateway.create(request);
    } on Object {
      _gateway = null;
      return HouseholdCreationGatewayFailed(
        reason: HouseholdCreationFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'household-runtime-composition-invalid',
          retryable: false,
          correlationId: request.correlationId,
        ),
      );
    }
  }

  Future<CoreApiHouseholdCreationGateway> _buildGateway() async {
    final ApRuntimeConfig config = await _configLoader.load();
    _validator.validate(config);
    return CoreApiHouseholdCreationGateway(
      client: ApJsonApiClient(
        baseUrl: config.endpoint.apiBaseUrl,
        authInterceptor: ApBearerAuthInterceptor(_tokenProvider),
        transport: _transportFactory(),
      ),
    );
  }
}

/// Deterministic local-only seam for development and visual tests.
///
/// It does not persist the display name, create an auth account, or contact a
/// provider. Production bootstrap never composes this fixture.
final class SyntheticHouseholdCreationGateway
    implements HouseholdCreationGateway {
  const SyntheticHouseholdCreationGateway({
    this.latency = const Duration(milliseconds: 180),
  });

  final Duration latency;

  @override
  Future<HouseholdCreationGatewayResult> create(
    HouseholdCreationRequest request,
  ) async {
    await Future<void>.delayed(latency);
    return const HouseholdCreationGatewaySucceeded(
      HouseholdCreationReceipt(
        familyId: '70000000-0000-4000-8000-000000000008',
      ),
    );
  }
}
