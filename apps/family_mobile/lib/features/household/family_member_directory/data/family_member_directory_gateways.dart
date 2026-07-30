import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/household/family_member_directory/domain/family_member_directory.dart';

/// Reads the additive OpenAPI 1.2 Household directory projection.
final class CoreApiFamilyMemberDirectoryGateway
    implements FamilyMemberDirectoryGateway {
  const CoreApiFamilyMemberDirectoryGateway({
    required ApApiClient client,
    DateTime Function()? clock,
  }) : _client = client,
       _clock = clock ?? _utcNow;

  final ApApiClient _client;
  final DateTime Function() _clock;

  @override
  Future<FamilyMemberDirectoryGatewayResult> load(
    FamilyMemberDirectoryRequest request,
  ) async {
    if (!_uuidPattern.hasMatch(request.familyId) ||
        !_uuidPattern.hasMatch(request.currentAccountId)) {
      return _failure(
        request,
        reason: FamilyMemberDirectoryFailureReason.malformedProjection,
        code: ApErrorCode.validation,
        message: 'family-member-directory-context-invalid',
      );
    }
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.get,
        path: '/v1/families/${request.familyId}/directory',
        correlationId: request.correlationId,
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

  FamilyMemberDirectoryGatewayResult _mapResponse(
    FamilyMemberDirectoryRequest request,
    ApApiResponse<Object?> response,
  ) {
    final Map<String, Object?>? errorBody = _objectMap(response.body);
    final String? errorCode = errorBody?['code'] is String
        ? errorBody!['code']! as String
        : null;
    if (response.statusCode == 200) {
      final Map<String, Object?>? directory = _objectMap(response.body);
      final List<FamilyMemberSummary>? members = _members(
        directory?['members'],
        request,
      );
      final List<PendingFamilyInvitationSummary>? invitations = _invitations(
        directory?['pending_invitations'],
      );
      final Object? familyId = directory?['family_id'];
      final Object? canInvite = directory?['can_invite'];
      if (members == null || members.isEmpty) {
        return _failure(
          request,
          reason: FamilyMemberDirectoryFailureReason.malformedProjection,
          code: ApErrorCode.unknown,
          message: 'family-member-directory-response-invalid',
        );
      }
      if (invitations == null ||
          familyId != request.familyId ||
          canInvite is! bool) {
        return _failure(
          request,
          reason: FamilyMemberDirectoryFailureReason.malformedProjection,
          code: ApErrorCode.unknown,
          message: 'family-member-directory-response-invalid',
        );
      }
      return FamilyMemberDirectoryGatewaySucceeded(
        FamilyMemberDirectorySnapshot(
          familyId: request.familyId,
          members: List<FamilyMemberSummary>.unmodifiable(members),
          pendingInvitations: List<PendingFamilyInvitationSummary>.unmodifiable(
            invitations,
          ),
          updatedAtUtc: _clock().toUtc(),
          canInvite: canInvite,
          selfOnly: members.length == 1 && members.single.isCurrentAccount,
          completeness: FamilyMemberDirectoryCompleteness.complete,
        ),
      );
    }
    if (response.statusCode == 401) {
      return _failure(
        request,
        reason: FamilyMemberDirectoryFailureReason.sessionExpired,
        code: ApErrorCode.authorization,
        message: errorCode ?? 'family-member-directory-session-expired',
      );
    }
    if (response.statusCode == 403) {
      return _failure(
        request,
        reason: FamilyMemberDirectoryFailureReason.accessDenied,
        code: ApErrorCode.authorization,
        message: errorCode ?? 'family-member-directory-access-denied',
      );
    }
    if (response.statusCode == 408 ||
        response.statusCode == 425 ||
        response.statusCode == 502 ||
        response.statusCode == 504) {
      return _failure(
        request,
        reason: FamilyMemberDirectoryFailureReason.timeout,
        code: ApErrorCode.timeout,
        message: errorCode ?? 'family-member-directory-timeout',
        retryable: true,
      );
    }
    if (response.statusCode >= 500) {
      return _failure(
        request,
        reason: FamilyMemberDirectoryFailureReason.unavailable,
        code: ApErrorCode.unavailable,
        message: errorCode ?? 'family-member-directory-unavailable',
        retryable: true,
      );
    }
    return _failure(
      request,
      reason: FamilyMemberDirectoryFailureReason.unknown,
      code: ApErrorCode.unknown,
      message: errorCode ?? 'family-member-directory-rejected',
    );
  }

  FamilyMemberDirectoryGatewayResult _mapClientFailure(
    FamilyMemberDirectoryRequest request,
    ApFailure failure,
  ) => FamilyMemberDirectoryGatewayFailed(
    reason: switch (failure.code) {
      ApErrorCode.offline => FamilyMemberDirectoryFailureReason.offline,
      ApErrorCode.timeout => FamilyMemberDirectoryFailureReason.timeout,
      ApErrorCode.authorization =>
        FamilyMemberDirectoryFailureReason.sessionExpired,
      ApErrorCode.unavailable => FamilyMemberDirectoryFailureReason.unavailable,
      ApErrorCode.conflict ||
      ApErrorCode.validation ||
      ApErrorCode.unknown => FamilyMemberDirectoryFailureReason.unknown,
    },
    failure: ApFailure(
      code: failure.code,
      message: failure.message,
      retryable: failure.retryable,
      correlationId: failure.correlationId ?? request.correlationId,
    ),
  );

  List<FamilyMemberSummary>? _members(
    Object? body,
    FamilyMemberDirectoryRequest request,
  ) {
    if (body is! List) {
      return null;
    }
    final List<FamilyMemberSummary> members = <FamilyMemberSummary>[];
    for (final Object? value in body) {
      final Map<String, Object?>? row = _objectMap(value);
      if (row == null) {
        return null;
      }
      final Object? memberId = row['member_id'];
      final Object? familyId = row['family_id'];
      final Object? accountId = row['account_id'];
      final FamilyMemberRole? role = FamilyMemberRole.fromContractValue(
        row['role'],
      );
      final Object? status = row['status'];
      final Object? displayName = row['display_name'];
      final Object? version = row['version'];
      final Object? authorizationVersion = row['authorization_version'];
      final Object? childIds = row['child_profile_ids'];
      if (memberId is! String ||
          !_uuidPattern.hasMatch(memberId) ||
          familyId != request.familyId ||
          accountId is! String ||
          !_uuidPattern.hasMatch(accountId) ||
          role == null ||
          status != 'ACTIVE' ||
          (displayName != null &&
              (displayName is! String || displayName.length > 120)) ||
          version is! int ||
          version < 1 ||
          authorizationVersion is! int ||
          authorizationVersion < 1 ||
          (childIds != null &&
              (childIds is! List ||
                  !childIds.every(
                    (Object? id) => id is String && _uuidPattern.hasMatch(id),
                  )))) {
        return null;
      }
      members.add(
        FamilyMemberSummary(
          memberId: memberId,
          accountId: accountId,
          role: role,
          version: version,
          authorizationVersion: authorizationVersion,
          isCurrentAccount: accountId == request.currentAccountId,
          displayName: displayName as String?,
        ),
      );
    }
    if (members
            .map((FamilyMemberSummary item) => item.memberId)
            .toSet()
            .length !=
        members.length) {
      return null;
    }
    return members;
  }

  List<PendingFamilyInvitationSummary>? _invitations(Object? body) {
    if (body is! List) {
      return null;
    }
    final List<PendingFamilyInvitationSummary> invitations =
        <PendingFamilyInvitationSummary>[];
    for (final Object? value in body) {
      final Map<String, Object?>? row = _objectMap(value);
      final Object? inviteId = row?['invite_id'];
      final Object? maskedRecipient = row?['masked_recipient'];
      final FamilyMemberRole? role = FamilyMemberRole.fromContractValue(
        row?['requested_role'],
      );
      final Object? state = row?['state'];
      final Object? expiresAt = row?['expires_at'];
      final Object? version = row?['version'];
      final DateTime? parsedExpiry = expiresAt is String
          ? DateTime.tryParse(expiresAt)?.toUtc()
          : null;
      if (inviteId is! String ||
          !_uuidPattern.hasMatch(inviteId) ||
          maskedRecipient is! String ||
          maskedRecipient.isEmpty ||
          maskedRecipient.length > 96 ||
          role == null ||
          role == FamilyMemberRole.accountOwner ||
          state != 'PENDING' ||
          parsedExpiry == null ||
          version is! int ||
          version < 1) {
        return null;
      }
      invitations.add(
        PendingFamilyInvitationSummary(
          inviteId: inviteId,
          maskedRecipient: maskedRecipient,
          role: role,
          expiresAtUtc: parsedExpiry,
          version: version,
        ),
      );
    }
    return invitations;
  }

  FamilyMemberDirectoryGatewayFailed _failure(
    FamilyMemberDirectoryRequest request, {
    required FamilyMemberDirectoryFailureReason reason,
    required ApErrorCode code,
    required String message,
    bool retryable = false,
  }) => FamilyMemberDirectoryGatewayFailed(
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

  static DateTime _utcNow() => DateTime.now().toUtc();
}

final class RuntimeConfiguredFamilyMemberDirectoryGateway
    implements FamilyMemberDirectoryGateway {
  RuntimeConfiguredFamilyMemberDirectoryGateway({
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
  Future<CoreApiFamilyMemberDirectoryGateway>? _gateway;

  @override
  Future<FamilyMemberDirectoryGatewayResult> load(
    FamilyMemberDirectoryRequest request,
  ) async {
    try {
      final CoreApiFamilyMemberDirectoryGateway gateway = await (_gateway ??=
          _buildGateway());
      return await gateway.load(request);
    } on Object {
      _gateway = null;
      return FamilyMemberDirectoryGatewayFailed(
        reason: FamilyMemberDirectoryFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'family-member-directory-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }

  Future<CoreApiFamilyMemberDirectoryGateway> _buildGateway() async {
    final ApRuntimeConfig config = await _configLoader.load();
    _validator.validate(config);
    return CoreApiFamilyMemberDirectoryGateway(
      client: ApJsonApiClient(
        baseUrl: config.endpoint.apiBaseUrl,
        authInterceptor: ApBearerAuthInterceptor(_tokenProvider),
        transport: _transportFactory(),
      ),
    );
  }
}

final class SyntheticFamilyMemberDirectoryGateway
    implements FamilyMemberDirectoryGateway {
  const SyntheticFamilyMemberDirectoryGateway({
    this.latency = const Duration(milliseconds: 180),
  });

  final Duration latency;

  @override
  Future<FamilyMemberDirectoryGatewayResult> load(
    FamilyMemberDirectoryRequest request,
  ) async {
    await Future<void>.delayed(latency);
    return FamilyMemberDirectoryGatewaySucceeded(
      FamilyMemberDirectorySnapshot(
        familyId: request.familyId,
        members: <FamilyMemberSummary>[
          FamilyMemberSummary(
            memberId: '72000000-0000-4000-8000-000000000037',
            accountId: request.currentAccountId,
            role: FamilyMemberRole.accountOwner,
            version: 2,
            authorizationVersion: 2,
            isCurrentAccount: true,
            displayName: 'Bạn',
          ),
          const FamilyMemberSummary(
            memberId: '72000000-0000-4000-8000-000000000038',
            accountId: '73000000-0000-4000-8000-000000000038',
            role: FamilyMemberRole.familyAdmin,
            version: 1,
            authorizationVersion: 1,
            isCurrentAccount: false,
            displayName: 'Mai An',
          ),
        ],
        pendingInvitations: <PendingFamilyInvitationSummary>[
          PendingFamilyInvitationSummary(
            inviteId: '74000000-0000-4000-8000-000000000037',
            maskedRecipient: 'min***@example.test',
            role: FamilyMemberRole.caregiver,
            expiresAtUtc: _syntheticExpiry,
            version: 1,
          ),
        ],
        updatedAtUtc: _syntheticUpdatedAt,
        canInvite: true,
        selfOnly: false,
        completeness: FamilyMemberDirectoryCompleteness.complete,
      ),
    );
  }

  static final DateTime _syntheticUpdatedAt = DateTime.utc(2027, 7, 20, 10, 30);
  static final DateTime _syntheticExpiry = DateTime.utc(2027, 7, 20, 13);
}
