import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/identity/authentication_methods/domain/authentication_methods.dart';

final class CoreApiAuthenticationMethodsGateway
    implements AuthenticationMethodsGateway {
  CoreApiAuthenticationMethodsGateway({
    required ApApiClient client,
    DateTime Function()? clock,
  }) : _client = client,
       _clock = clock ?? _utcNow;

  final ApApiClient _client;
  final DateTime Function() _clock;

  @override
  Future<AuthenticationMethodsLoadResult> load(
    AuthenticationMethodsLoadRequest request,
  ) async {
    final ApResult<ApApiResponse<Object?>> meResult = await _client
        .send<Object?>(
          ApApiRequest(
            method: ApHttpMethod.get,
            path: '/v1/me',
            correlationId: request.correlationId,
          ),
        );
    final _AdultProjection adult;
    switch (meResult) {
      case ApSuccess<ApApiResponse<Object?>>(:final value):
        if (value.statusCode != 200) {
          return _loadHttpFailure(request, value);
        }
        final _AdultProjection? parsed = _adult(value.body);
        if (parsed == null) {
          return _loadFailure(
            request,
            AuthenticationMethodsFailureReason.malformedProjection,
            ApErrorCode.unknown,
            'authentication-methods-account-invalid',
          );
        }
        adult = parsed;
      case ApFailed<ApApiResponse<Object?>>(:final failure):
        return AuthenticationMethodsLoadFailed(
          reason: _mapClientFailure(failure),
          failure: _withCorrelation(failure, request.correlationId),
        );
    }

    if (adult.status != AdultIdentityStatus.active) {
      return _loadFailure(
        request,
        AuthenticationMethodsFailureReason.accountUnavailable,
        ApErrorCode.authorization,
        'authentication-methods-account-unavailable',
      );
    }

    final ApResult<ApApiResponse<Object?>> permissionsResult = await _client
        .send<Object?>(
          ApApiRequest(
            method: ApHttpMethod.get,
            path: '/v1/me/permissions',
            correlationId: request.correlationId,
          ),
        );
    final _FactorPermissionProjection permission;
    switch (permissionsResult) {
      case ApSuccess<ApApiResponse<Object?>>(:final value):
        if (value.statusCode != 200) {
          return _loadHttpFailure(request, value);
        }
        final _FactorPermissionProjection? parsed = _factorPermission(
          value.body,
        );
        if (parsed == null) {
          return _loadFailure(
            request,
            AuthenticationMethodsFailureReason.malformedProjection,
            ApErrorCode.unknown,
            'authentication-methods-permission-invalid',
          );
        }
        permission = parsed;
      case ApFailed<ApApiResponse<Object?>>(:final failure):
        return AuthenticationMethodsLoadFailed(
          reason: _mapClientFailure(failure),
          failure: _withCorrelation(failure, request.correlationId),
        );
    }

    return AuthenticationMethodsLoadSucceeded(
      AuthenticationMethodsSnapshot(
        accountId: adult.accountId,
        accountVersion: adult.version,
        authorizationVersion: adult.authorizationVersion,
        status: adult.status,
        permission: permission.permission,
        policyVersion: permission.policyVersion,
        updatedAtUtc: _clock().toUtc(),
      ),
    );
  }

  @override
  Future<AddAuthenticationFactorResult> addFactor(
    AddAuthenticationFactorRequest request,
  ) async {
    if (!_uuidPattern.hasMatch(request.expectedAccountId) ||
        !_uuidPattern.hasMatch(request.stepUpIntentId) ||
        request.expectedVersion < 1) {
      return _addFailure(
        request,
        AuthenticationMethodsFailureReason.malformedProjection,
        ApErrorCode.validation,
        'authentication-methods-command-invalid',
      );
    }
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.post,
        path: '/v1/me/authentication-factors',
        correlationId: request.correlationId,
        idempotencyKey: request.idempotencyKey,
        body: <String, Object?>{
          'expected_version': request.expectedVersion,
          'factor_type': request.factorType.contractValue,
          'step_up_intent_id': request.stepUpIntentId,
        },
      ),
    );
    return switch (result) {
      ApSuccess<ApApiResponse<Object?>>(:final value) => _mapAddResponse(
        request,
        value,
      ),
      ApFailed<ApApiResponse<Object?>>(:final failure) =>
        AddAuthenticationFactorFailed(
          reason: _mapClientFailure(failure),
          failure: _withCorrelation(failure, request.correlationId),
        ),
    };
  }

  AddAuthenticationFactorResult _mapAddResponse(
    AddAuthenticationFactorRequest request,
    ApApiResponse<Object?> response,
  ) {
    if (response.statusCode == 201) {
      final Map<String, Object?>? body = _strictObject(
        response.body,
        _versionedResultFields,
      );
      final Object? resourceId = body?['resource_id'];
      final Object? version = body?['version'];
      final Object? authorizationVersion = body?['authorization_version'];
      if (resourceId is String &&
          resourceId == request.expectedAccountId &&
          version is int &&
          version == request.expectedVersion + 1 &&
          authorizationVersion is int &&
          authorizationVersion >= 1) {
        return AddAuthenticationFactorSucceeded(
          AuthenticationFactorChangeReceipt(
            resourceId: resourceId,
            version: version,
            authorizationVersion: authorizationVersion,
            factorType: request.factorType,
          ),
        );
      }
      return _addFailure(
        request,
        AuthenticationMethodsFailureReason.malformedProjection,
        ApErrorCode.unknown,
        'authentication-methods-receipt-invalid',
      );
    }
    final _MappedFailure mapped = _mapHttpFailure(
      response.statusCode,
      _errorCode(response.body),
    );
    return _addFailure(
      request,
      mapped.reason,
      mapped.code,
      _errorCode(response.body) ?? 'authentication-methods-command-rejected',
      retryable: mapped.retryable,
    );
  }

  static _AdultProjection? _adult(Object? value) {
    final Map<String, Object?>? body = _strictObject(value, _adultFields);
    final Object? accountId = body?['account_id'];
    final Object? authorizationVersion = body?['authorization_version'];
    final Object? displayName = body?['display_name'];
    final Object? locale = body?['locale'];
    final AdultIdentityStatus? status = AdultIdentityStatus.fromContractValue(
      body?['status'],
    );
    final Object? version = body?['version'];
    if (accountId is! String ||
        !_uuidPattern.hasMatch(accountId) ||
        authorizationVersion is! int ||
        authorizationVersion < 1 ||
        (displayName != null &&
            (displayName is! String || displayName.length > 120)) ||
        (locale != null && (locale is! String || locale.length > 16)) ||
        status == null ||
        version is! int ||
        version < 1) {
      return null;
    }
    return _AdultProjection(
      accountId: accountId,
      authorizationVersion: authorizationVersion,
      status: status,
      version: version,
    );
  }

  static _FactorPermissionProjection? _factorPermission(Object? value) {
    final Map<String, Object?>? body = _strictObject(
      value,
      _permissionProjectionFields,
    );
    final Object? policyVersion = body?['policy_version'];
    final Object? rawPermissions = body?['permissions'];
    if (policyVersion is! String ||
        policyVersion != 'IH-SEC-1.0.0' ||
        rawPermissions is! List) {
      return null;
    }
    final List<Map<String, Object?>> permissions = <Map<String, Object?>>[];
    for (final Object? item in rawPermissions) {
      final Map<String, Object?>? parsed = _strictObject(
        item,
        _permissionFields,
      );
      if (parsed == null ||
          parsed['command_id'] is! String ||
          (parsed['command_id']! as String).length > 100 ||
          parsed['decision'] is! String ||
          (parsed['guard'] != null &&
              (parsed['guard'] is! String ||
                  (parsed['guard']! as String).length > 300))) {
        return null;
      }
      permissions.add(parsed);
    }
    final List<Map<String, Object?>> factorPermissions = permissions
        .where(
          (Map<String, Object?> item) =>
              item['command_id'] == 'IH_IDENTITY_FACTOR_CHANGE',
        )
        .toList(growable: false);
    if (factorPermissions.length != 1) {
      return null;
    }
    final Map<String, Object?> factorPermission = factorPermissions.single;
    final Object? decision = factorPermission['decision'];
    final Object? guard = factorPermission['guard'];
    final FactorChangePermission permission = switch ((decision, guard)) {
      ('ALLOW', _) => FactorChangePermission.allowed,
      ('DENY', 'RECENT_AUTH_REQUIRED') =>
        FactorChangePermission.recentAuthenticationRequired,
      ('DENY', _) || ('LIMITED', _) => FactorChangePermission.denied,
      _ => FactorChangePermission.denied,
    };
    return _FactorPermissionProjection(
      policyVersion: policyVersion,
      permission: permission,
    );
  }

  static AuthenticationMethodsLoadFailed _loadHttpFailure(
    AuthenticationMethodsLoadRequest request,
    ApApiResponse<Object?> response,
  ) {
    final _MappedFailure mapped = _mapHttpFailure(
      response.statusCode,
      _errorCode(response.body),
    );
    return _loadFailure(
      request,
      mapped.reason,
      mapped.code,
      _errorCode(response.body) ?? 'authentication-methods-load-rejected',
      retryable: mapped.retryable,
    );
  }

  static _MappedFailure _mapHttpFailure(int statusCode, String? errorCode) {
    if (errorCode == 'AUTH_RECENT_LOGIN_REQUIRED') {
      return const _MappedFailure(
        AuthenticationMethodsFailureReason.recentAuthenticationRequired,
        ApErrorCode.authorization,
      );
    }
    if (statusCode == 401 || errorCode == 'SESSION_REVOKED') {
      return const _MappedFailure(
        AuthenticationMethodsFailureReason.sessionExpired,
        ApErrorCode.authorization,
      );
    }
    if (errorCode == 'AUTH_ACCOUNT_SUSPENDED' ||
        errorCode == 'AUTH_ACCOUNT_CONFLICT') {
      return const _MappedFailure(
        AuthenticationMethodsFailureReason.accountUnavailable,
        ApErrorCode.authorization,
      );
    }
    if (statusCode == 403 && errorCode != 'SERVICE_PERMISSION_DENIED') {
      return const _MappedFailure(
        AuthenticationMethodsFailureReason.accessDenied,
        ApErrorCode.authorization,
      );
    }
    if (errorCode == 'SERVICE_PERMISSION_DENIED') {
      return const _MappedFailure(
        AuthenticationMethodsFailureReason.unavailable,
        ApErrorCode.unavailable,
      );
    }
    if (errorCode == 'STALE_RESOURCE_VERSION') {
      return const _MappedFailure(
        AuthenticationMethodsFailureReason.staleVersion,
        ApErrorCode.conflict,
        retryable: true,
      );
    }
    if (errorCode == 'IDEMPOTENCY_KEY_REUSED') {
      return const _MappedFailure(
        AuthenticationMethodsFailureReason.idempotencyConflict,
        ApErrorCode.conflict,
      );
    }
    if (errorCode == 'RATE_LIMITED' || statusCode == 429) {
      return const _MappedFailure(
        AuthenticationMethodsFailureReason.rateLimited,
        ApErrorCode.timeout,
        retryable: true,
      );
    }
    if (errorCode == 'AUDIT_WRITE_FAILED') {
      return const _MappedFailure(
        AuthenticationMethodsFailureReason.auditFailed,
        ApErrorCode.unavailable,
        retryable: true,
      );
    }
    if (statusCode == 408 ||
        statusCode == 425 ||
        statusCode == 502 ||
        statusCode == 504) {
      return const _MappedFailure(
        AuthenticationMethodsFailureReason.timeout,
        ApErrorCode.timeout,
        retryable: true,
      );
    }
    if (statusCode >= 500) {
      return const _MappedFailure(
        AuthenticationMethodsFailureReason.unavailable,
        ApErrorCode.unavailable,
        retryable: true,
      );
    }
    if (statusCode == 400 || statusCode == 422) {
      return const _MappedFailure(
        AuthenticationMethodsFailureReason.malformedProjection,
        ApErrorCode.validation,
      );
    }
    return const _MappedFailure(
      AuthenticationMethodsFailureReason.unknown,
      ApErrorCode.unknown,
    );
  }

  static AuthenticationMethodsFailureReason _mapClientFailure(
    ApFailure failure,
  ) => switch (failure.code) {
    ApErrorCode.offline => AuthenticationMethodsFailureReason.offline,
    ApErrorCode.timeout => AuthenticationMethodsFailureReason.timeout,
    ApErrorCode.authorization =>
      AuthenticationMethodsFailureReason.sessionExpired,
    ApErrorCode.conflict => AuthenticationMethodsFailureReason.staleVersion,
    ApErrorCode.unavailable => AuthenticationMethodsFailureReason.unavailable,
    ApErrorCode.validation =>
      AuthenticationMethodsFailureReason.malformedProjection,
    ApErrorCode.unknown => AuthenticationMethodsFailureReason.unknown,
  };

  static Map<String, Object?>? _strictObject(
    Object? value,
    Set<String> fields,
  ) {
    if (value is! Map ||
        value.keys.any((Object? key) => key is! String) ||
        value.keys.cast<String>().any((String key) => !fields.contains(key))) {
      return null;
    }
    return <String, Object?>{
      for (final MapEntry<Object?, Object?> entry in value.entries)
        entry.key as String: entry.value,
    };
  }

  static String? _errorCode(Object? value) {
    if (value is! Map ||
        value.keys.any((Object? key) => key is! String) ||
        value['code'] is! String) {
      return null;
    }
    final String code = value['code']! as String;
    return _errorCodePattern.hasMatch(code) ? code : null;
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

  static AuthenticationMethodsLoadFailed _loadFailure(
    AuthenticationMethodsLoadRequest request,
    AuthenticationMethodsFailureReason reason,
    ApErrorCode code,
    String message, {
    bool retryable = false,
  }) => AuthenticationMethodsLoadFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable: retryable,
      correlationId: request.correlationId,
    ),
  );

  static AddAuthenticationFactorFailed _addFailure(
    AddAuthenticationFactorRequest request,
    AuthenticationMethodsFailureReason reason,
    ApErrorCode code,
    String message, {
    bool retryable = false,
  }) => AddAuthenticationFactorFailed(
    reason: reason,
    failure: ApFailure(
      code: code,
      message: message,
      retryable: retryable,
      correlationId: request.correlationId,
    ),
  );

  static const Set<String> _adultFields = <String>{
    'account_id',
    'authorization_version',
    'display_name',
    'locale',
    'status',
    'version',
  };
  static const Set<String> _permissionProjectionFields = <String>{
    'policy_version',
    'permissions',
  };
  static const Set<String> _permissionFields = <String>{
    'command_id',
    'decision',
    'guard',
  };
  static const Set<String> _versionedResultFields = <String>{
    'resource_id',
    'version',
    'authorization_version',
  };
  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-'
    r'[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  );
  static final RegExp _errorCodePattern = RegExp(r'^[A-Z0-9_]{1,100}$');

  static DateTime _utcNow() => DateTime.now().toUtc();
}

final class RuntimeConfiguredAuthenticationMethodsGateway
    implements AuthenticationMethodsGateway {
  RuntimeConfiguredAuthenticationMethodsGateway({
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
  Future<CoreApiAuthenticationMethodsGateway>? _gateway;

  @override
  Future<AuthenticationMethodsLoadResult> load(
    AuthenticationMethodsLoadRequest request,
  ) async {
    try {
      return await (await _gatewayValue()).load(request);
    } on Object {
      _gateway = null;
      return AuthenticationMethodsLoadFailed(
        reason: AuthenticationMethodsFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'authentication-methods-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }

  @override
  Future<AddAuthenticationFactorResult> addFactor(
    AddAuthenticationFactorRequest request,
  ) async {
    try {
      return await (await _gatewayValue()).addFactor(request);
    } on Object {
      _gateway = null;
      return AddAuthenticationFactorFailed(
        reason: AuthenticationMethodsFailureReason.unavailable,
        failure: ApFailure(
          code: ApErrorCode.unavailable,
          message: 'authentication-methods-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }

  Future<CoreApiAuthenticationMethodsGateway> _gatewayValue() =>
      _gateway ??= _buildGateway();

  Future<CoreApiAuthenticationMethodsGateway> _buildGateway() async {
    final ApRuntimeConfig config = await _configLoader.load();
    _validator.validate(config);
    return CoreApiAuthenticationMethodsGateway(
      client: ApJsonApiClient(
        baseUrl: config.endpoint.apiBaseUrl,
        authInterceptor: ApBearerAuthInterceptor(_tokenProvider),
        transport: _transportFactory(),
      ),
    );
  }
}

final class SyntheticAuthenticationMethodsGateway
    implements AuthenticationMethodsGateway {
  const SyntheticAuthenticationMethodsGateway({
    this.latency = const Duration(milliseconds: 180),
  });

  final Duration latency;

  @override
  Future<AuthenticationMethodsLoadResult> load(
    AuthenticationMethodsLoadRequest request,
  ) async {
    await Future<void>.delayed(latency);
    return AuthenticationMethodsLoadSucceeded(
      AuthenticationMethodsSnapshot(
        accountId: _accountId,
        accountVersion: 7,
        authorizationVersion: 4,
        status: AdultIdentityStatus.active,
        permission: FactorChangePermission.recentAuthenticationRequired,
        policyVersion: 'IH-SEC-1.0.0',
        updatedAtUtc: DateTime.utc(2026, 7, 28, 2, 42),
      ),
    );
  }

  @override
  Future<AddAuthenticationFactorResult> addFactor(
    AddAuthenticationFactorRequest request,
  ) async {
    await Future<void>.delayed(latency);
    if (request.expectedAccountId != _accountId ||
        request.expectedVersion != 7 ||
        !CoreApiAuthenticationMethodsGateway._uuidPattern.hasMatch(
          request.stepUpIntentId,
        )) {
      return AddAuthenticationFactorFailed(
        reason: AuthenticationMethodsFailureReason.staleVersion,
        failure: ApFailure(
          code: ApErrorCode.conflict,
          message: 'authentication-methods-synthetic-version-conflict',
          correlationId: request.correlationId,
        ),
      );
    }
    return AuthenticationFactorChangeReceipt(
      resourceId: _accountId,
      version: 8,
      authorizationVersion: 5,
      factorType: request.factorType,
    ).asSuccess();
  }

  static const String _accountId = '10000000-0000-4000-8000-000000000043';
}

extension on AuthenticationFactorChangeReceipt {
  AddAuthenticationFactorSucceeded asSuccess() =>
      AddAuthenticationFactorSucceeded(this);
}

final class _AdultProjection {
  const _AdultProjection({
    required this.accountId,
    required this.authorizationVersion,
    required this.status,
    required this.version,
  });

  final String accountId;
  final int authorizationVersion;
  final AdultIdentityStatus status;
  final int version;
}

final class _FactorPermissionProjection {
  const _FactorPermissionProjection({
    required this.policyVersion,
    required this.permission,
  });

  final String policyVersion;
  final FactorChangePermission permission;
}

final class _MappedFailure {
  const _MappedFailure(this.reason, this.code, {this.retryable = false});

  final AuthenticationMethodsFailureReason reason;
  final ApErrorCode code;
  final bool retryable;
}
