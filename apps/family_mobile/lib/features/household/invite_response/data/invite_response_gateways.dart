import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/household/family_invitation/domain/family_invitation.dart';
import 'package:family_mobile/features/household/invite_response/domain/invite_response.dart';

final class CoreApiInviteResponseGateway implements InviteResponseGateway {
  const CoreApiInviteResponseGateway({required ApApiClient client})
    : _client = client;

  final ApApiClient _client;

  @override
  Future<InviteResponseLoadResult> load(
    InviteResponseLoadRequest request,
  ) async {
    if (!_validContext(request.context)) {
      return _loadFailure(
        request,
        InviteResponseFailureReason.malformedProjection,
        ApErrorCode.validation,
        'invite-response-context-invalid',
      );
    }
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.get,
        path: '/v1/family-invites/${request.context.inviteId}',
        correlationId: request.correlationId,
        headers: <String, String>{
          'X-Invite-Proof': request.context.inviteProof,
        },
      ),
    );
    return switch (result) {
      ApSuccess<ApApiResponse<Object?>>(:final value) => _mapLoadResponse(
        request,
        value,
      ),
      ApFailed<ApApiResponse<Object?>>(:final failure) =>
        InviteResponseLoadFailed(
          reason: _clientReason(failure),
          failure: _withCorrelation(failure, request.correlationId),
        ),
    };
  }

  @override
  Future<InviteResponseCommandResult> respond(
    InviteResponseCommandRequest request,
  ) async {
    if (!_validContext(request.context) ||
        !_uuidPattern.hasMatch(request.expectedFamilyId)) {
      return _commandFailure(
        request,
        InviteResponseFailureReason.malformedProjection,
        ApErrorCode.validation,
        'invite-response-command-invalid',
      );
    }
    final String action = switch (request.decision) {
      InviteResponseDecision.accept => 'accept',
      InviteResponseDecision.decline => 'decline',
    };
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.post,
        path: '/v1/family-invites/${request.context.inviteId}/$action',
        correlationId: request.correlationId,
        idempotencyKey: request.idempotencyKey,
        headers: <String, String>{
          'X-Invite-Proof': request.context.inviteProof,
        },
      ),
    );
    return switch (result) {
      ApSuccess<ApApiResponse<Object?>>(:final value) => _mapCommandResponse(
        request,
        value,
      ),
      ApFailed<ApApiResponse<Object?>>(:final failure) =>
        InviteResponseCommandFailed(
          reason: _clientReason(failure),
          failure: _withCorrelation(failure, request.correlationId),
        ),
    };
  }

  InviteResponseLoadResult _mapLoadResponse(
    InviteResponseLoadRequest request,
    ApApiResponse<Object?> response,
  ) {
    if (response.statusCode == 200) {
      final InviteResponseSnapshot? snapshot = _invite(response.body);
      if (snapshot != null && snapshot.inviteId == request.context.inviteId) {
        return InviteResponseLoadSucceeded(snapshot);
      }
      return _loadFailure(
        request,
        InviteResponseFailureReason.malformedProjection,
        ApErrorCode.unknown,
        'invite-response-preview-invalid',
      );
    }
    final _InviteMappedFailure mapped = _httpFailure(
      response.statusCode,
      _errorCode(response.body),
    );
    return _loadFailure(
      request,
      mapped.reason,
      mapped.code,
      _errorCode(response.body) ?? 'invite-response-preview-rejected',
      retryable: mapped.retryable,
    );
  }

  InviteResponseCommandResult _mapCommandResponse(
    InviteResponseCommandRequest request,
    ApApiResponse<Object?> response,
  ) {
    if (response.statusCode == 200) {
      if (request.decision == InviteResponseDecision.decline) {
        final InviteResponseSnapshot? snapshot = _invite(response.body);
        if (snapshot != null &&
            snapshot.inviteId == request.context.inviteId &&
            snapshot.familyId == request.expectedFamilyId &&
            snapshot.state == InviteResponseState.declined) {
          return InviteResponseCommandSucceeded(
            InviteResponseReceipt(
              inviteId: snapshot.inviteId,
              familyId: snapshot.familyId,
              decision: request.decision,
              version: snapshot.version,
              authorizationVersion: null,
            ),
          );
        }
      } else {
        final Map<String, Object?>? body = _strictObject(
          response.body,
          _memberFields,
        );
        final Object? memberId = body?['member_id'];
        final Object? familyId = body?['family_id'];
        final Object? accountId = body?['account_id'];
        final Object? status = body?['status'];
        final Object? version = body?['version'];
        final Object? authorizationVersion = body?['authorization_version'];
        if (memberId is String &&
            _uuidPattern.hasMatch(memberId) &&
            familyId == request.expectedFamilyId &&
            accountId is String &&
            _uuidPattern.hasMatch(accountId) &&
            status == 'ACTIVE' &&
            version is int &&
            version >= 1 &&
            authorizationVersion is int &&
            authorizationVersion >= 1) {
          return InviteResponseCommandSucceeded(
            InviteResponseReceipt(
              inviteId: request.context.inviteId,
              familyId: familyId as String,
              decision: request.decision,
              version: version,
              authorizationVersion: authorizationVersion,
            ),
          );
        }
      }
      return _commandFailure(
        request,
        InviteResponseFailureReason.malformedProjection,
        ApErrorCode.unknown,
        'invite-response-command-response-invalid',
      );
    }
    final _InviteMappedFailure mapped = _httpFailure(
      response.statusCode,
      _errorCode(response.body),
    );
    return _commandFailure(
      request,
      mapped.reason,
      mapped.code,
      _errorCode(response.body) ?? 'invite-response-command-rejected',
      retryable: mapped.retryable,
    );
  }

  static InviteResponseSnapshot? _invite(Object? value) {
    final Map<String, Object?>? body = _strictObject(value, _inviteFields);
    final Object? inviteId = body?['invite_id'];
    final Object? familyId = body?['family_id'];
    final FamilyInviteRole? role = switch (body?['requested_role']) {
      'FAMILY_ADMIN' => FamilyInviteRole.familyAdmin,
      'CAREGIVER' => FamilyInviteRole.caregiver,
      _ => null,
    };
    final InviteResponseState? state = switch (body?['state']) {
      'PENDING' => InviteResponseState.pending,
      'ACCEPTED' => InviteResponseState.accepted,
      'DECLINED' => InviteResponseState.declined,
      'REVOKED' => InviteResponseState.revoked,
      'EXPIRED' => InviteResponseState.expired,
      _ => null,
    };
    final DateTime? expiresAt = body?['expires_at'] is String
        ? DateTime.tryParse(body!['expires_at']! as String)?.toUtc()
        : null;
    final Object? version = body?['version'];
    final Object? childIdsValue = body?['child_profile_ids'];
    final List<String>? childIds = childIdsValue == null
        ? <String>[]
        : childIdsValue is List &&
              childIdsValue.every(
                (Object? item) => item is String && _uuidPattern.hasMatch(item),
              )
        ? childIdsValue.cast<String>()
        : null;
    if (inviteId is! String ||
        !_uuidPattern.hasMatch(inviteId) ||
        familyId is! String ||
        !_uuidPattern.hasMatch(familyId) ||
        role == null ||
        state == null ||
        expiresAt == null ||
        version is! int ||
        version < 1 ||
        childIds == null ||
        childIds.toSet().length != childIds.length) {
      return null;
    }
    return InviteResponseSnapshot(
      inviteId: inviteId,
      familyId: familyId,
      role: role,
      childProfileIds: List<String>.unmodifiable(childIds),
      state: state,
      expiresAtUtc: expiresAt,
      version: version,
    );
  }

  static _InviteMappedFailure _httpFailure(int statusCode, String? errorCode) {
    if (errorCode == 'FAMILY_INVITE_EXPIRED') {
      return const _InviteMappedFailure(
        InviteResponseFailureReason.expired,
        ApErrorCode.authorization,
      );
    }
    if (errorCode == 'FAMILY_INVITE_REVOKED') {
      return const _InviteMappedFailure(
        InviteResponseFailureReason.revoked,
        ApErrorCode.authorization,
      );
    }
    if (errorCode == 'FAMILY_INVITE_ALREADY_USED') {
      return const _InviteMappedFailure(
        InviteResponseFailureReason.alreadyUsed,
        ApErrorCode.conflict,
      );
    }
    if (errorCode == 'FAMILY_MEMBER_LIMIT') {
      return const _InviteMappedFailure(
        InviteResponseFailureReason.memberLimit,
        ApErrorCode.conflict,
      );
    }
    if (errorCode == 'IDEMPOTENCY_KEY_REUSED') {
      return const _InviteMappedFailure(
        InviteResponseFailureReason.idempotencyConflict,
        ApErrorCode.conflict,
      );
    }
    if (errorCode == 'AUDIT_WRITE_FAILED') {
      return const _InviteMappedFailure(
        InviteResponseFailureReason.auditFailed,
        ApErrorCode.unavailable,
      );
    }
    if (statusCode == 401) {
      return const _InviteMappedFailure(
        InviteResponseFailureReason.sessionExpired,
        ApErrorCode.authorization,
      );
    }
    if (statusCode == 403 || errorCode == 'FAMILY_ACCESS_DENIED') {
      return const _InviteMappedFailure(
        InviteResponseFailureReason.accessDenied,
        ApErrorCode.authorization,
      );
    }
    if (statusCode == 410) {
      return const _InviteMappedFailure(
        InviteResponseFailureReason.expired,
        ApErrorCode.authorization,
      );
    }
    if (statusCode == 408 ||
        statusCode == 425 ||
        statusCode == 502 ||
        statusCode == 504) {
      return const _InviteMappedFailure(
        InviteResponseFailureReason.timeout,
        ApErrorCode.timeout,
        retryable: true,
      );
    }
    if (statusCode >= 500) {
      return const _InviteMappedFailure(
        InviteResponseFailureReason.unavailable,
        ApErrorCode.unavailable,
        retryable: true,
      );
    }
    return const _InviteMappedFailure(
      InviteResponseFailureReason.unknown,
      ApErrorCode.unknown,
    );
  }

  static InviteResponseFailureReason _clientReason(ApFailure failure) =>
      switch (failure.code) {
        ApErrorCode.offline => InviteResponseFailureReason.offline,
        ApErrorCode.timeout => InviteResponseFailureReason.timeout,
        ApErrorCode.authorization => InviteResponseFailureReason.sessionExpired,
        ApErrorCode.conflict => InviteResponseFailureReason.alreadyUsed,
        ApErrorCode.unavailable => InviteResponseFailureReason.unavailable,
        ApErrorCode.validation =>
          InviteResponseFailureReason.malformedProjection,
        ApErrorCode.unknown => InviteResponseFailureReason.unknown,
      };

  static bool _validContext(InviteResponseContext context) =>
      _uuidPattern.hasMatch(context.inviteId) &&
      context.inviteProof.length >= 32 &&
      context.inviteProof.length <= 512;

  static String? _errorCode(Object? value) {
    final Map<String, Object?>? body = _objectMap(value);
    return body?['code'] is String ? body!['code']! as String : null;
  }

  static Map<String, Object?>? _strictObject(
    Object? value,
    Set<String> allowed,
  ) {
    final Map<String, Object?>? body = _objectMap(value);
    if (body == null || body.keys.any((String key) => !allowed.contains(key))) {
      return null;
    }
    return body;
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

  static ApFailure _withCorrelation(
    ApFailure failure,
    ApCorrelationId correlationId,
  ) => ApFailure(
    code: failure.code,
    message: failure.message,
    retryable: failure.retryable,
    correlationId: failure.correlationId ?? correlationId,
  );

  static InviteResponseLoadFailed _loadFailure(
    InviteResponseLoadRequest request,
    InviteResponseFailureReason reason,
    ApErrorCode code,
    String message, {
    bool retryable = false,
  }) => InviteResponseLoadFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable: retryable,
      correlationId: request.correlationId,
    ),
  );

  static InviteResponseCommandFailed _commandFailure(
    InviteResponseCommandRequest request,
    InviteResponseFailureReason reason,
    ApErrorCode code,
    String message, {
    bool retryable = false,
  }) => InviteResponseCommandFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable: retryable,
      correlationId: request.correlationId,
    ),
  );

  static const Set<String> _inviteFields = <String>{
    'invite_id',
    'family_id',
    'requested_role',
    'child_profile_ids',
    'state',
    'expires_at',
    'version',
  };
  static const Set<String> _memberFields = <String>{
    'member_id',
    'family_id',
    'account_id',
    'role',
    'status',
    'child_profile_ids',
    'version',
    'authorization_version',
  };
  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-'
    r'[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  );
}

final class RuntimeConfiguredInviteResponseGateway
    implements InviteResponseGateway {
  RuntimeConfiguredInviteResponseGateway({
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
  Future<CoreApiInviteResponseGateway>? _gateway;

  @override
  Future<InviteResponseLoadResult> load(
    InviteResponseLoadRequest request,
  ) async {
    try {
      return await (await (_gateway ??= _buildGateway())).load(request);
    } on Object {
      _gateway = null;
      return InviteResponseLoadFailed(
        reason: InviteResponseFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'invite-response-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }

  @override
  Future<InviteResponseCommandResult> respond(
    InviteResponseCommandRequest request,
  ) async {
    try {
      return await (await (_gateway ??= _buildGateway())).respond(request);
    } on Object {
      _gateway = null;
      return InviteResponseCommandFailed(
        reason: InviteResponseFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'invite-response-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }

  Future<CoreApiInviteResponseGateway> _buildGateway() async {
    final ApRuntimeConfig config = await _configLoader.load();
    _validator.validate(config);
    return CoreApiInviteResponseGateway(
      client: ApJsonApiClient(
        baseUrl: config.endpoint.apiBaseUrl,
        authInterceptor: ApBearerAuthInterceptor(_tokenProvider),
        transport: _transportFactory(),
      ),
    );
  }
}

final class SyntheticInviteResponseGateway implements InviteResponseGateway {
  const SyntheticInviteResponseGateway({
    this.latency = const Duration(milliseconds: 160),
  });

  final Duration latency;

  @override
  Future<InviteResponseLoadResult> load(
    InviteResponseLoadRequest request,
  ) async {
    await Future<void>.delayed(latency);
    return InviteResponseLoadSucceeded(
      InviteResponseSnapshot(
        inviteId: request.context.inviteId,
        familyId: '76000000-0000-4000-8000-000000000009',
        role: FamilyInviteRole.caregiver,
        childProfileIds: const <String>['71000000-0000-4000-8000-000000000040'],
        state: InviteResponseState.pending,
        expiresAtUtc: DateTime.utc(2027, 7, 20, 20),
        version: 1,
      ),
    );
  }

  @override
  Future<InviteResponseCommandResult> respond(
    InviteResponseCommandRequest request,
  ) async {
    await Future<void>.delayed(latency);
    return InviteResponseCommandSucceeded(
      InviteResponseReceipt(
        inviteId: request.context.inviteId,
        familyId: request.expectedFamilyId,
        decision: request.decision,
        version: 2,
        authorizationVersion: request.decision == InviteResponseDecision.accept
            ? 1
            : null,
      ),
    );
  }
}

final class _InviteMappedFailure {
  const _InviteMappedFailure(this.reason, this.code, {this.retryable = false});

  final InviteResponseFailureReason reason;
  final ApErrorCode code;
  final bool retryable;
}
