import 'dart:math';

import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/identity/adult_entry/data/adult_auth_challenge_gateways.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AdultEmailIssue { required, invalid }

final class AdultAuthEntryModel {
  const AdultAuthEntryModel({
    required this.purpose,
    required this.screenState,
    this.emailIssue,
    this.lastEmail = '',
    this.lastMethod = AdultAuthMethod.passkey,
  });

  factory AdultAuthEntryModel.initial() => const AdultAuthEntryModel(
    purpose: AdultAuthPurpose.login,
    screenState: ApScreenInitial<AdultAuthChallengeAcknowledgement>(),
  );

  final AdultAuthPurpose purpose;
  final ApScreenState<AdultAuthChallengeAcknowledgement> screenState;
  final AdultEmailIssue? emailIssue;
  final String lastEmail;
  final AdultAuthMethod lastMethod;

  AdultAuthEntryModel copyWith({
    AdultAuthPurpose? purpose,
    ApScreenState<AdultAuthChallengeAcknowledgement>? screenState,
    AdultEmailIssue? emailIssue,
    bool clearEmailIssue = false,
    String? lastEmail,
    AdultAuthMethod? lastMethod,
  }) => AdultAuthEntryModel(
    purpose: purpose ?? this.purpose,
    screenState: screenState ?? this.screenState,
    emailIssue: clearEmailIssue ? null : emailIssue ?? this.emailIssue,
    lastEmail: lastEmail ?? this.lastEmail,
    lastMethod: lastMethod ?? this.lastMethod,
  );
}

final Provider<AdultAuthChallengeGateway> adultAuthChallengeGatewayProvider =
    Provider<AdultAuthChallengeGateway>(
      (Ref ref) => const UnavailableAdultAuthChallengeGateway(),
    );

final Provider<AdultAuthCommandMetadataFactory>
adultAuthCommandMetadataFactoryProvider =
    Provider<AdultAuthCommandMetadataFactory>(
      (Ref ref) => SecureAdultAuthCommandMetadataFactory(),
    );

final NotifierProvider<AdultAuthEntryController, AdultAuthEntryModel>
adultAuthEntryControllerProvider =
    NotifierProvider<AdultAuthEntryController, AdultAuthEntryModel>(
      AdultAuthEntryController.new,
    );

final class SecureAdultAuthCommandMetadataFactory
    implements AdultAuthCommandMetadataFactory {
  SecureAdultAuthCommandMetadataFactory({Random? random})
    : _random = random ?? Random.secure();

  final Random _random;

  @override
  AdultAuthCommandMetadata next() => AdultAuthCommandMetadata(
    correlationId: ApCorrelationId(_uuidV4()),
    idempotencyKey: ApIdempotencyKey('mobile-${_uuidV4()}'),
  );

  String _uuidV4() {
    final List<int> bytes = List<int>.generate(
      16,
      (int index) => _random.nextInt(256),
      growable: false,
    );
    bytes[6] = (bytes[6] & 0x0F) | 0x40;
    bytes[8] = (bytes[8] & 0x3F) | 0x80;
    final String hex = bytes
        .map((int value) => value.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-'
        '${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }
}

final class AdultAuthEntryController extends Notifier<AdultAuthEntryModel> {
  static final RegExp _emailPattern = RegExp(
    r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    unicode: true,
  );

  @override
  AdultAuthEntryModel build() => AdultAuthEntryModel.initial();

  void selectPurpose(AdultAuthPurpose purpose) {
    state = state.copyWith(
      purpose: purpose,
      screenState: const ApScreenInitial<AdultAuthChallengeAcknowledgement>(),
      clearEmailIssue: true,
    );
  }

  Future<AdultAuthChallengeAcknowledgement?> submit({
    required String email,
    required AdultAuthMethod method,
  }) async {
    final String normalizedEmail = email.trim().toLowerCase();
    final AdultEmailIssue? issue = _validateEmail(normalizedEmail);
    if (issue != null) {
      state = state.copyWith(
        emailIssue: issue,
        lastEmail: normalizedEmail,
        lastMethod: method,
      );
      return null;
    }

    state = state.copyWith(
      screenState: const ApScreenLoading<AdultAuthChallengeAcknowledgement>(),
      clearEmailIssue: true,
      lastEmail: normalizedEmail,
      lastMethod: method,
    );
    final AdultAuthCommandMetadata metadata = ref
        .read(adultAuthCommandMetadataFactoryProvider)
        .next();
    final ApResult<AdultAuthChallengeAcknowledgement> result = await ref
        .read(adultAuthChallengeGatewayProvider)
        .request(
          AdultAuthChallengeRequest(
            email: normalizedEmail,
            purpose: state.purpose,
            method: method,
            correlationId: metadata.correlationId,
            idempotencyKey: metadata.idempotencyKey,
          ),
        );
    return switch (result) {
      ApSuccess<AdultAuthChallengeAcknowledgement>(
        value: final AdultAuthChallengeAcknowledgement acknowledgement,
      ) =>
        _complete(acknowledgement),
      ApFailed<AdultAuthChallengeAcknowledgement>(
        failure: final ApFailure failure,
      ) =>
        _fail(failure),
    };
  }

  Future<AdultAuthChallengeAcknowledgement?> retry() =>
      submit(email: state.lastEmail, method: state.lastMethod);

  void reset() {
    state = state.copyWith(
      screenState: const ApScreenInitial<AdultAuthChallengeAcknowledgement>(),
      clearEmailIssue: true,
    );
  }

  AdultAuthChallengeAcknowledgement _complete(
    AdultAuthChallengeAcknowledgement acknowledgement,
  ) {
    state = state.copyWith(
      screenState: ApScreenContent<AdultAuthChallengeAcknowledgement>(
        acknowledgement,
      ),
    );
    return acknowledgement;
  }

  AdultAuthChallengeAcknowledgement? _fail(ApFailure failure) {
    final ApScreenState<AdultAuthChallengeAcknowledgement>
    nextState = switch (failure.code) {
      ApErrorCode.offline =>
        const ApScreenOfflineWithoutCache<AdultAuthChallengeAcknowledgement>(),
      ApErrorCode.timeout || ApErrorCode.unavailable when failure.retryable =>
        ApScreenRecoverableError<AdultAuthChallengeAcknowledgement>(failure),
      ApErrorCode.authorization =>
        ApScreenBlockingError<AdultAuthChallengeAcknowledgement>(failure),
      ApErrorCode.unavailable when !failure.retryable =>
        ApScreenBlockingError<AdultAuthChallengeAcknowledgement>(failure),
      ApErrorCode.validation ||
      ApErrorCode.conflict ||
      ApErrorCode.timeout ||
      ApErrorCode.unavailable ||
      ApErrorCode.unknown =>
        ApScreenRecoverableError<AdultAuthChallengeAcknowledgement>(failure),
    };
    state = state.copyWith(screenState: nextState);
    return null;
  }

  AdultEmailIssue? _validateEmail(String value) {
    if (value.isEmpty) {
      return AdultEmailIssue.required;
    }
    if (value.length > 320 || !_emailPattern.hasMatch(value)) {
      return AdultEmailIssue.invalid;
    }
    return null;
  }
}
