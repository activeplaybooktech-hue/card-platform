import 'package:ap_auth/ap_auth.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/household/data/household_api_providers.dart';
import 'package:family_mobile/features/identity/adult_entry/application/adult_auth_entry_controller.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/email_otp_verification/application/email_otp_verification_controller.dart';
import 'package:family_mobile/features/identity/email_otp_verification/domain/email_otp_verification.dart';
import 'package:family_mobile/features/identity/passkey_verification/application/passkey_verification_controller.dart';
import 'package:family_mobile/features/identity/passkey_verification/domain/passkey_verification.dart';
import 'package:family_mobile/features/identity/recent_authentication/data/recent_authentication_gateways.dart';
import 'package:family_mobile/features/identity/recent_authentication/domain/recent_authentication.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class RecentAuthenticationModel {
  const RecentAuthenticationModel({
    required this.screenState,
    this.request,
    this.intent,
    this.lastOperation = RecentAuthenticationOperation.none,
    this.failureReason,
    this.codeIssue,
  });

  factory RecentAuthenticationModel.unavailable() =>
      const RecentAuthenticationModel(
        screenState: ApScreenBlockingError<RecentAuthenticationContent>(
          ApFailure(
            code: ApErrorCode.validation,
            message: 'recent-authentication-request-missing',
          ),
        ),
      );

  factory RecentAuthenticationModel.initial(
    RecentAuthenticationRequest request,
  ) => RecentAuthenticationModel(
    request: request,
    screenState: const ApScreenInitial<RecentAuthenticationContent>(),
  );

  final RecentAuthenticationRequest? request;
  final RecentAuthenticationIntent? intent;
  final ApScreenState<RecentAuthenticationContent> screenState;
  final RecentAuthenticationOperation lastOperation;
  final RecentAuthenticationFailureReason? failureReason;
  final RecentAuthenticationCodeIssue? codeIssue;

  RecentAuthenticationModel copyWith({
    RecentAuthenticationRequest? request,
    RecentAuthenticationIntent? intent,
    bool clearIntent = false,
    ApScreenState<RecentAuthenticationContent>? screenState,
    RecentAuthenticationOperation? lastOperation,
    RecentAuthenticationFailureReason? failureReason,
    bool clearFailureReason = false,
    RecentAuthenticationCodeIssue? codeIssue,
    bool clearCodeIssue = false,
  }) => RecentAuthenticationModel(
    request: request ?? this.request,
    intent: clearIntent ? null : intent ?? this.intent,
    screenState: screenState ?? this.screenState,
    lastOperation: lastOperation ?? this.lastOperation,
    failureReason: clearFailureReason
        ? null
        : failureReason ?? this.failureReason,
    codeIssue: clearCodeIssue ? null : codeIssue ?? this.codeIssue,
  );
}

final Provider<RecentAuthenticationIntentGateway>
recentAuthenticationIntentGatewayProvider =
    Provider<RecentAuthenticationIntentGateway>(
      (Ref ref) => RuntimeConfiguredRecentAuthenticationIntentGateway(
        configLoader: ref.watch(householdRuntimeConfigLoaderProvider),
        tokenProvider: ref.watch(householdBearerTokenProvider),
      ),
    );

final Provider<BreadcrumbRecorder> recentAuthenticationTelemetryProvider =
    Provider<BreadcrumbRecorder>((Ref ref) => const NoOpBreadcrumbRecorder());

final NotifierProvider<
  RecentAuthenticationController,
  RecentAuthenticationModel
>
recentAuthenticationControllerProvider =
    NotifierProvider<RecentAuthenticationController, RecentAuthenticationModel>(
      RecentAuthenticationController.new,
    );

final class RecentAuthenticationController
    extends Notifier<RecentAuthenticationModel> {
  var _operationVersion = 0;

  @override
  RecentAuthenticationModel build() => RecentAuthenticationModel.unavailable();

  void begin(RecentAuthenticationRequest request) {
    _operationVersion += 1;
    final String returnIntent = request.returnIntent.trim();
    if (returnIntent.isEmpty || returnIntent.length > 500) {
      state = RecentAuthenticationModel(
        request: request,
        screenState: const ApScreenBlockingError<RecentAuthenticationContent>(
          ApFailure(
            code: ApErrorCode.validation,
            message: 'recent-authentication-return-intent-invalid',
          ),
        ),
        failureReason: RecentAuthenticationFailureReason.invalidIntent,
      );
      return;
    }
    state = RecentAuthenticationModel.initial(
      RecentAuthenticationRequest(
        purpose: request.purpose,
        returnIntent: returnIntent,
      ),
    );
    _record('identity_recent_authentication_viewed', <String, Object?>{
      'purpose': request.purpose.contractValue,
    });
  }

  void showConfirmation() {
    if (state.request == null) {
      return;
    }
    state = state.copyWith(
      screenState: const ApScreenContent<RecentAuthenticationContent>(
        RecentAuthenticationConfirmation(),
      ),
      lastOperation: RecentAuthenticationOperation.none,
      clearFailureReason: true,
      clearCodeIssue: true,
    );
  }

  void completeFromReceipt(RecentAuthenticationReceipt receipt) {
    final RecentAuthenticationRequest request = receipt.request;
    if (receipt.intent.purpose != request.purpose ||
        receipt.intent.intentId.isEmpty ||
        receipt.verificationResult.authorizationVersion < 1) {
      begin(request);
      _fail(
        reason: RecentAuthenticationFailureReason.invalidIntent,
        failure: const ApFailure(
          code: ApErrorCode.validation,
          message: 'recent-authentication-receipt-invalid',
        ),
      );
      return;
    }
    _operationVersion += 1;
    state = RecentAuthenticationModel(
      request: request,
      intent: receipt.intent,
      screenState: ApScreenContent<RecentAuthenticationContent>(
        RecentAuthenticationSucceeded(receipt),
      ),
    );
  }

  void showPermissionRequired() {
    if (state.request == null) {
      return;
    }
    state = state.copyWith(
      screenState:
          const ApScreenPermissionRequired<RecentAuthenticationContent>(),
      lastOperation: RecentAuthenticationOperation.passkey,
      clearFailureReason: true,
    );
  }

  Future<RecentAuthenticationReceipt?> verifyWithPasskey() async {
    final RecentAuthenticationIntent? intent = await _createIntent(
      method: AdultAuthMethod.passkey,
      operation: RecentAuthenticationOperation.passkey,
    );
    if (intent == null) {
      return null;
    }
    final int operationVersion = _operationVersion;
    final AdultAuthChallengeAcknowledgement challenge = intent.challengeFor(
      AdultAuthMethod.passkey,
    );
    final ApPasskeyCeremonyResult ceremony = await ref
        .read(passkeyCredentialGatewayProvider)
        .request(
          challengeId: challenge.challengeId,
          intent: ApPasskeyIntent.authenticate,
        );
    if (operationVersion != _operationVersion) {
      return null;
    }
    return switch (ceremony) {
      ApPasskeyCeremonyCompleted(proof: final ApPasskeyProof proof) =>
        _verifyPasskey(
          intent: intent,
          challenge: challenge,
          proof: proof,
          operationVersion: operationVersion,
        ),
      ApPasskeyCeremonyCancelled() => _fail(
        reason: RecentAuthenticationFailureReason.verificationRejected,
        failure: const ApFailure(
          code: ApErrorCode.unknown,
          message: 'recent-authentication-passkey-cancelled',
          retryable: true,
        ),
      ),
      ApPasskeyCeremonyNotSupported() => _fail(
        reason: RecentAuthenticationFailureReason.providerUnavailable,
        failure: const ApFailure(
          code: ApErrorCode.unavailable,
          message: 'recent-authentication-passkey-unavailable',
        ),
      ),
      ApPasskeyCeremonyPermissionDenied() => _permissionDenied(),
      ApPasskeyCeremonyFailed(failure: final ApFailure failure) => _fail(
        reason: RecentAuthenticationFailureReason.verificationRejected,
        failure: failure,
      ),
    };
  }

  Future<bool> requestEmailCode() async {
    final RecentAuthenticationIntent? intent = await _createIntent(
      method: AdultAuthMethod.emailOtp,
      operation: RecentAuthenticationOperation.emailCodeRequest,
    );
    if (intent == null) {
      return false;
    }
    state = state.copyWith(
      intent: intent,
      screenState: ApScreenContent<RecentAuthenticationContent>(
        RecentAuthenticationEmailCode(intent),
      ),
      clearFailureReason: true,
      clearCodeIssue: true,
    );
    _record('identity_recent_authentication_email_ready', const {
      'outcome': 'accepted',
      'method': 'EMAIL_OTP',
    });
    return true;
  }

  Future<RecentAuthenticationReceipt?> verifyEmailCode(String code) async {
    final RecentAuthenticationRequest? request = state.request;
    final RecentAuthenticationIntent? intent = state.intent;
    final String normalizedCode = code.trim();
    if (normalizedCode.isEmpty) {
      state = state.copyWith(codeIssue: RecentAuthenticationCodeIssue.required);
      return null;
    }
    if (!RegExp(r'^\d+$', unicode: true).hasMatch(normalizedCode)) {
      state = state.copyWith(
        codeIssue: RecentAuthenticationCodeIssue.digitsOnly,
      );
      return null;
    }
    if (request == null ||
        intent == null ||
        !intent.supports(AdultAuthMethod.emailOtp)) {
      return _fail(
        reason: RecentAuthenticationFailureReason.invalidIntent,
        failure: const ApFailure(
          code: ApErrorCode.validation,
          message: 'recent-authentication-email-intent-invalid',
        ),
      );
    }

    final int operationVersion = ++_operationVersion;
    state = state.copyWith(
      screenState: const ApScreenLoading<RecentAuthenticationContent>(),
      lastOperation: RecentAuthenticationOperation.emailCodeVerify,
      clearFailureReason: true,
      clearCodeIssue: true,
    );
    final AdultAuthCommandMetadata metadata = ref
        .read(adultAuthCommandMetadataFactoryProvider)
        .next();
    final EmailOtpGatewayResult result = await ref
        .read(emailOtpVerificationGatewayProvider)
        .verify(
          EmailOtpVerificationRequest(
            challenge: intent.challengeFor(AdultAuthMethod.emailOtp),
            code: normalizedCode,
            correlationId: metadata.correlationId,
            idempotencyKey: metadata.idempotencyKey,
          ),
        );
    if (operationVersion != _operationVersion) {
      return null;
    }
    return switch (result) {
      EmailOtpGatewaySucceeded(session: final AdultAuthSessionResult session) =>
        _complete(request: request, intent: intent, session: session),
      EmailOtpGatewayFailed(
        reason: final EmailOtpVerificationFailureReason reason,
        failure: final ApFailure failure,
      ) =>
        _failEmail(reason, failure),
    };
  }

  Future<RecentAuthenticationReceipt?> retry() => switch (state.lastOperation) {
    RecentAuthenticationOperation.passkey => verifyWithPasskey(),
    RecentAuthenticationOperation.emailCodeRequest => requestEmailCode().then(
      (_) => null,
    ),
    RecentAuthenticationOperation.emailCodeVerify => requestEmailCode().then(
      (_) => null,
    ),
    RecentAuthenticationOperation.none => verifyWithPasskey(),
  };

  void cancel() {
    final RecentAuthenticationRequest? request = state.request;
    _operationVersion += 1;
    if (request != null) {
      state = RecentAuthenticationModel.initial(request);
    }
    _record('identity_recent_authentication_cancelled', const {
      'outcome': 'cancelled',
    });
  }

  Future<RecentAuthenticationIntent?> _createIntent({
    required AdultAuthMethod method,
    required RecentAuthenticationOperation operation,
  }) async {
    final RecentAuthenticationRequest? request = state.request;
    if (request == null) {
      _fail(
        reason: RecentAuthenticationFailureReason.invalidIntent,
        failure: const ApFailure(
          code: ApErrorCode.validation,
          message: 'recent-authentication-request-missing',
        ),
      );
      return null;
    }

    final int operationVersion = ++_operationVersion;
    state = state.copyWith(
      screenState: const ApScreenLoading<RecentAuthenticationContent>(),
      lastOperation: operation,
      clearFailureReason: true,
      clearCodeIssue: true,
    );
    final AdultAuthCommandMetadata metadata = ref
        .read(adultAuthCommandMetadataFactoryProvider)
        .next();
    _record('identity_recent_authentication_started', <String, Object?>{
      'purpose': request.purpose.contractValue,
      'method': method == AdultAuthMethod.passkey ? 'PASSKEY' : 'EMAIL_OTP',
    });
    final ApResult<RecentAuthenticationIntent> result = await ref
        .read(recentAuthenticationIntentGatewayProvider)
        .create(
          RecentAuthenticationIntentRequest(
            request: request,
            correlationId: metadata.correlationId,
            idempotencyKey: metadata.idempotencyKey,
          ),
        );
    if (operationVersion != _operationVersion) {
      return null;
    }
    return switch (result) {
      ApSuccess<RecentAuthenticationIntent>(
        value: final RecentAuthenticationIntent intent,
      ) =>
        _acceptIntent(intent, method),
      ApFailed<RecentAuthenticationIntent>(failure: final ApFailure failure) =>
        _failIntent(
          reason: failure.code == ApErrorCode.authorization
              ? RecentAuthenticationFailureReason.sessionExpired
              : failure.code == ApErrorCode.unavailable
              ? RecentAuthenticationFailureReason.providerUnavailable
              : RecentAuthenticationFailureReason.unknown,
          failure: failure,
        ),
    };
  }

  RecentAuthenticationIntent? _acceptIntent(
    RecentAuthenticationIntent intent,
    AdultAuthMethod requestedMethod,
  ) {
    final RecentAuthenticationRequest? request = state.request;
    if (request == null ||
        intent.intentId.isEmpty ||
        intent.purpose != request.purpose ||
        intent.expiresAtUtc.isBefore(DateTime.now().toUtc()) ||
        !intent.supports(requestedMethod)) {
      _fail(
        reason: RecentAuthenticationFailureReason.invalidIntent,
        failure: const ApFailure(
          code: ApErrorCode.validation,
          message: 'recent-authentication-intent-invalid',
        ),
      );
      return null;
    }
    state = state.copyWith(intent: intent);
    return intent;
  }

  RecentAuthenticationIntent? _failIntent({
    required RecentAuthenticationFailureReason reason,
    required ApFailure failure,
  }) {
    _fail(reason: reason, failure: failure);
    return null;
  }

  Future<RecentAuthenticationReceipt?> _verifyPasskey({
    required RecentAuthenticationIntent intent,
    required AdultAuthChallengeAcknowledgement challenge,
    required ApPasskeyProof proof,
    required int operationVersion,
  }) async {
    final RecentAuthenticationRequest? request = state.request;
    if (request == null) {
      return null;
    }
    final AdultAuthCommandMetadata metadata = ref
        .read(adultAuthCommandMetadataFactoryProvider)
        .next();
    final ApResult<AdultAuthSessionResult> result = await ref
        .read(adultAuthVerificationGatewayProvider)
        .verify(
          AdultAuthChallengeVerification(
            challenge: challenge,
            proof: proof,
            correlationId: metadata.correlationId,
            idempotencyKey: metadata.idempotencyKey,
          ),
        );
    if (operationVersion != _operationVersion) {
      return null;
    }
    return switch (result) {
      ApSuccess<AdultAuthSessionResult>(
        value: final AdultAuthSessionResult session,
      ) =>
        _complete(request: request, intent: intent, session: session),
      ApFailed<AdultAuthSessionResult>(failure: final ApFailure failure) =>
        _fail(
          reason: failure.code == ApErrorCode.authorization
              ? RecentAuthenticationFailureReason.sessionExpired
              : RecentAuthenticationFailureReason.verificationRejected,
          failure: failure,
        ),
    };
  }

  RecentAuthenticationReceipt _complete({
    required RecentAuthenticationRequest request,
    required RecentAuthenticationIntent intent,
    required AdultAuthSessionResult session,
  }) {
    final RecentAuthenticationReceipt receipt = RecentAuthenticationReceipt(
      request: request,
      intent: intent,
      verificationResult: session,
    );
    state = state.copyWith(
      intent: intent,
      screenState: ApScreenContent<RecentAuthenticationContent>(
        RecentAuthenticationSucceeded(receipt),
      ),
      clearFailureReason: true,
      clearCodeIssue: true,
    );
    _record('identity_recent_authentication_completed', const {
      'outcome': 'success',
    });
    return receipt;
  }

  RecentAuthenticationReceipt? _failEmail(
    EmailOtpVerificationFailureReason reason,
    ApFailure failure,
  ) => _fail(
    reason: switch (reason) {
      EmailOtpVerificationFailureReason.invalidCode ||
      EmailOtpVerificationFailureReason.expired ||
      EmailOtpVerificationFailureReason.replayed =>
        RecentAuthenticationFailureReason.verificationRejected,
      EmailOtpVerificationFailureReason.rateLimited =>
        RecentAuthenticationFailureReason.rateLimited,
      EmailOtpVerificationFailureReason.accountSuspended =>
        RecentAuthenticationFailureReason.sessionExpired,
      EmailOtpVerificationFailureReason.auditUnavailable =>
        RecentAuthenticationFailureReason.auditUnavailable,
      EmailOtpVerificationFailureReason.providerUnavailable =>
        RecentAuthenticationFailureReason.providerUnavailable,
      EmailOtpVerificationFailureReason.unknown =>
        RecentAuthenticationFailureReason.unknown,
    },
    failure: failure,
  );

  RecentAuthenticationReceipt? _permissionDenied() {
    state = state.copyWith(
      screenState:
          const ApScreenPermissionDenied<RecentAuthenticationContent>(),
      failureReason: RecentAuthenticationFailureReason.verificationRejected,
    );
    _record('identity_recent_authentication_failed', const {
      'outcome': 'failure',
      'reason': 'permission_denied',
    });
    return null;
  }

  RecentAuthenticationReceipt? _fail({
    required RecentAuthenticationFailureReason reason,
    required ApFailure failure,
  }) {
    final ApScreenState<RecentAuthenticationContent> nextState =
        failure.code == ApErrorCode.offline
        ? const ApScreenOfflineWithoutCache<RecentAuthenticationContent>()
        : reason == RecentAuthenticationFailureReason.sessionExpired
        ? const ApScreenSessionExpired<RecentAuthenticationContent>()
        : switch (reason) {
            RecentAuthenticationFailureReason.verificationRejected
                when failure.retryable =>
              ApScreenRecoverableError<RecentAuthenticationContent>(failure),
            RecentAuthenticationFailureReason.invalidIntent ||
            RecentAuthenticationFailureReason.rateLimited ||
            RecentAuthenticationFailureReason.auditUnavailable ||
            RecentAuthenticationFailureReason.providerUnavailable =>
              ApScreenBlockingError<RecentAuthenticationContent>(failure),
            RecentAuthenticationFailureReason.unknown when failure.retryable =>
              ApScreenRecoverableError<RecentAuthenticationContent>(failure),
            RecentAuthenticationFailureReason.verificationRejected ||
            RecentAuthenticationFailureReason.sessionExpired ||
            RecentAuthenticationFailureReason.unknown =>
              ApScreenBlockingError<RecentAuthenticationContent>(failure),
          };
    state = state.copyWith(screenState: nextState, failureReason: reason);
    _record('identity_recent_authentication_failed', <String, Object?>{
      'outcome': 'failure',
      'reason': reason.name,
    });
    return null;
  }

  void _record(String operation, Map<String, Object?> metadata) {
    ref.read(recentAuthenticationTelemetryProvider).record(operation, metadata);
  }
}
