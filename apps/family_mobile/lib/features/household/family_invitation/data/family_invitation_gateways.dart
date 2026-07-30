import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/household/family_invitation/domain/family_invitation.dart';

final class CoreApiFamilyInvitationGateway implements FamilyInvitationGateway {
  const CoreApiFamilyInvitationGateway({required ApApiClient client})
    : _client = client;

  final ApApiClient _client;

  @override
  Future<FamilyInvitationGatewayResult> create(
    FamilyInvitationRequest request,
  ) async {
    if (!_uuidPattern.hasMatch(request.familyId)) {
      return _failure(
        request,
        reason: FamilyInvitationFailureReason.unknown,
        code: ApErrorCode.validation,
        message: 'family-invite-family-id-invalid',
      );
    }
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.post,
        path: '/v1/families/${request.familyId}/invites',
        correlationId: request.correlationId,
        idempotencyKey: request.idempotencyKey,
        body: <String, Object?>{
          'recipient': request.recipient,
          'requested_role': request.role.contractValue,
          'child_profile_ids': request.childProfileIds,
          'expires_in_hours': request.expiresInHours,
          if (request.stepUpIntentId case final String value)
            'step_up_intent_id': value,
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

  FamilyInvitationGatewayResult _mapResponse(
    FamilyInvitationRequest request,
    ApApiResponse<Object?> response,
  ) {
    final Map<String, Object?>? body = _objectMap(response.body);
    if (response.statusCode == 201) {
      final FamilyInvitationReceipt? receipt = _receipt(body);
      if (receipt != null &&
          receipt.familyId == request.familyId &&
          receipt.role == request.role) {
        return FamilyInvitationGatewaySucceeded(receipt);
      }
      return _failure(
        request,
        reason: FamilyInvitationFailureReason.unknown,
        code: ApErrorCode.unknown,
        message: 'family-invite-response-invalid',
        retryable: true,
      );
    }

    final Object? codeValue = body?['code'];
    final String? errorCode = codeValue is String ? codeValue : null;
    if (response.statusCode == 401) {
      return _failure(
        request,
        reason: FamilyInvitationFailureReason.sessionExpired,
        code: ApErrorCode.authorization,
        message: errorCode ?? 'family-invite-session-expired',
      );
    }
    if (errorCode == 'AUTH_RECENT_LOGIN_REQUIRED') {
      return _failure(
        request,
        reason: FamilyInvitationFailureReason.recentAuthenticationRequired,
        code: ApErrorCode.authorization,
        message: errorCode!,
      );
    }
    if (response.statusCode == 403) {
      return _failure(
        request,
        reason: FamilyInvitationFailureReason.accessDenied,
        code: ApErrorCode.authorization,
        message: errorCode ?? 'family-invite-access-denied',
      );
    }
    if (errorCode == 'FAMILY_MEMBER_LIMIT') {
      return _failure(
        request,
        reason: FamilyInvitationFailureReason.memberLimit,
        code: ApErrorCode.conflict,
        message: errorCode!,
      );
    }
    if (errorCode == 'FAMILY_CHILD_SCOPE_INVALID') {
      return _failure(
        request,
        reason: FamilyInvitationFailureReason.childScopeInvalid,
        code: ApErrorCode.validation,
        message: errorCode!,
      );
    }
    if (errorCode == 'IDEMPOTENCY_KEY_REUSED') {
      return _failure(
        request,
        reason: FamilyInvitationFailureReason.idempotencyConflict,
        code: ApErrorCode.conflict,
        message: errorCode!,
      );
    }
    if (errorCode == 'FAMILY_INVITE_ALREADY_USED') {
      return _failure(
        request,
        reason: FamilyInvitationFailureReason.alreadyMember,
        code: ApErrorCode.conflict,
        message: errorCode!,
      );
    }
    if (errorCode == 'AUDIT_WRITE_FAILED') {
      return _failure(
        request,
        reason: FamilyInvitationFailureReason.auditFailed,
        code: ApErrorCode.unavailable,
        message: errorCode!,
      );
    }
    if (response.statusCode == 429) {
      return _failure(
        request,
        reason: FamilyInvitationFailureReason.rateLimited,
        code: ApErrorCode.unavailable,
        message: errorCode ?? 'family-invite-rate-limited',
      );
    }
    if (response.statusCode == 409) {
      return _failure(
        request,
        reason: FamilyInvitationFailureReason.duplicateUnconfirmed,
        code: ApErrorCode.conflict,
        message: errorCode ?? 'family-invite-conflict',
        retryable: true,
      );
    }
    if (response.statusCode == 408 ||
        response.statusCode == 425 ||
        response.statusCode == 502 ||
        response.statusCode == 504) {
      return _failure(
        request,
        reason: FamilyInvitationFailureReason.timeout,
        code: ApErrorCode.timeout,
        message: errorCode ?? 'family-invite-result-unconfirmed',
        retryable: true,
      );
    }
    if (response.statusCode >= 500) {
      return _failure(
        request,
        reason: FamilyInvitationFailureReason.unavailable,
        code: ApErrorCode.unavailable,
        message: errorCode ?? 'family-invite-service-unavailable',
      );
    }
    return _failure(
      request,
      reason: FamilyInvitationFailureReason.unknown,
      code: response.statusCode == 400 || response.statusCode == 422
          ? ApErrorCode.validation
          : ApErrorCode.unknown,
      message: errorCode ?? 'family-invite-request-rejected',
    );
  }

  FamilyInvitationGatewayResult _mapClientFailure(
    FamilyInvitationRequest request,
    ApFailure failure,
  ) => FamilyInvitationGatewayFailed(
    reason: switch (failure.code) {
      ApErrorCode.offline => FamilyInvitationFailureReason.offline,
      ApErrorCode.timeout => FamilyInvitationFailureReason.timeout,
      ApErrorCode.authorization => FamilyInvitationFailureReason.sessionExpired,
      ApErrorCode.conflict =>
        FamilyInvitationFailureReason.duplicateUnconfirmed,
      ApErrorCode.unavailable => FamilyInvitationFailureReason.unavailable,
      ApErrorCode.validation ||
      ApErrorCode.unknown => FamilyInvitationFailureReason.unknown,
    },
    failure: ApFailure(
      code: failure.code,
      message: failure.message,
      retryable: failure.retryable,
      correlationId: failure.correlationId ?? request.correlationId,
    ),
  );

  FamilyInvitationGatewayFailed _failure(
    FamilyInvitationRequest request, {
    required FamilyInvitationFailureReason reason,
    required ApErrorCode code,
    required String message,
    bool retryable = false,
  }) => FamilyInvitationGatewayFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable: retryable,
      correlationId: request.correlationId,
    ),
  );

  static FamilyInvitationReceipt? _receipt(Map<String, Object?>? body) {
    if (body == null) {
      return null;
    }
    final Object? inviteId = body['invite_id'];
    final Object? familyId = body['family_id'];
    final Object? roleValue = body['requested_role'];
    final Object? state = body['state'];
    final Object? expiresAtValue = body['expires_at'];
    final Object? version = body['version'];
    final Object? childIdsValue = body['child_profile_ids'];
    final DateTime? expiresAt = expiresAtValue is String
        ? DateTime.tryParse(expiresAtValue)?.toUtc()
        : null;
    final FamilyInviteRole? role = switch (roleValue) {
      'FAMILY_ADMIN' => FamilyInviteRole.familyAdmin,
      'CAREGIVER' => FamilyInviteRole.caregiver,
      _ => null,
    };
    final List<String>? childIds = childIdsValue == null
        ? <String>[]
        : childIdsValue is List &&
              childIdsValue.every(
                (Object? value) =>
                    value is String && _uuidPattern.hasMatch(value),
              )
        ? childIdsValue.cast<String>()
        : null;
    if (inviteId is! String ||
        !_uuidPattern.hasMatch(inviteId) ||
        familyId is! String ||
        !_uuidPattern.hasMatch(familyId) ||
        role == null ||
        state != 'PENDING' ||
        expiresAt == null ||
        version is! int ||
        version < 1 ||
        childIds == null) {
      return null;
    }
    return FamilyInvitationReceipt(
      inviteId: inviteId,
      familyId: familyId,
      role: role,
      childProfileIds: List<String>.unmodifiable(childIds),
      expiresAtUtc: expiresAt,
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

final class RuntimeConfiguredFamilyInvitationGateway
    implements FamilyInvitationGateway {
  RuntimeConfiguredFamilyInvitationGateway({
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
  Future<CoreApiFamilyInvitationGateway>? _gateway;

  @override
  Future<FamilyInvitationGatewayResult> create(
    FamilyInvitationRequest request,
  ) async {
    try {
      final CoreApiFamilyInvitationGateway gateway = await (_gateway ??=
          _buildGateway());
      return await gateway.create(request);
    } on Object {
      _gateway = null;
      return FamilyInvitationGatewayFailed(
        reason: FamilyInvitationFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'family-invite-runtime-composition-invalid',
          retryable: false,
          correlationId: request.correlationId,
        ),
      );
    }
  }

  Future<CoreApiFamilyInvitationGateway> _buildGateway() async {
    final ApRuntimeConfig config = await _configLoader.load();
    _validator.validate(config);
    return CoreApiFamilyInvitationGateway(
      client: ApJsonApiClient(
        baseUrl: config.endpoint.apiBaseUrl,
        authInterceptor: ApBearerAuthInterceptor(_tokenProvider),
        transport: _transportFactory(),
      ),
    );
  }
}

final class SyntheticFamilyInvitationGateway
    implements FamilyInvitationGateway {
  const SyntheticFamilyInvitationGateway({
    this.latency = const Duration(milliseconds: 180),
  });

  final Duration latency;

  @override
  Future<FamilyInvitationGatewayResult> create(
    FamilyInvitationRequest request,
  ) async {
    await Future<void>.delayed(latency);
    return FamilyInvitationGatewaySucceeded(
      FamilyInvitationReceipt(
        inviteId: '70000000-0000-4000-8000-000000000038',
        familyId: request.familyId,
        role: request.role,
        childProfileIds: request.childProfileIds,
        expiresAtUtc: DateTime.utc(2027, 7, 20, 13),
        version: 1,
      ),
    );
  }
}
