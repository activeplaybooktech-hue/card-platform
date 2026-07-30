import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/household/child_profile_creation/domain/child_profile_creation.dart';

/// Core API adapter for the released OpenAPI 1.1 operation
/// `POST /v1/families/{familyId}/child-profiles`.
final class CoreApiChildProfileCreationGateway
    implements ChildProfileCreationGateway {
  const CoreApiChildProfileCreationGateway({required ApApiClient client})
    : _client = client;

  final ApApiClient _client;

  @override
  Future<ChildProfileCreationGatewayResult> create(
    ChildProfileCreationRequest request,
  ) async {
    if (!_uuidPattern.hasMatch(request.familyId)) {
      return _failure(
        request,
        reason: ChildProfileCreationFailureReason.unknown,
        code: ApErrorCode.validation,
        message: 'child-profile-family-id-invalid',
      );
    }

    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.post,
        path: '/v1/families/${request.familyId}/child-profiles',
        correlationId: request.correlationId,
        idempotencyKey: request.idempotencyKey,
        body: <String, Object?>{
          'nickname': request.nickname,
          'age_band': request.ageBand.contractValue,
          'language_mode': request.languageMode.contractValue,
        },
      ),
    );
    return switch (result) {
      ApSuccess<ApApiResponse<Object?>>(:final value) => _mapResponse(
        request,
        value,
      ),
      ApFailed<ApApiResponse<Object?>>(:final failure) => _mapClientFailure(
        request,
        failure,
      ),
    };
  }

  ChildProfileCreationGatewayResult _mapResponse(
    ChildProfileCreationRequest request,
    ApApiResponse<Object?> response,
  ) {
    final Map<String, Object?>? body = _objectMap(response.body);
    if (response.statusCode == 201) {
      final ChildProfileCreationReceipt? receipt = _receipt(body);
      if (receipt != null &&
          receipt.familyId == request.familyId &&
          receipt.ageBand == request.ageBand &&
          receipt.languageMode == request.languageMode) {
        return ChildProfileCreationGatewaySucceeded(receipt);
      }
      return _failure(
        request,
        reason: ChildProfileCreationFailureReason.unknown,
        code: ApErrorCode.unknown,
        message: 'child-profile-create-response-invalid',
        retryable: true,
      );
    }

    final Object? codeValue = body?['code'];
    final String? errorCode = codeValue is String ? codeValue : null;
    if (response.statusCode == 401) {
      return _failure(
        request,
        reason: ChildProfileCreationFailureReason.sessionExpired,
        code: ApErrorCode.authorization,
        message: errorCode ?? 'child-profile-session-expired',
      );
    }
    if (response.statusCode == 403 || errorCode == 'FAMILY_ACCESS_DENIED') {
      return _failure(
        request,
        reason: ChildProfileCreationFailureReason.accessDenied,
        code: ApErrorCode.authorization,
        message: errorCode ?? 'child-profile-access-denied',
      );
    }
    if (errorCode == 'CHILD_PROFILE_MINIMUM_DATA') {
      return _failure(
        request,
        reason: ChildProfileCreationFailureReason.minimumData,
        code: ApErrorCode.validation,
        message: errorCode!,
      );
    }
    if (errorCode == 'IDEMPOTENCY_KEY_REUSED') {
      return _failure(
        request,
        reason: ChildProfileCreationFailureReason.idempotencyConflict,
        code: ApErrorCode.conflict,
        message: errorCode!,
      );
    }
    if (errorCode == 'AUDIT_WRITE_FAILED') {
      return _failure(
        request,
        reason: ChildProfileCreationFailureReason.auditFailed,
        code: ApErrorCode.unavailable,
        message: errorCode!,
      );
    }
    if (response.statusCode == 409) {
      return _failure(
        request,
        reason: ChildProfileCreationFailureReason.duplicateUnconfirmed,
        code: ApErrorCode.conflict,
        message: errorCode ?? 'child-profile-create-conflict',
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
        reason: ChildProfileCreationFailureReason.timeout,
        code: ApErrorCode.timeout,
        message: errorCode ?? 'child-profile-create-result-unconfirmed',
        retryable: true,
      );
    }
    if (response.statusCode >= 500) {
      return _failure(
        request,
        reason: ChildProfileCreationFailureReason.unavailable,
        code: ApErrorCode.unavailable,
        message: errorCode ?? 'child-profile-create-unavailable',
      );
    }
    return _failure(
      request,
      reason: response.statusCode == 400 || response.statusCode == 422
          ? ChildProfileCreationFailureReason.minimumData
          : ChildProfileCreationFailureReason.unknown,
      code: response.statusCode == 400 || response.statusCode == 422
          ? ApErrorCode.validation
          : ApErrorCode.unknown,
      message: errorCode ?? 'child-profile-create-rejected',
    );
  }

  ChildProfileCreationGatewayResult _mapClientFailure(
    ChildProfileCreationRequest request,
    ApFailure failure,
  ) => ChildProfileCreationGatewayFailed(
    reason: switch (failure.code) {
      ApErrorCode.offline => ChildProfileCreationFailureReason.offline,
      ApErrorCode.timeout => ChildProfileCreationFailureReason.timeout,
      ApErrorCode.authorization =>
        ChildProfileCreationFailureReason.sessionExpired,
      ApErrorCode.conflict =>
        ChildProfileCreationFailureReason.duplicateUnconfirmed,
      ApErrorCode.unavailable => ChildProfileCreationFailureReason.unavailable,
      ApErrorCode.validation => ChildProfileCreationFailureReason.minimumData,
      ApErrorCode.unknown => ChildProfileCreationFailureReason.unknown,
    },
    failure: ApFailure(
      code: failure.code,
      message: failure.message,
      retryable: failure.retryable,
      correlationId: failure.correlationId ?? request.correlationId,
    ),
  );

  ChildProfileCreationGatewayFailed _failure(
    ChildProfileCreationRequest request, {
    required ChildProfileCreationFailureReason reason,
    required ApErrorCode code,
    required String message,
    bool retryable = false,
  }) => ChildProfileCreationGatewayFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable: retryable,
      correlationId: request.correlationId,
    ),
  );

  static ChildProfileCreationReceipt? _receipt(Map<String, Object?>? body) {
    if (body == null) {
      return null;
    }
    final Object? childProfileId = body['child_profile_id'];
    final Object? familyId = body['family_id'];
    final Object? nicknameValue = body['nickname'];
    final ChildAgeBand? ageBand = ChildAgeBand.fromContractValue(
      body['age_band'],
    );
    final ChildLanguageMode? languageMode = ChildLanguageMode.fromContractValue(
      body['language_mode'],
    );
    final Object? status = body['status'];
    final Object? version = body['version'];
    final String? nickname = nicknameValue is String
        ? nicknameValue
        : nicknameValue == null
        ? null
        : '';
    if (childProfileId is! String ||
        !_uuidPattern.hasMatch(childProfileId) ||
        familyId is! String ||
        !_uuidPattern.hasMatch(familyId) ||
        nickname == '' ||
        (nickname?.length ?? 0) > 80 ||
        ageBand == null ||
        languageMode == null ||
        status != 'ACTIVE' ||
        version is! int ||
        version < 1) {
      return null;
    }
    return ChildProfileCreationReceipt(
      childProfileId: childProfileId,
      familyId: familyId,
      nickname: nickname,
      ageBand: ageBand,
      languageMode: languageMode,
      version: version,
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

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-'
    r'[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  );
}

final class RuntimeConfiguredChildProfileCreationGateway
    implements ChildProfileCreationGateway {
  RuntimeConfiguredChildProfileCreationGateway({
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
  Future<CoreApiChildProfileCreationGateway>? _gateway;

  @override
  Future<ChildProfileCreationGatewayResult> create(
    ChildProfileCreationRequest request,
  ) async {
    try {
      final CoreApiChildProfileCreationGateway gateway = await (_gateway ??=
          _buildGateway());
      return await gateway.create(request);
    } on Object {
      _gateway = null;
      return ChildProfileCreationGatewayFailed(
        reason: ChildProfileCreationFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'child-profile-runtime-composition-invalid',
          retryable: false,
          correlationId: request.correlationId,
        ),
      );
    }
  }

  Future<CoreApiChildProfileCreationGateway> _buildGateway() async {
    final ApRuntimeConfig config = await _configLoader.load();
    _validator.validate(config);
    return CoreApiChildProfileCreationGateway(
      client: ApJsonApiClient(
        baseUrl: config.endpoint.apiBaseUrl,
        authInterceptor: ApBearerAuthInterceptor(_tokenProvider),
        transport: _transportFactory(),
      ),
    );
  }
}

/// Deterministic development/test seam. It never persists child data or calls
/// an external provider.
final class SyntheticChildProfileCreationGateway
    implements ChildProfileCreationGateway {
  const SyntheticChildProfileCreationGateway({
    this.latency = const Duration(milliseconds: 180),
  });

  final Duration latency;

  @override
  Future<ChildProfileCreationGatewayResult> create(
    ChildProfileCreationRequest request,
  ) async {
    await Future<void>.delayed(latency);
    return ChildProfileCreationGatewaySucceeded(
      ChildProfileCreationReceipt(
        childProfileId: '71000000-0000-4000-8000-000000000010',
        familyId: request.familyId,
        nickname: request.nickname,
        ageBand: request.ageBand,
        languageMode: request.languageMode,
        version: 1,
      ),
    );
  }
}
