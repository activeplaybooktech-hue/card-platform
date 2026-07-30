import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/recent_authentication/domain/recent_authentication.dart';

final class UnavailableRecentAuthenticationIntentGateway
    implements RecentAuthenticationIntentGateway {
  const UnavailableRecentAuthenticationIntentGateway();

  @override
  Future<ApResult<RecentAuthenticationIntent>> create(
    RecentAuthenticationIntentRequest request,
  ) async => ApFailed<RecentAuthenticationIntent>(
    ApFailure(
      code: ApErrorCode.unavailable,
      message: 'recent-authentication-intent-adapter-unavailable',
      retryable: false,
      correlationId: request.correlationId,
    ),
  );
}

final class CoreApiRecentAuthenticationIntentGateway
    implements RecentAuthenticationIntentGateway {
  const CoreApiRecentAuthenticationIntentGateway({required ApApiClient client})
    : _client = client;

  final ApApiClient _client;

  @override
  Future<ApResult<RecentAuthenticationIntent>> create(
    RecentAuthenticationIntentRequest request,
  ) async {
    final String returnIntent = request.request.returnIntent.trim();
    if (returnIntent.isEmpty || returnIntent.length > 500) {
      return ApFailed<RecentAuthenticationIntent>(
        ApFailure(
          code: ApErrorCode.validation,
          message: 'recent-authentication-return-intent-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
    final ApResult<ApApiResponse<Object?>> result = await _client.send<Object?>(
      ApApiRequest(
        method: ApHttpMethod.post,
        path: '/v1/auth/step-up-intents',
        correlationId: request.correlationId,
        idempotencyKey: request.idempotencyKey,
        body: <String, Object?>{
          'purpose': request.request.purpose.contractValue,
          'return_intent': returnIntent,
        },
      ),
    );
    if (result case ApFailed<ApApiResponse<Object?>>(:final failure)) {
      return ApFailed<RecentAuthenticationIntent>(failure);
    }
    final ApApiResponse<Object?> response =
        (result as ApSuccess<ApApiResponse<Object?>>).value;
    final RecentAuthenticationIntent? intent = _intent(
      response.body,
      request.request.purpose,
    );
    if (response.statusCode == 201 && intent != null) {
      return ApSuccess<RecentAuthenticationIntent>(intent);
    }
    return ApFailed<RecentAuthenticationIntent>(
      ApFailure(
        code: _responseCode(response.statusCode),
        message:
            _errorCode(response.body) ??
            (response.statusCode == 201
                ? 'recent-authentication-intent-invalid'
                : 'recent-authentication-intent-rejected'),
        retryable: response.statusCode >= 500,
        correlationId: request.correlationId,
      ),
    );
  }

  static RecentAuthenticationIntent? _intent(
    Object? value,
    RecentAuthenticationPurpose expectedPurpose,
  ) {
    final Map<String, Object?>? row = _objectMap(value);
    if (row == null) {
      return null;
    }
    final Object? intentId = row['step_up_intent_id'];
    final Object? purpose = row['purpose'];
    final Object? expiresAt = row['expires_at'];
    final Object? methods = row['methods'];
    final DateTime? expiry = expiresAt is String
        ? DateTime.tryParse(expiresAt)?.toUtc()
        : null;
    if (intentId is! String ||
        !_uuidPattern.hasMatch(intentId) ||
        purpose != expectedPurpose.contractValue ||
        expiry == null ||
        methods is! List ||
        methods.isEmpty) {
      return null;
    }
    final Set<AdultAuthMethod> parsedMethods = <AdultAuthMethod>{};
    for (final Object? value in methods) {
      final AdultAuthMethod? method = switch (value) {
        'PASSKEY' => AdultAuthMethod.passkey,
        'EMAIL_OTP' => AdultAuthMethod.emailOtp,
        _ => null,
      };
      if (method == null) {
        return null;
      }
      parsedMethods.add(method);
    }
    return RecentAuthenticationIntent(
      intentId: intentId,
      purpose: expectedPurpose,
      expiresAtUtc: expiry,
      methods: parsedMethods,
    );
  }

  static String? _errorCode(Object? value) {
    final Object? code = _objectMap(value)?['code'];
    return code is String ? code : null;
  }

  static ApErrorCode _responseCode(int statusCode) =>
      statusCode == 401 || statusCode == 403
      ? ApErrorCode.authorization
      : statusCode == 409
      ? ApErrorCode.conflict
      : statusCode >= 500
      ? ApErrorCode.unavailable
      : statusCode == 400
      ? ApErrorCode.validation
      : ApErrorCode.unknown;

  static Map<String, Object?>? _objectMap(Object? value) {
    if (value is! Map) {
      return null;
    }
    return <String, Object?>{
      for (final MapEntry<Object?, Object?> entry in value.entries)
        if (entry.key is String) entry.key as String: entry.value,
    };
  }
}

final class RuntimeConfiguredRecentAuthenticationIntentGateway
    implements RecentAuthenticationIntentGateway {
  RuntimeConfiguredRecentAuthenticationIntentGateway({
    required ApRuntimeConfigLoader configLoader,
    required ApBearerTokenProvider tokenProvider,
    ApRuntimeConfigValidator validator = const ApRuntimeConfigValidator(),
  }) : _configLoader = configLoader,
       _tokenProvider = tokenProvider,
       _validator = validator;

  final ApRuntimeConfigLoader _configLoader;
  final ApBearerTokenProvider _tokenProvider;
  final ApRuntimeConfigValidator _validator;
  Future<CoreApiRecentAuthenticationIntentGateway>? _gateway;

  Future<CoreApiRecentAuthenticationIntentGateway> _build() async {
    final ApRuntimeConfig config = await _configLoader.load();
    _validator.validate(config);
    return CoreApiRecentAuthenticationIntentGateway(
      client: ApJsonApiClient(
        baseUrl: config.endpoint.apiBaseUrl,
        authInterceptor: ApBearerAuthInterceptor(_tokenProvider),
      ),
    );
  }

  @override
  Future<ApResult<RecentAuthenticationIntent>> create(
    RecentAuthenticationIntentRequest request,
  ) async {
    try {
      return await (await (_gateway ??= _build())).create(request);
    } on Object {
      _gateway = null;
      return ApFailed<RecentAuthenticationIntent>(
        ApFailure(
          code: ApErrorCode.unavailable,
          message: 'recent-authentication-runtime-composition-invalid',
          correlationId: request.correlationId,
        ),
      );
    }
  }
}

/// Deterministic development-only seam.
///
/// It does not contact an authentication provider, retain the return intent,
/// or execute the sensitive command that requested recent authentication.
final class SyntheticRecentAuthenticationIntentGateway
    implements RecentAuthenticationIntentGateway {
  const SyntheticRecentAuthenticationIntentGateway({
    this.latency = const Duration(milliseconds: 140),
  });

  final Duration latency;

  @override
  Future<ApResult<RecentAuthenticationIntent>> create(
    RecentAuthenticationIntentRequest request,
  ) async {
    await Future<void>.delayed(latency);
    return ApSuccess<RecentAuthenticationIntent>(
      RecentAuthenticationIntent(
        intentId: '00000000-0000-4000-8000-000000000053',
        purpose: request.request.purpose,
        expiresAtUtc: DateTime.now().toUtc().add(const Duration(minutes: 5)),
        methods: const <AdultAuthMethod>{
          AdultAuthMethod.passkey,
          AdultAuthMethod.emailOtp,
        },
      ),
    );
  }
}

final RegExp _uuidPattern = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-'
  r'[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
);
