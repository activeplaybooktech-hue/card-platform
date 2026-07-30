import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_telemetry/ap_telemetry.dart';
import 'package:family_mobile/features/identity/adult_entry/application/adult_auth_entry_controller.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/email_otp_verification/data/email_otp_verification_gateways.dart';
import 'package:family_mobile/features/identity/email_otp_verification/domain/email_otp_verification.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class EmailOtpVerificationModel {
  const EmailOtpVerificationModel({
    required this.screenState,
    this.challenge,
    this.email = '',
    this.fieldIssue,
    this.failureReason,
  });

  factory EmailOtpVerificationModel.unavailable() =>
      const EmailOtpVerificationModel(
        screenState: ApScreenBlockingError<EmailOtpVerificationContent>(
          ApFailure(
            code: ApErrorCode.validation,
            message: 'email-otp-challenge-missing',
          ),
        ),
      );

  factory EmailOtpVerificationModel.initial({
    required AdultAuthChallengeAcknowledgement challenge,
    required String email,
  }) => EmailOtpVerificationModel(
    challenge: challenge,
    email: email,
    screenState: const ApScreenInitial<EmailOtpVerificationContent>(),
  );

  final AdultAuthChallengeAcknowledgement? challenge;
  final String email;
  final ApScreenState<EmailOtpVerificationContent> screenState;
  final EmailOtpFieldIssue? fieldIssue;
  final EmailOtpVerificationFailureReason? failureReason;

  Duration remainingUntilResend(DateTime nowUtc) {
    final DateTime? expiresAtUtc = challenge?.expiresAtUtc;
    if (expiresAtUtc == null || !expiresAtUtc.isAfter(nowUtc)) {
      return Duration.zero;
    }
    return expiresAtUtc.difference(nowUtc);
  }

  EmailOtpVerificationModel copyWith({
    AdultAuthChallengeAcknowledgement? challenge,
    String? email,
    ApScreenState<EmailOtpVerificationContent>? screenState,
    EmailOtpFieldIssue? fieldIssue,
    bool clearFieldIssue = false,
    EmailOtpVerificationFailureReason? failureReason,
    bool clearFailureReason = false,
  }) => EmailOtpVerificationModel(
    challenge: challenge ?? this.challenge,
    email: email ?? this.email,
    screenState: screenState ?? this.screenState,
    fieldIssue: clearFieldIssue ? null : fieldIssue ?? this.fieldIssue,
    failureReason: clearFailureReason
        ? null
        : failureReason ?? this.failureReason,
  );
}

final Provider<EmailOtpVerificationGateway>
emailOtpVerificationGatewayProvider = Provider<EmailOtpVerificationGateway>(
  (Ref ref) => const UnavailableEmailOtpVerificationGateway(),
);

final Provider<BreadcrumbRecorder> emailOtpVerificationTelemetryProvider =
    Provider<BreadcrumbRecorder>((Ref ref) => const NoOpBreadcrumbRecorder());

final NotifierProvider<
  EmailOtpVerificationController,
  EmailOtpVerificationModel
>
emailOtpVerificationControllerProvider =
    NotifierProvider<EmailOtpVerificationController, EmailOtpVerificationModel>(
      EmailOtpVerificationController.new,
    );

final class EmailOtpVerificationController
    extends Notifier<EmailOtpVerificationModel> {
  var _operationVersion = 0;

  @override
  EmailOtpVerificationModel build() => EmailOtpVerificationModel.unavailable();

  void begin({
    required AdultAuthChallengeAcknowledgement challenge,
    required String email,
  }) {
    _operationVersion += 1;
    final String normalizedEmail = email.trim().toLowerCase();
    state =
        challenge.method == AdultAuthMethod.emailOtp &&
            normalizedEmail.isNotEmpty
        ? EmailOtpVerificationModel.initial(
            challenge: challenge,
            email: normalizedEmail,
          )
        : EmailOtpVerificationModel(
            challenge: challenge,
            email: normalizedEmail,
            screenState:
                const ApScreenBlockingError<EmailOtpVerificationContent>(
                  ApFailure(
                    code: ApErrorCode.validation,
                    message: 'email-otp-context-invalid',
                  ),
                ),
          );
  }

  void onCodeChanged(String value) {
    if (value.trim().isNotEmpty && state.fieldIssue != null) {
      state = state.copyWith(clearFieldIssue: true);
    }
  }

  Future<AdultAuthSessionResult?> verify(String code) async {
    final AdultAuthChallengeAcknowledgement? challenge = state.challenge;
    if (challenge == null || challenge.method != AdultAuthMethod.emailOtp) {
      state = state.copyWith(
        screenState: const ApScreenBlockingError<EmailOtpVerificationContent>(
          ApFailure(
            code: ApErrorCode.validation,
            message: 'email-otp-challenge-missing',
          ),
        ),
      );
      return null;
    }

    final String normalizedCode = code.trim();
    final EmailOtpFieldIssue? issue = _validateCode(normalizedCode);
    if (issue != null) {
      state = state.copyWith(fieldIssue: issue);
      return null;
    }

    final int operationVersion = ++_operationVersion;
    state = state.copyWith(
      screenState: const ApScreenLoading<EmailOtpVerificationContent>(),
      clearFieldIssue: true,
      clearFailureReason: true,
    );
    _record('identity_email_code_started', <String, Object?>{
      'purpose': challenge.purposeValue,
      'method': challenge.methodValue,
    });

    final AdultAuthCommandMetadata metadata = ref
        .read(adultAuthCommandMetadataFactoryProvider)
        .next();
    final EmailOtpGatewayResult result = await ref
        .read(emailOtpVerificationGatewayProvider)
        .verify(
          EmailOtpVerificationRequest(
            challenge: challenge,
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
        _complete(session),
      EmailOtpGatewayFailed(
        reason: final EmailOtpVerificationFailureReason reason,
        failure: final ApFailure failure,
      ) =>
        _fail(reason: reason, failure: failure),
    };
  }

  Future<bool> resend({required DateTime nowUtc}) async {
    final AdultAuthChallengeAcknowledgement? challenge = state.challenge;
    if (challenge == null ||
        state.email.isEmpty ||
        state.remainingUntilResend(nowUtc) > Duration.zero) {
      return false;
    }

    final int operationVersion = ++_operationVersion;
    state = state.copyWith(
      screenState: const ApScreenLoading<EmailOtpVerificationContent>(),
      clearFieldIssue: true,
      clearFailureReason: true,
    );
    final AdultAuthCommandMetadata metadata = ref
        .read(adultAuthCommandMetadataFactoryProvider)
        .next();
    final ApResult<AdultAuthChallengeAcknowledgement> result = await ref
        .read(adultAuthChallengeGatewayProvider)
        .request(
          AdultAuthChallengeRequest(
            email: state.email,
            purpose: challenge.purpose,
            method: AdultAuthMethod.emailOtp,
            correlationId: metadata.correlationId,
            idempotencyKey: metadata.idempotencyKey,
          ),
        );
    if (operationVersion != _operationVersion) {
      return false;
    }

    return switch (result) {
      ApSuccess<AdultAuthChallengeAcknowledgement>(
        value: final AdultAuthChallengeAcknowledgement acknowledgement,
      ) =>
        _completeResend(acknowledgement),
      ApFailed<AdultAuthChallengeAcknowledgement>(
        failure: final ApFailure failure,
      ) =>
        _failResend(failure),
    };
  }

  void cancel() {
    final AdultAuthChallengeAcknowledgement? challenge = state.challenge;
    if (challenge == null) {
      return;
    }
    _operationVersion += 1;
    state = EmailOtpVerificationModel.initial(
      challenge: challenge,
      email: state.email,
    );
    _record('identity_email_code_cancelled', const <String, Object?>{
      'outcome': 'cancelled',
    });
  }

  void reset() {
    final AdultAuthChallengeAcknowledgement? challenge = state.challenge;
    if (challenge == null) {
      return;
    }
    _operationVersion += 1;
    state = EmailOtpVerificationModel.initial(
      challenge: challenge,
      email: state.email,
    );
  }

  AdultAuthSessionResult _complete(AdultAuthSessionResult session) {
    state = state.copyWith(
      screenState: ApScreenContent<EmailOtpVerificationContent>(
        EmailOtpVerificationSucceeded(session),
      ),
      clearFieldIssue: true,
      clearFailureReason: true,
    );
    _record('identity_email_code_completed', const <String, Object?>{
      'outcome': 'success',
    });
    return session;
  }

  AdultAuthSessionResult? _fail({
    required EmailOtpVerificationFailureReason reason,
    required ApFailure failure,
  }) {
    final ApScreenState<EmailOtpVerificationContent> nextState =
        failure.code == ApErrorCode.offline
        ? const ApScreenOfflineWithoutCache<EmailOtpVerificationContent>()
        : switch (reason) {
            EmailOtpVerificationFailureReason.invalidCode ||
            EmailOtpVerificationFailureReason.expired ||
            EmailOtpVerificationFailureReason.replayed =>
              ApScreenRecoverableError<EmailOtpVerificationContent>(failure),
            EmailOtpVerificationFailureReason.rateLimited ||
            EmailOtpVerificationFailureReason.accountSuspended ||
            EmailOtpVerificationFailureReason.auditUnavailable ||
            EmailOtpVerificationFailureReason.providerUnavailable =>
              ApScreenBlockingError<EmailOtpVerificationContent>(failure),
            EmailOtpVerificationFailureReason.unknown when failure.retryable =>
              ApScreenRecoverableError<EmailOtpVerificationContent>(failure),
            EmailOtpVerificationFailureReason.unknown =>
              ApScreenBlockingError<EmailOtpVerificationContent>(failure),
          };
    state = state.copyWith(screenState: nextState, failureReason: reason);
    _record('identity_email_code_failed', <String, Object?>{
      'outcome': 'failure',
      'reason': reason.name,
    });
    return null;
  }

  bool _completeResend(AdultAuthChallengeAcknowledgement acknowledgement) {
    if (acknowledgement.method != AdultAuthMethod.emailOtp) {
      state = state.copyWith(
        screenState: const ApScreenBlockingError<EmailOtpVerificationContent>(
          ApFailure(
            code: ApErrorCode.validation,
            message: 'email-otp-resend-method-invalid',
          ),
        ),
      );
      return false;
    }
    state = EmailOtpVerificationModel.initial(
      challenge: acknowledgement,
      email: state.email,
    );
    _record('identity_email_code_resent', const <String, Object?>{
      'outcome': 'accepted',
    });
    return true;
  }

  bool _failResend(ApFailure failure) {
    final ApScreenState<EmailOtpVerificationContent> nextState =
        switch (failure.code) {
          ApErrorCode.offline =>
            const ApScreenOfflineWithoutCache<EmailOtpVerificationContent>(),
          ApErrorCode.timeout || ApErrorCode.unavailable
              when failure.retryable =>
            ApScreenRecoverableError<EmailOtpVerificationContent>(failure),
          ApErrorCode.authorization || ApErrorCode.unavailable =>
            ApScreenBlockingError<EmailOtpVerificationContent>(failure),
          ApErrorCode.validation ||
          ApErrorCode.conflict ||
          ApErrorCode.timeout ||
          ApErrorCode.unknown =>
            ApScreenRecoverableError<EmailOtpVerificationContent>(failure),
        };
    state = state.copyWith(
      screenState: nextState,
      failureReason: EmailOtpVerificationFailureReason.unknown,
    );
    _record('identity_email_code_resend_failed', <String, Object?>{
      'outcome': 'failure',
      'reason': failure.code.name,
    });
    return false;
  }

  EmailOtpFieldIssue? _validateCode(String value) {
    if (value.isEmpty) {
      return EmailOtpFieldIssue.required;
    }
    if (!RegExp(r'^\d+$', unicode: true).hasMatch(value)) {
      return EmailOtpFieldIssue.digitsOnly;
    }
    return null;
  }

  void _record(String operation, Map<String, Object?> metadata) {
    ref.read(emailOtpVerificationTelemetryProvider).record(operation, metadata);
  }
}
