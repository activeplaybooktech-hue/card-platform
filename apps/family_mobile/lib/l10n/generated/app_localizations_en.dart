// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Active Playbook';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundMessage =>
      'This page is not available in the app. You can return to the home page.';

  @override
  String get homeTitle => 'Active Playbook for families';

  @override
  String get homeNotice =>
      'This demonstration does not connect to accounts, the camera, or real data.';

  @override
  String get parentAreaAction => 'Parent area';

  @override
  String get playAreaAction => 'Play area';

  @override
  String get componentsAction => 'View component gallery';

  @override
  String get statesAction => 'View app responses';

  @override
  String get typographyAction => 'View Vietnamese type samples';

  @override
  String get motionAction => 'View motion samples';

  @override
  String get parentTitle => 'Parent area';

  @override
  String get parentNotice =>
      'No family data is read or changed in this demonstration.';

  @override
  String get playTitle => 'Discovery moment';

  @override
  String get startMomentAction => 'Start the demonstration';

  @override
  String get handoffTitle => 'Natural stopping point';

  @override
  String get handoffMessage =>
      'The demonstration has ended. Continue with a parent to choose the next step.';

  @override
  String get continueWithParentAction => 'Continue with a parent';

  @override
  String get parentGateTitle => 'A parent is needed';

  @override
  String get parentGateMessage =>
      'Please hand the device to a parent to continue.';

  @override
  String get backAction => 'Back';

  @override
  String get closeAction => 'Close';

  @override
  String get retryAction => 'Try again';

  @override
  String get allowAction => 'Allow access';

  @override
  String get signInAgainAction => 'Sign in again';

  @override
  String get loadingLabel => 'Loading content';

  @override
  String get emptyTitle => 'Nothing here yet';

  @override
  String get emptyMessage => 'Content will appear here when it is ready.';

  @override
  String get offlineWithCacheMessage =>
      'There is no network connection. Saved content is still available.';

  @override
  String get offlineWithoutCacheTitle => 'Content is not available yet';

  @override
  String get offlineWithoutCacheMessage =>
      'There is no network connection and no saved copy. Your data has not changed.';

  @override
  String get recoverableErrorTitle => 'Content did not load';

  @override
  String get recoverableErrorMessage =>
      'You can try again. Your data has not changed.';

  @override
  String get blockingErrorTitle => 'Unable to continue';

  @override
  String get blockingErrorMessage =>
      'The app cannot complete this step. Your data has not changed.';

  @override
  String get permissionRequiredTitle => 'Access is needed';

  @override
  String get permissionRequiredMessage =>
      'Allow the required access to use this feature.';

  @override
  String get permissionDeniedTitle => 'Access was not allowed';

  @override
  String get permissionDeniedMessage =>
      'You can continue without this feature or change access in settings.';

  @override
  String get signedOutTitle => 'Sign in again';

  @override
  String get signedOutMessage =>
      'Your sign-in is no longer valid. Saved data has not been deleted.';

  @override
  String get readOnlyTitle => 'View only';

  @override
  String get readOnlyMessage =>
      'You can view this content but cannot change it right now.';

  @override
  String get componentGalleryTitle => 'Component gallery';

  @override
  String get stateGalleryTitle => 'App responses';

  @override
  String get typographyGalleryTitle => 'Vietnamese type samples';

  @override
  String get motionGalleryTitle => 'Motion samples';

  @override
  String get primaryActionSample => 'Primary action';

  @override
  String get secondaryActionSample => 'Secondary action';

  @override
  String get tertiaryActionSample => 'Learn more';

  @override
  String get destructiveActionSample => 'Delete demonstration';

  @override
  String get disabledActionSample => 'Unavailable';

  @override
  String get inputLabelSample => 'Display name';

  @override
  String get inputHelperSample => 'Use a name your family will recognize.';

  @override
  String get inputErrorSample => 'Enter at least two characters.';

  @override
  String get searchLabelSample => 'Find content';

  @override
  String get searchIconLabel => 'Search icon';

  @override
  String get trustNoticeLabel => 'Important information';

  @override
  String get trustNoticeSample => 'No real data is used in this gallery.';

  @override
  String get vietnameseSampleTitle => 'Clear Vietnamese at every size';

  @override
  String get vietnameseSampleBody =>
      'Bé khám phá chú hươu cao cổ, quả bưởi và những điều kỳ diệu dịu dàng.';

  @override
  String pluralCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '1 card',
      zero: 'No cards',
    );
    return '$_temp0';
  }

  @override
  String get motionReducedLabel => 'Reduced motion';

  @override
  String get motionStandardLabel => 'Standard motion';

  @override
  String get motionStaticDescription => 'Static illustration';

  @override
  String get motionAnimatedDescription => 'Gently moving illustration';

  @override
  String get logoSemanticLabel => 'Active Playbook';

  @override
  String get readOnlyContentSample => 'View-only demonstration content';

  @override
  String get cachedContentSample => 'Saved demonstration content';

  @override
  String get regularContentSample => 'Demonstration content is ready';

  @override
  String get bootstrapBrandKicker => 'ACTIVE PLAYBOOK';

  @override
  String get bootstrapSafeStartLabel => 'Starting safely';

  @override
  String get bootstrapBrandOverline => 'TAP A CARD. OPEN A WORLD.';

  @override
  String get bootstrapIllustrationLabel => 'Active Playbook is starting';

  @override
  String get bootstrapDefaultTitle => 'Everything is ready';

  @override
  String get bootstrapDefaultMessage =>
      'The app has finished checking this device. Continue whenever you are ready.';

  @override
  String get bootstrapLoadingTitle => 'Preparing your experience';

  @override
  String get bootstrapLoadingMessage =>
      'The app is preparing so you can continue safely on this device.';

  @override
  String get bootstrapSuccessTitle => 'Preparation is complete';

  @override
  String get bootstrapSuccessMessage => 'The app is ready for you to continue.';

  @override
  String get bootstrapRecoverableTitle => 'The check is not complete';

  @override
  String get bootstrapRecoverableMessage =>
      'The connection was interrupted. You can try again without losing changes.';

  @override
  String get bootstrapBlockingTitle => 'Unable to continue';

  @override
  String get bootstrapBlockingMessage =>
      'The app could not finish checking this device.';

  @override
  String get bootstrapOfflineTitle => 'There is no network connection';

  @override
  String get bootstrapOfflineMessage =>
      'Some content may remain unavailable until this device reconnects.';

  @override
  String get bootstrapSignedOutTitle => 'You need to sign in again';

  @override
  String get bootstrapSignedOutMessage =>
      'Sign in again to continue. The previous action was not recorded.';

  @override
  String get bootstrapReadOnlyTitle => 'View-only mode';

  @override
  String get bootstrapReadOnlyMessage =>
      'You can view existing content but cannot make changes right now.';

  @override
  String get bootstrapReadyLabel => 'Ready on this device';

  @override
  String get bootstrapReadyDetail =>
      'Nothing changes until you choose to continue';

  @override
  String get bootstrapCompleteLabel => 'The check is complete';

  @override
  String get bootstrapCompleteDetail => 'Continue whenever you are ready';

  @override
  String get bootstrapLoadingLabel => 'Checking before you continue';

  @override
  String get bootstrapLoadingDetail => 'Please wait a moment';

  @override
  String get bootstrapLoadingAction => 'Checking…';

  @override
  String get bootstrapRecoverableLabel => 'You can try again';

  @override
  String get bootstrapBlockingLabel => 'Another check is needed';

  @override
  String get bootstrapOfflineLabel => 'This device is not connected';

  @override
  String get bootstrapSignedOutLabel => 'Sign in again';

  @override
  String get bootstrapReadOnlyLabel => 'Editing is not available';

  @override
  String get bootstrapNoChangeDetail => 'No changes have been made';

  @override
  String get bootstrapUnsentDetail =>
      'Information that was not sent has not been processed';

  @override
  String get bootstrapOfflineUnsentDetail => 'No changes have been sent';

  @override
  String get bootstrapReadOnlyDetail => 'Existing content remains unchanged';

  @override
  String get bootstrapReducedMotionMessage =>
      'The app has finished checking and reduced unnecessary motion.';

  @override
  String get bootstrapReducedMotionLabel => 'Motion has been reduced';

  @override
  String get bootstrapReducedMotionDetail =>
      'Content and actions remain unchanged';

  @override
  String get bootstrapLargeTextLabel => 'Large text is on';

  @override
  String get bootstrapLargeTextDetail =>
      'Content can scroll without being cut off';

  @override
  String get bootstrapContinueAction => 'Continue';

  @override
  String get bootstrapContinueViewingAction => 'Continue viewing';

  @override
  String get bootstrapReconnectAction => 'Try connecting again';

  @override
  String get bootstrapUseOfflineAction => 'Use without a network connection';

  @override
  String get bootstrapUseOfflineShortAction => 'Use offline';

  @override
  String get bootstrapStopAction => 'Stop and come back later';

  @override
  String get bootstrapSafeStopNote =>
      'You can always stop here and come back later.';

  @override
  String get adultAuthBackAction => 'Back';

  @override
  String get adultAuthOverline => 'FOR ADULTS';

  @override
  String get adultAuthLoginTitle => 'Welcome';

  @override
  String get adultAuthLoginMessage =>
      'Sign in to continue to your family space.';

  @override
  String get adultAuthRegisterTitle => 'Create an adult account';

  @override
  String get adultAuthRegisterMessage =>
      'Create an adult account to start your family space.';

  @override
  String get adultAuthEmailLabel => 'Your email';

  @override
  String get adultAuthEmailHint => 'name@example.com';

  @override
  String get adultAuthEmailHelper =>
      'Your email helps the app prepare the right verification step.';

  @override
  String get adultAuthEmailRequiredError => 'Enter your email.';

  @override
  String get adultAuthEmailInvalidError => 'Check the email address.';

  @override
  String get adultAuthPasskeyAction => 'Continue with a passkey';

  @override
  String get adultAuthPasskeyExplanation =>
      'A passkey lets this device verify you without a password.';

  @override
  String get adultAuthEmailOtpAction => 'Use a code sent by email';

  @override
  String get adultAuthSwitchToRegister => 'No account yet? Create one';

  @override
  String get adultAuthSwitchToLogin => 'Already have an account? Sign in';

  @override
  String get adultAuthHelpAction => 'I need help';

  @override
  String get adultAuthLoadingTitle => 'Preparing the next step';

  @override
  String get adultAuthLoadingMessage => 'Please wait a moment.';

  @override
  String get adultAuthLoadingAction => 'Continuing…';

  @override
  String get adultAuthSuccessPasskeyTitle => 'Your device is ready';

  @override
  String get adultAuthSuccessPasskeyMessage =>
      'You can continue with the verification guidance on your device.';

  @override
  String get adultAuthSuccessEmailTitle => 'Check your email';

  @override
  String get adultAuthSuccessEmailMessage =>
      'If the information matches, a verification code has been sent to the email you provided.';

  @override
  String get adultAuthUniformResponseNote =>
      'For your safety, this message is the same whether or not the email is already registered.';

  @override
  String get adultAuthRecoverableTitle => 'Unable to continue yet';

  @override
  String get adultAuthRecoverableMessage =>
      'The connection was interrupted. Your email is kept so you can try again.';

  @override
  String get adultAuthRecoverableNote => 'No request has been completed.';

  @override
  String get adultAuthBlockingTitle => 'Unable to continue for now';

  @override
  String get adultAuthBlockingMessage =>
      'Requests are temporarily limited. Return later or choose help.';

  @override
  String get adultAuthBlockingNote => 'No changes were made.';

  @override
  String get adultAuthOfflineTitle => 'No network connection';

  @override
  String get adultAuthOfflineMessage =>
      'Connect to the network to sign in or create an account.';

  @override
  String get adultAuthOfflineNote => 'No request has been sent.';

  @override
  String get adultAuthRetryAction => 'Try again';

  @override
  String get adultAuthBackToEntryAction => 'Back';

  @override
  String get adultAuthHeroLabel => 'Illustration of a protected adult account';

  @override
  String get adultAuthSafeFootnote => 'You can stop here and return later.';

  @override
  String get adultAuthHelpMessage =>
      'You can return to the previous screen or use a code sent by email to continue.';

  @override
  String get passkeyBackAction => 'Back';

  @override
  String get passkeyHelpAction => 'Help';

  @override
  String get passkeyHelpMessage =>
      'You can try again or use a code sent by email to continue.';

  @override
  String get passkeyHeroLabel =>
      'Illustration of passkey verification on this device';

  @override
  String get passkeyGuideLabel => 'Next steps';

  @override
  String get passkeyDefaultOverline => 'VERIFY ON THIS DEVICE';

  @override
  String get passkeyDefaultTitle => 'Continue with a passkey';

  @override
  String get passkeyDefaultMessage =>
      'A passkey lets this device verify you without a password. You can always cancel.';

  @override
  String get passkeyDefaultFirstStep => 'Tap Continue';

  @override
  String get passkeyDefaultFirstNote => 'No changes have been made.';

  @override
  String get passkeyDefaultSecondStep => 'Follow your device guidance';

  @override
  String get passkeyDefaultSecondNote =>
      'Your device will show how to continue or cancel.';

  @override
  String get passkeyContinueAction => 'Continue with a passkey';

  @override
  String get passkeyAlternativeAction => 'Use another way';

  @override
  String get passkeyLoadingOverline => 'WAITING FOR YOUR DEVICE';

  @override
  String get passkeyLoadingTitle => 'Opening guidance on your device';

  @override
  String get passkeyLoadingMessage =>
      'Follow the guidance shown on your device.';

  @override
  String get passkeyLoadingStatus => 'Your device is checking';

  @override
  String get passkeyLoadingNote =>
      'You can cancel from the guidance on your device.';

  @override
  String get passkeyLoadingAction => 'Waiting for your device…';

  @override
  String get passkeyCancelAction => 'Cancel';

  @override
  String get passkeySuccessOverline => 'CONFIRMED';

  @override
  String get passkeySuccessTitle => 'Verification is complete';

  @override
  String get passkeySuccessMessage =>
      'Your device confirmed you. Continue whenever you are ready.';

  @override
  String get passkeySuccessStatus => 'Completed on this device';

  @override
  String get passkeySuccessNote =>
      'The app does not display or store the information used to verify you.';

  @override
  String get passkeySuccessAction => 'Continue';

  @override
  String get passkeyRecoverableOverline => 'YOU CAN TRY AGAIN';

  @override
  String get passkeyRecoverableTitle => 'Verification is not complete';

  @override
  String get passkeyRecoverableMessage =>
      'The last step was cancelled or interrupted. You can try again.';

  @override
  String get passkeyRecoverableStatus => 'No changes have been made';

  @override
  String get passkeyRecoverableNote =>
      'Try again or choose another way to continue.';

  @override
  String get passkeyRetryAction => 'Try again';

  @override
  String get passkeyBlockingOverline => 'UNABLE TO CONTINUE';

  @override
  String get passkeyBlockingTitle => 'Passkeys are not available';

  @override
  String get passkeyBlockingMessage =>
      'This device cannot verify you with a passkey right now.';

  @override
  String get passkeyBlockingStatus => 'Verification stopped safely';

  @override
  String get passkeyBlockingNote => 'No changes have been made.';

  @override
  String get passkeyOfflineOverline => 'NO NETWORK CONNECTION';

  @override
  String get passkeyOfflineTitle => 'A network connection is needed';

  @override
  String get passkeyOfflineMessage => 'Reconnect before starting verification.';

  @override
  String get passkeyOfflineStatus => 'No request has been sent';

  @override
  String get passkeyOfflineNote =>
      'Reconnect or go back to choose another step.';

  @override
  String get passkeyReconnectAction => 'Try connecting again';

  @override
  String get passkeyPermissionOverline => 'BEFORE YOU CONTINUE';

  @override
  String get passkeyPermissionTitle => 'Your device needs your confirmation';

  @override
  String get passkeyPermissionMessage =>
      'Next, your device will let you continue or cancel.';

  @override
  String get passkeyPermissionFirstStep => 'Open your device guidance';

  @override
  String get passkeyPermissionFirstNote =>
      'It starts only after you choose to continue.';

  @override
  String get passkeyPermissionSecondStep => 'You can always cancel';

  @override
  String get passkeyPermissionSecondNote => 'Cancelling will not verify you.';

  @override
  String get passkeyOpenAction => 'Open verification';

  @override
  String get passkeyLaterAction => 'Not now';

  @override
  String get passkeyDeniedOverline => 'STOPPED SAFELY';

  @override
  String get passkeyDeniedTitle => 'Your device did not continue';

  @override
  String get passkeyDeniedMessage =>
      'Verification was declined or closed before it finished.';

  @override
  String get passkeyDeniedStatus => 'No changes have been made';

  @override
  String get passkeyDeniedNote => 'You can try again or use another way.';

  @override
  String get passkeyExpiredOverline => 'SIGN IN AGAIN';

  @override
  String get passkeyExpiredTitle => 'You need to sign in again';

  @override
  String get passkeyExpiredMessage =>
      'Sign in again to start a new verification.';

  @override
  String get passkeyExpiredStatus => 'The previous step will not continue';

  @override
  String get passkeyExpiredNote => 'The previous action was not recorded.';

  @override
  String get passkeySignInAgainAction => 'Sign in again';

  @override
  String get passkeyConfirmationOverline => 'CHECK BEFORE OPENING';

  @override
  String get passkeyConfirmationTitle => 'Check before continuing';

  @override
  String get passkeyConfirmationMessage =>
      'Make sure this is the device you want to use for verification.';

  @override
  String get passkeyConfirmationFirstStep => 'Continue on this device';

  @override
  String get passkeyConfirmationFirstNote =>
      'Your device will show the next guidance.';

  @override
  String get passkeyConfirmationSecondStep => 'Nothing has been saved';

  @override
  String get passkeyConfirmationSecondNote =>
      'You can still go back before finishing.';

  @override
  String get passkeyConfirmAction => 'Confirm and continue';

  @override
  String get passkeyReducedMotionMessage =>
      'A passkey lets this device verify you; unnecessary motion has been reduced.';

  @override
  String get passkeyLargeTextMessage =>
      'A passkey lets this device verify you. You can cancel and go back.';

  @override
  String get emailCodeBackAction => 'Back';

  @override
  String get emailCodeHelpAction => 'Help';

  @override
  String get emailCodeHelpMessage =>
      'Enter the code from your email, request a new code when available, or go back to change your email.';

  @override
  String get emailCodeHeroLabel =>
      'Illustration of a verification code sent by email';

  @override
  String get emailCodeDefaultOverline => 'VERIFY YOUR EMAIL';

  @override
  String get emailCodeDefaultTitle => 'Enter the code from your email';

  @override
  String get emailCodeDefaultMessage => 'A verification code was sent to';

  @override
  String get emailCodeLargeTextMessage =>
      'A verification code was sent to the email below. The content can scroll without being cut off.';

  @override
  String get emailCodeChangeEmailAction => 'Change email';

  @override
  String get emailCodeFieldLabel => 'Verification code';

  @override
  String get emailCodeFieldHint => 'Enter verification code';

  @override
  String get emailCodeFieldHelper => 'The code can be used only once.';

  @override
  String get emailCodeReducedMotionHelper =>
      'Unnecessary motion has been reduced; the content and actions are unchanged.';

  @override
  String get emailCodeRequiredError =>
      'Enter the verification code from your email.';

  @override
  String get emailCodeDigitsError =>
      'The verification code contains digits only.';

  @override
  String get emailCodeVerifyAction => 'Verify';

  @override
  String get emailCodeVerifyAgainAction => 'Verify again';

  @override
  String get emailCodeResendPrompt => 'Didn\'t receive a code?';

  @override
  String emailCodeResendWait(String time) {
    return 'Send again in $time';
  }

  @override
  String get emailCodeResendAction => 'Send a new code';

  @override
  String get emailCodeLoadingOverline => 'CHECKING';

  @override
  String get emailCodeLoadingTitle => 'Checking the code';

  @override
  String get emailCodeLoadingMessage =>
      'Please wait while the request is checked.';

  @override
  String get emailCodeLoadingStatus => 'The request is being checked';

  @override
  String get emailCodeLoadingNote => 'Keep the app open while this finishes.';

  @override
  String get emailCodeLoadingAction => 'Checking…';

  @override
  String get emailCodeCancelAction => 'Cancel';

  @override
  String get emailCodeSuccessOverline => 'COMPLETE';

  @override
  String get emailCodeSuccessTitle => 'Your email is verified';

  @override
  String get emailCodeSuccessMessage =>
      'The code was confirmed. Continue whenever you are ready.';

  @override
  String get emailCodeSuccessStatus => 'Verification is complete';

  @override
  String get emailCodeSuccessNote => 'The previous code cannot be used again.';

  @override
  String get emailCodeContinueAction => 'Continue';

  @override
  String get emailCodeRecoverableOverline => 'YOU CAN TRY AGAIN';

  @override
  String get emailCodeRecoverableTitle => 'The code did not work';

  @override
  String get emailCodeRecoverableMessage =>
      'The code may be incorrect or no longer valid. Try again.';

  @override
  String get emailCodeRecoverableNote => 'This attempt did not sign you in.';

  @override
  String get emailCodeNeedNewPrompt => 'Need a new code?';

  @override
  String get emailCodeBlockingOverline => 'VERIFICATION PAUSED';

  @override
  String get emailCodeBlockingTitle => 'Unable to continue for now';

  @override
  String get emailCodeBlockingMessage =>
      'There were too many attempts or the service is temporarily unavailable. Return later or choose help.';

  @override
  String get emailCodeBlockingStatus => 'You are not signed in';

  @override
  String get emailCodeBlockingNote =>
      'Please wait before requesting a new code.';

  @override
  String get emailCodeBackActionLabel => 'Go back';

  @override
  String get emailCodeNeedHelpPrompt => 'Need more help?';

  @override
  String get emailCodeNeedHelpAction => 'I need help';

  @override
  String get emailCodeOfflineOverline => 'NO NETWORK CONNECTION';

  @override
  String get emailCodeOfflineTitle => 'A network connection is needed';

  @override
  String get emailCodeOfflineMessage =>
      'Reconnect to send a verification code and continue.';

  @override
  String get emailCodeOfflineStatus => 'No request has been sent';

  @override
  String get emailCodeOfflineNote =>
      'The code has not been verified on this device.';

  @override
  String get emailCodeReconnectAction => 'Try connecting again';

  @override
  String get emailCodeUnsentPrompt => 'No request has been sent.';

  @override
  String get accountRecoveryBackAction => 'Back to sign in';

  @override
  String get accountRecoveryHelpAction => 'Help';

  @override
  String get accountRecoveryHelpMessage =>
      'You can return to sign in or stop here. Nothing changes until verification is complete.';

  @override
  String get accountRecoveryDefaultOverline => 'GET BACK INTO YOUR ACCOUNT';

  @override
  String get accountRecoveryDefaultTitle => 'Let\'s find a safe way back';

  @override
  String get accountRecoveryDefaultMessage =>
      'We will check the information and guide you one step at a time. Nothing changes when you first start.';

  @override
  String get accountRecoveryDefaultAssuranceLabel =>
      'What to know before starting';

  @override
  String get accountRecoveryDefaultAssuranceTitle => 'You remain in control';

  @override
  String get accountRecoveryDefaultAssuranceMessage =>
      'You will know what to do at each step and can stop at any time.';

  @override
  String get accountRecoveryStartAction => 'Start';

  @override
  String get accountRecoveryBackToLoginAction => 'Back to sign in';

  @override
  String get accountRecoveryDefaultFootnote =>
      'Starting here does not change your account information.';

  @override
  String get accountRecoveryDefaultHeroLabel =>
      'A safe path back to your account';

  @override
  String get accountRecoveryLoadingOverline => 'PREPARING';

  @override
  String get accountRecoveryLoadingTitle => 'Preparing the next step';

  @override
  String get accountRecoveryLoadingMessage =>
      'Please wait a moment. Your account information has not changed.';

  @override
  String get accountRecoveryLoadingAssuranceLabel =>
      'Information while you wait';

  @override
  String get accountRecoveryLoadingAssuranceTitle => 'Nothing has changed';

  @override
  String get accountRecoveryLoadingAssuranceMessage =>
      'You can return to sign in if you do not want to keep waiting.';

  @override
  String get accountRecoveryLoadingAction => 'Preparing…';

  @override
  String get accountRecoveryLoadingFootnote =>
      'You can still leave this screen while waiting.';

  @override
  String get accountRecoveryLoadingHeroLabel =>
      'Preparing a path back to your account';

  @override
  String get accountRecoverySuccessOverline => 'COMPLETE';

  @override
  String get accountRecoverySuccessTitle => 'You can return now';

  @override
  String get accountRecoverySuccessMessage =>
      'Verification is complete. Continue into the app whenever you are ready.';

  @override
  String get accountRecoverySuccessAssuranceLabel =>
      'The result that just completed';

  @override
  String get accountRecoverySuccessAssuranceTitle => 'Access is ready';

  @override
  String get accountRecoverySuccessAssuranceMessage =>
      'If you do not recognize this change, choose Help before continuing.';

  @override
  String get accountRecoveryContinueAction => 'Continue';

  @override
  String get accountRecoverySuccessFootnote =>
      'You can always stop here and check again.';

  @override
  String get accountRecoverySuccessHeroLabel =>
      'The path back to your account is ready';

  @override
  String get accountRecoveryConfirmationOverline => 'CHECK BEFORE CONTINUING';

  @override
  String get accountRecoveryConfirmationTitle =>
      'Do you want to keep finding a way back?';

  @override
  String get accountRecoveryConfirmationMessage =>
      'The next step will guide you through verification. Your account has not changed yet.';

  @override
  String get accountRecoveryConfirmationAssuranceLabel => 'Before you decide';

  @override
  String get accountRecoveryConfirmationAssuranceTitle =>
      'You can still go back';

  @override
  String get accountRecoveryConfirmationAssuranceMessage =>
      'Continue only if you recognize this request.';

  @override
  String get accountRecoveryConfirmAction => 'Continue';

  @override
  String get accountRecoveryConfirmationFootnote =>
      'Nothing changes until verification is complete.';

  @override
  String get accountRecoveryConfirmationHeroLabel =>
      'The path back is waiting for your confirmation';

  @override
  String get accountRecoveryRecoverableOverline => 'YOU CAN TRY AGAIN';

  @override
  String get accountRecoveryRecoverableTitle => 'The check did not finish';

  @override
  String get accountRecoveryRecoverableMessage =>
      'The previous step was interrupted. Try again whenever you are ready.';

  @override
  String get accountRecoveryRecoverableAssuranceLabel =>
      'Result of the previous attempt';

  @override
  String get accountRecoveryRecoverableAssuranceTitle => 'Nothing has changed';

  @override
  String get accountRecoveryRecoverableAssuranceMessage =>
      'The previous attempt did not change your account information.';

  @override
  String get accountRecoveryRetryAction => 'Try again';

  @override
  String get accountRecoveryRecoverableFootnote =>
      'You can stop and return later.';

  @override
  String get accountRecoveryRecoverableHeroLabel =>
      'The path back is waiting for another try';

  @override
  String get accountRecoveryBlockingOverline => 'PAUSED SAFELY';

  @override
  String get accountRecoveryBlockingTitle => 'Unable to continue for now';

  @override
  String get accountRecoveryBlockingMessage =>
      'This step has stopped to protect your information. Nothing has changed.';

  @override
  String get accountRecoveryBlockingAssuranceLabel => 'What you can do next';

  @override
  String get accountRecoveryBlockingAssuranceTitle =>
      'You can leave this screen';

  @override
  String get accountRecoveryBlockingAssuranceMessage =>
      'Return to sign in or choose Help if you need support.';

  @override
  String get accountRecoveryBlockingFootnote =>
      'You can return whenever you are ready.';

  @override
  String get accountRecoveryBlockingHeroLabel =>
      'The path back has stopped safely';

  @override
  String get accountRecoveryOfflineOverline => 'NO NETWORK CONNECTION';

  @override
  String get accountRecoveryOfflineTitle => 'A network connection is needed';

  @override
  String get accountRecoveryOfflineMessage =>
      'Reconnect and try again. No request has been sent from this screen.';

  @override
  String get accountRecoveryOfflineAssuranceLabel =>
      'Information while disconnected';

  @override
  String get accountRecoveryOfflineAssuranceTitle =>
      'Your account is unchanged';

  @override
  String get accountRecoveryOfflineAssuranceMessage =>
      'Reconnect or return to sign in; you do not need to keep trying.';

  @override
  String get accountRecoveryReconnectAction => 'Try connecting again';

  @override
  String get accountRecoveryOfflineFootnote =>
      'You can return after this device is connected.';

  @override
  String get accountRecoveryOfflineHeroLabel =>
      'The path back is waiting for a network connection';

  @override
  String get accountRecoveryReadOnlyOverline => 'VIEW GUIDANCE ONLY';

  @override
  String get accountRecoveryReadOnlyTitle => 'You cannot start yet';

  @override
  String get accountRecoveryReadOnlyMessage =>
      'You can read the guidance, but cannot change information from this screen.';

  @override
  String get accountRecoveryReadOnlyAssuranceLabel =>
      'What is currently available';

  @override
  String get accountRecoveryReadOnlyAssuranceTitle =>
      'Your information is unchanged';

  @override
  String get accountRecoveryReadOnlyAssuranceMessage =>
      'No account-changing action is in progress.';

  @override
  String get accountRecoveryReadOnlyFootnote =>
      'Help can guide you to the next safe step.';

  @override
  String get accountRecoveryReadOnlyHeroLabel =>
      'The path back can currently be viewed only';

  @override
  String get accountRecoveryReducedMotionMessage =>
      'We will guide you step by step with unnecessary motion reduced.';

  @override
  String get accountRecoveryReducedMotionAssuranceTitle =>
      'The content and actions are unchanged';

  @override
  String get accountRecoveryReducedMotionAssuranceMessage =>
      'You can stop or go back at any time.';

  @override
  String get accountRecoveryReducedMotionHeroLabel =>
      'A static path back to your account';

  @override
  String get accountRecoveryLargeTextMessage =>
      'We will check the information and guide you step by step.';

  @override
  String get accountRecoveryLargeTextAssuranceMessage =>
      'You can stop or go back at any time.';

  @override
  String get accountRecoveryLargeTextFootnote =>
      'Nothing changes when you first start.';

  @override
  String get recentAuthBackAction => 'Back';

  @override
  String get recentAuthHelpAction => 'Help';

  @override
  String get recentAuthHelpMessage =>
      'You can go back without changing anything, or use a code sent by email if a passkey is unavailable.';

  @override
  String get recentAuthDefaultOverline => 'PROTECTING YOUR ACTION';

  @override
  String get recentAuthDefaultTitle => 'Verify again to continue';

  @override
  String recentAuthDefaultMessage(String action) {
    return 'To $action, verify that it is you.';
  }

  @override
  String get recentAuthDefaultStatusTitle => 'Nothing has changed yet';

  @override
  String get recentAuthDefaultStatusMessage =>
      'A passkey lets this device verify you without entering a password.';

  @override
  String get recentAuthPasskeyAction => 'Verify with a passkey';

  @override
  String get recentAuthEmailAction => 'Use a code sent by email';

  @override
  String get recentAuthDefaultFootnote =>
      'You can go back; the pending action has not been performed.';

  @override
  String get recentAuthDefaultHeroLabel =>
      'Protection symbol for verifying again';

  @override
  String get recentAuthLoadingOverline => 'VERIFYING';

  @override
  String get recentAuthLoadingTitle => 'Checking securely';

  @override
  String get recentAuthLoadingMessage =>
      'Follow the guidance on your device or wait for the request to finish.';

  @override
  String get recentAuthLoadingStatusTitle => 'The action is still waiting';

  @override
  String get recentAuthLoadingStatusMessage =>
      'The app continues only after verification succeeds.';

  @override
  String get recentAuthLoadingAction => 'Verifying…';

  @override
  String get recentAuthLoadingFootnote =>
      'Closing the device guidance will not perform the pending action.';

  @override
  String get recentAuthLoadingHeroLabel =>
      'Symbol for verification in progress';

  @override
  String get recentAuthSuccessOverline => 'VERIFIED';

  @override
  String get recentAuthSuccessTitle => 'Verification is complete';

  @override
  String recentAuthSuccessMessage(String action) {
    return 'You can return to $action.';
  }

  @override
  String get recentAuthSuccessStatusTitle => 'Only verification is complete';

  @override
  String get recentAuthSuccessStatusMessage =>
      'The pending action is not performed until you continue at the next step.';

  @override
  String get recentAuthContinueAction => 'Continue';

  @override
  String get recentAuthSuccessFootnote =>
      'This result is limited to the requested action and a short period.';

  @override
  String get recentAuthSuccessHeroLabel => 'Symbol for completed verification';

  @override
  String get recentAuthEmailOverline => 'CODE SENT BY EMAIL';

  @override
  String get recentAuthEmailTitle => 'Enter the verification code';

  @override
  String get recentAuthEmailMessage =>
      'Enter the code sent to the email used for this account.';

  @override
  String get recentAuthEmailStatusTitle => 'The code works once';

  @override
  String get recentAuthEmailStatusMessage =>
      'Do not share the code. The app does not display or retain it after checking.';

  @override
  String get recentAuthVerifyCodeAction => 'Verify code';

  @override
  String get recentAuthPasskeyAlternativeAction => 'Use a passkey';

  @override
  String get recentAuthEmailFootnote =>
      'If the code has not arrived, you can go back and try again later.';

  @override
  String get recentAuthEmailHeroLabel =>
      'Symbol for a verification code sent by email';

  @override
  String get recentAuthCodeLabel => 'Verification code';

  @override
  String get recentAuthCodeHint => 'Enter the code from the email';

  @override
  String get recentAuthCodeHelper => 'The code contains digits and works once.';

  @override
  String get recentAuthCodeRequired =>
      'Enter the verification code from the email.';

  @override
  String get recentAuthCodeDigitsOnly =>
      'The verification code contains digits only.';

  @override
  String get recentAuthConfirmationOverline => 'CHECK BEFORE CONTINUING';

  @override
  String get recentAuthConfirmationTitle => 'You are about to verify again';

  @override
  String recentAuthConfirmationMessage(String action) {
    return 'Verify to return and $action.';
  }

  @override
  String get recentAuthConfirmationStatusTitle => 'You control the next step';

  @override
  String get recentAuthConfirmationStatusMessage =>
      'Verification does not perform the pending action automatically.';

  @override
  String get recentAuthConfirmationFootnote =>
      'You can stop or go back at any time.';

  @override
  String get recentAuthConfirmationHeroLabel =>
      'Check symbol before verifying again';

  @override
  String get recentAuthRecoverableOverline => 'YOU CAN TRY AGAIN';

  @override
  String get recentAuthRecoverableTitle => 'Verification did not finish';

  @override
  String get recentAuthRecoverableMessage =>
      'The last step was cancelled or interrupted. You can try again.';

  @override
  String get recentAuthRecoverableStatusTitle => 'Nothing has changed';

  @override
  String get recentAuthRecoverableStatusMessage =>
      'Try again with a passkey or use a code sent by email.';

  @override
  String get recentAuthRetryAction => 'Try again';

  @override
  String get recentAuthRecoverableFootnote =>
      'The pending action has not been performed.';

  @override
  String get recentAuthRecoverableHeroLabel =>
      'Symbol for verification that can be retried';

  @override
  String get recentAuthBlockingOverline => 'STOPPED SAFELY';

  @override
  String get recentAuthBlockingTitle => 'Verification is unavailable for now';

  @override
  String get recentAuthBlockingMessage =>
      'Verification cannot be used right now. You can go back or choose Help.';

  @override
  String get recentAuthBlockingStatusTitle => 'Nothing has been changed';

  @override
  String get recentAuthBlockingStatusMessage =>
      'The app stopped before the pending action began.';

  @override
  String get recentAuthBlockingFootnote => 'You can return when you are ready.';

  @override
  String get recentAuthBlockingHeroLabel =>
      'Symbol for verification stopped safely';

  @override
  String get recentAuthOfflineOverline => 'NO NETWORK CONNECTION';

  @override
  String get recentAuthOfflineTitle => 'A network connection is needed';

  @override
  String get recentAuthOfflineMessage =>
      'Reconnect and try again. The pending action has not been performed.';

  @override
  String get recentAuthOfflineStatusTitle => 'No new request was sent';

  @override
  String get recentAuthOfflineStatusMessage =>
      'The app will not treat verification as complete without a connection.';

  @override
  String get recentAuthReconnectAction => 'Try connecting again';

  @override
  String get recentAuthOfflineFootnote =>
      'You can go back and continue after this device is connected.';

  @override
  String get recentAuthOfflineHeroLabel =>
      'Symbol for verification waiting for a connection';

  @override
  String get recentAuthPermissionOverline => 'BEFORE OPENING GUIDANCE';

  @override
  String get recentAuthPermissionTitle => 'Your device needs confirmation';

  @override
  String get recentAuthPermissionMessage =>
      'The device will let you choose how to verify or cancel.';

  @override
  String get recentAuthPermissionStatusTitle => 'It starts only when you agree';

  @override
  String get recentAuthPermissionStatusMessage =>
      'You can use a code sent by email instead of opening device guidance.';

  @override
  String get recentAuthPermissionFootnote =>
      'Cancelling will not perform the pending action.';

  @override
  String get recentAuthPermissionHeroLabel =>
      'Symbol for a device waiting for confirmation';

  @override
  String get recentAuthDeniedOverline => 'STOPPED SAFELY';

  @override
  String get recentAuthDeniedTitle => 'The device did not allow the next step';

  @override
  String get recentAuthDeniedMessage =>
      'Verification guidance was declined or closed before it finished.';

  @override
  String get recentAuthDeniedStatusTitle => 'Nothing has changed';

  @override
  String get recentAuthDeniedStatusMessage =>
      'You can try again or use a code sent by email.';

  @override
  String get recentAuthDeniedFootnote =>
      'The pending action has not been performed.';

  @override
  String get recentAuthDeniedHeroLabel =>
      'Symbol for a device that did not allow verification';

  @override
  String get recentAuthExpiredOverline => 'SIGN IN AGAIN';

  @override
  String get recentAuthExpiredTitle => 'Your sign-in is no longer valid';

  @override
  String get recentAuthExpiredMessage =>
      'Sign in again to start a new verification.';

  @override
  String get recentAuthExpiredStatusTitle => 'The old step will not continue';

  @override
  String get recentAuthExpiredStatusMessage =>
      'The pending action has not been performed.';

  @override
  String get recentAuthSignInAgainAction => 'Sign in again';

  @override
  String get recentAuthExpiredFootnote =>
      'After signing in, open the action you want to perform again.';

  @override
  String get recentAuthExpiredHeroLabel => 'Symbol requesting sign-in again';

  @override
  String recentAuthReducedMotionMessage(String action) {
    return 'To $action, verify that it is you; unnecessary motion has been reduced.';
  }

  @override
  String recentAuthLargeTextMessage(String action) {
    return 'To $action, verify that it is you. The content scrolls without clipping.';
  }

  @override
  String get recentAuthActionRecovery => 'regain access to the account';

  @override
  String get recentAuthActionFactorChange => 'change how you sign in';

  @override
  String get recentAuthActionOwnerTransfer => 'transfer primary management';

  @override
  String get recentAuthActionRevokeAll => 'sign out from all devices';

  @override
  String get recentAuthActionMemberChange => 'change a member\'s access';

  @override
  String get recentAuthActionChildArchive => 'archive a child profile';

  @override
  String get recentAuthActionDeviceRevoke => 'remove a device from the account';

  @override
  String get recentAuthActionSessionRevoke => 'end another sign-in';

  @override
  String get recentAuthActionGeneric => 'continue this action';

  @override
  String get recentAuthDevelopmentAction => 'Open verification step';

  @override
  String get recentAuthDevelopmentCompleted =>
      'Verification is complete. No security change has been performed.';

  @override
  String get dataTransparencyDevelopmentAction => 'Open data explanation';

  @override
  String get dataTransparencyHelpAction => 'Help';

  @override
  String get dataTransparencyHelpMessage =>
      'You can review how information is used and return without saving a change.';

  @override
  String get dataTransparencyMapLabel =>
      'A map showing that you control your information';

  @override
  String get dataTransparencyPrinciplesLabel =>
      'What to know before continuing';

  @override
  String get dataTransparencyCoreTitle => 'You';

  @override
  String get dataTransparencyCoreMessage => 'decide';

  @override
  String get dataTransparencyNodePurpose => 'Clear purpose';

  @override
  String get dataTransparencyNodeMinimum => 'Only enough';

  @override
  String get dataTransparencyNodeReview => 'Review';

  @override
  String get dataTransparencyDefaultOverline => 'CLEAR FROM THE START';

  @override
  String get dataTransparencyDefaultTitle => 'You always know what is used';

  @override
  String get dataTransparencyDefaultMessage =>
      'Every item has a clear purpose. You can review it before making a choice.';

  @override
  String get dataTransparencyDefaultStatus =>
      'This page has not saved a change';

  @override
  String get dataTransparencyDefaultAction => 'View the choices';

  @override
  String get dataTransparencyDefaultFootnote =>
      'You will see the purpose before deciding.';

  @override
  String get dataTransparencyPrincipleOneTitle => 'Only what is needed';

  @override
  String get dataTransparencyPrincipleOneMessage =>
      'A preferred name is optional; age group and language help adapt the content.';

  @override
  String get dataTransparencyPrincipleTwoTitle => 'No sensitive details';

  @override
  String get dataTransparencyPrincipleTwoMessage =>
      'An exact date of birth, photo, or voice is not requested.';

  @override
  String get dataTransparencyPrincipleThreeTitle =>
      'No behavioural advertising';

  @override
  String get dataTransparencyPrincipleThreeMessage =>
      'Information in a child profile is not used to target advertising.';

  @override
  String get dataTransparencyLoadingOverline => 'GETTING READY';

  @override
  String get dataTransparencyLoadingTitle => 'Opening the explanation';

  @override
  String get dataTransparencyLoadingMessage =>
      'The app is checking that you see the latest information.';

  @override
  String get dataTransparencyLoadingStatus => 'Preparing the information';

  @override
  String get dataTransparencyLoadingAction => 'Preparing';

  @override
  String get dataTransparencyLoadingFootnote =>
      'No choice is recorded while you wait.';

  @override
  String get dataTransparencyLoadingDetailOneTitle => 'Getting the content';

  @override
  String get dataTransparencyLoadingDetailOneMessage =>
      'This may take a few seconds.';

  @override
  String get dataTransparencyLoadingDetailTwoTitle => 'No choice yet';

  @override
  String get dataTransparencyLoadingDetailTwoMessage =>
      'No change is recorded while you wait.';

  @override
  String get dataTransparencyLoadingDetailThreeTitle => 'You stay in control';

  @override
  String get dataTransparencyLoadingDetailThreeMessage =>
      'Continue only after the information is ready.';

  @override
  String get dataTransparencySuccessOverline => 'INFORMATION IS READY';

  @override
  String get dataTransparencySuccessTitle => 'You can review each choice';

  @override
  String get dataTransparencySuccessMessage =>
      'The purpose of each item will be explained before you decide.';

  @override
  String get dataTransparencySuccessStatus => 'The explanation has loaded';

  @override
  String get dataTransparencySuccessFootnote => 'No choice has been recorded.';

  @override
  String get dataTransparencyRecoverableOverline =>
      'SOME INFORMATION IS MISSING';

  @override
  String get dataTransparencyRecoverableTitle => 'Shall we try again?';

  @override
  String get dataTransparencyRecoverableMessage =>
      'Part of the explanation did not load. No choice has been recorded.';

  @override
  String get dataTransparencyRecoverableStatus => 'It is safe to try again';

  @override
  String get dataTransparencyRecoverableAction => 'Try again';

  @override
  String get dataTransparencyRecoverableFootnote =>
      'Trying again does not change your choices.';

  @override
  String get dataTransparencyRecoverableDetailOneTitle => 'What happened';

  @override
  String get dataTransparencyRecoverableDetailOneMessage =>
      'The connection was interrupted while getting information.';

  @override
  String get dataTransparencyRecoverableDetailTwoTitle => 'Your information';

  @override
  String get dataTransparencyRecoverableDetailTwoMessage =>
      'No choice was sent.';

  @override
  String get dataTransparencyRecoverableDetailThreeTitle => 'What you can do';

  @override
  String get dataTransparencyRecoverableDetailThreeMessage =>
      'Try again or return safely.';

  @override
  String get dataTransparencyBlockingOverline => 'CANNOT OPEN THIS YET';

  @override
  String get dataTransparencyBlockingTitle => 'This part is not ready';

  @override
  String get dataTransparencyBlockingMessage =>
      'The app stopped here so it does not show missing or outdated information.';

  @override
  String get dataTransparencyBlockingStatus => 'Stopped safely';

  @override
  String get dataTransparencyBlockingFootnote =>
      'You can return later without losing a choice.';

  @override
  String get dataTransparencyBlockingDetailOneTitle => 'No change';

  @override
  String get dataTransparencyBlockingDetailOneMessage =>
      'No choice has been recorded.';

  @override
  String get dataTransparencyBlockingDetailTwoTitle => 'You can return';

  @override
  String get dataTransparencyBlockingDetailTwoMessage =>
      'Other parts of the app remain unchanged.';

  @override
  String get dataTransparencyBlockingDetailThreeTitle => 'If you need support';

  @override
  String get dataTransparencyBlockingDetailThreeMessage =>
      'Open Help to see how to get in touch.';

  @override
  String get dataTransparencyOfflineOverline => 'A CONNECTION IS NEEDED';

  @override
  String get dataTransparencyOfflineTitle =>
      'Connect to see the latest information';

  @override
  String get dataTransparencyOfflineMessage =>
      'The explanation needs to be updated before you review the choices.';

  @override
  String get dataTransparencyOfflineStatus => 'Waiting for a connection';

  @override
  String get dataTransparencyOfflineAction => 'Try connecting again';

  @override
  String get dataTransparencyOfflineFootnote =>
      'No choice is saved without a connection.';

  @override
  String get dataTransparencyOfflineDetailOneTitle => 'Nothing was sent';

  @override
  String get dataTransparencyOfflineDetailOneMessage =>
      'This page has not recorded a choice.';

  @override
  String get dataTransparencyOfflineDetailTwoTitle => 'Why connect';

  @override
  String get dataTransparencyOfflineDetailTwoMessage =>
      'You need to see the latest information.';

  @override
  String get dataTransparencyOfflineDetailThreeTitle =>
      'When the connection returns';

  @override
  String get dataTransparencyOfflineDetailThreeMessage =>
      'Try connecting again to continue.';

  @override
  String get dataTransparencyExpiredOverline => 'SIGN IN AGAIN TO CONTINUE';

  @override
  String get dataTransparencyExpiredTitle => 'Your sign-in has ended';

  @override
  String get dataTransparencyExpiredMessage =>
      'Sign in again to protect your information and return to the explanation.';

  @override
  String get dataTransparencyExpiredStatus => 'Paused safely';

  @override
  String get dataTransparencyExpiredAction => 'Sign in again';

  @override
  String get dataTransparencyExpiredFootnote =>
      'After signing in, you can review everything before deciding.';

  @override
  String get dataTransparencyExpiredDetailOneTitle =>
      'Your choice was not recorded';

  @override
  String get dataTransparencyExpiredDetailOneMessage => 'No change was sent.';

  @override
  String get dataTransparencyExpiredDetailTwoTitle =>
      'Information stays protected';

  @override
  String get dataTransparencyExpiredDetailTwoMessage =>
      'This page stopped at a safe point.';

  @override
  String get dataTransparencyExpiredDetailThreeTitle => 'How to continue';

  @override
  String get dataTransparencyExpiredDetailThreeMessage =>
      'Sign in again, then review the information before choosing.';

  @override
  String get dataTransparencyReadOnlyOverline => 'VIEW ONLY FOR NOW';

  @override
  String get dataTransparencyReadOnlyTitle =>
      'You can still read the information';

  @override
  String get dataTransparencyReadOnlyMessage =>
      'The principles remain available, but choices cannot be changed right now.';

  @override
  String get dataTransparencyReadOnlyStatus =>
      'Choices cannot be changed right now';

  @override
  String get dataTransparencyReadOnlyAction => 'Continue reading';

  @override
  String get dataTransparencyReadOnlyFootnote =>
      'Reading this information does not change an existing choice.';

  @override
  String get dataTransparencyConfirmationOverline =>
      'BEFORE OPENING THE CHOICES';

  @override
  String get dataTransparencyConfirmationTitle =>
      'Would you like to review each choice?';

  @override
  String get dataTransparencyConfirmationMessage =>
      'The next page will explain the purpose of each item. Nothing has been saved.';

  @override
  String get dataTransparencyConfirmationStatus =>
      'This only opens more information';

  @override
  String get dataTransparencyConfirmationAction => 'Open the choices';

  @override
  String get dataTransparencyConfirmationStayAction => 'Stay here';

  @override
  String get dataTransparencyConfirmationFootnote =>
      'Opening the next page does not mean that you agree.';

  @override
  String get dataTransparencyConfirmationDetailOneTitle =>
      'What you are about to do';

  @override
  String get dataTransparencyConfirmationDetailOneMessage =>
      'Open the detailed explanation.';

  @override
  String get dataTransparencyConfirmationDetailTwoTitle =>
      'What has not happened';

  @override
  String get dataTransparencyConfirmationDetailTwoMessage =>
      'No choice has been recorded.';

  @override
  String get dataTransparencyConfirmationDetailThreeTitle => 'You can stop';

  @override
  String get dataTransparencyConfirmationDetailThreeMessage =>
      'Return at any time before deciding.';

  @override
  String get dataTransparencyReducedMotionMessage =>
      'Every item has a clear purpose; unnecessary motion has been reduced.';

  @override
  String get dataTransparencyLargeTitle => 'You know what is used';

  @override
  String get dataTransparencyLargeMessage =>
      'Review the purpose before choosing. The content scrolls without clipping.';

  @override
  String get dataTransparencyLargeFootnote =>
      'You see the purpose before deciding.';

  @override
  String get dataTransparencyLargePrincipleOneMessage =>
      'A preferred name is optional.';

  @override
  String get dataTransparencyLargePrincipleTwoMessage =>
      'An exact date of birth, photo, or voice is not needed.';

  @override
  String get dataTransparencyLargePrincipleThreeMessage =>
      'A child profile is not used to target advertising.';

  @override
  String get householdCreationDevelopmentAction => 'Open family space creation';

  @override
  String get householdCreationBackLabel => 'Return to the data explanation';

  @override
  String get householdCreationHelpAction => 'Help';

  @override
  String get householdCreationHelpMessage =>
      'You can return without creating a family space or review help before continuing.';

  @override
  String get householdCreationIllustrationLabel =>
      'Illustration of a shared family space';

  @override
  String get householdCreationSettingsLabel =>
      'Vietnam region and Vietnamese language';

  @override
  String get householdCreationNameLabel => 'Display name';

  @override
  String get householdCreationOptionalLabel => 'Optional';

  @override
  String get householdCreationNameHint => 'For example: Sunshine Home';

  @override
  String get householdCreationNameTooLong =>
      'The display name cannot exceed 120 characters.';

  @override
  String get householdCreationRegionLabel => 'Region';

  @override
  String get householdCreationRegionVietnam => 'Vietnam';

  @override
  String get householdCreationLanguageLabel => 'Language';

  @override
  String get householdCreationLanguageVietnamese => 'Vietnamese';

  @override
  String get householdCreationCreateAction => 'Create family space';

  @override
  String get householdCreationContinueAction => 'Continue';

  @override
  String get householdCreationDefaultOverline => 'START SIMPLY';

  @override
  String get householdCreationDefaultTitle => 'Create a space for your family';

  @override
  String get householdCreationDefaultMessage =>
      'A shared place for adults to manage cards and profiles. This step does not create a child profile.';

  @override
  String get householdCreationDefaultAssuranceTitle =>
      'You will manage this space first';

  @override
  String get householdCreationDefaultAssuranceMessage =>
      'No child profile or invitation is created at this step.';

  @override
  String get householdCreationDefaultFootnote =>
      'The space is created only after you choose the button above.';

  @override
  String get householdCreationLoadingOverline => 'CREATING SAFELY';

  @override
  String get householdCreationLoadingTitle => 'Creating the family space';

  @override
  String get householdCreationLoadingMessage =>
      'The app is completing the space and its first management access together.';

  @override
  String get householdCreationLoadingAssuranceTitle =>
      'Waiting for confirmation';

  @override
  String get householdCreationLoadingAssuranceMessage =>
      'The create button is locked to prevent a duplicate request.';

  @override
  String get householdCreationLoadingAction => 'Creating';

  @override
  String get householdCreationLoadingFootnote =>
      'Success is not shown until every required change finishes together.';

  @override
  String get householdCreationSuccessOverline => 'COMPLETED';

  @override
  String get householdCreationSuccessTitle => 'Your family space is ready';

  @override
  String get householdCreationSuccessMessage =>
      'You can continue from a shared place with clear management.';

  @override
  String get householdCreationSuccessAssuranceTitle =>
      'Created with the first management access';

  @override
  String get householdCreationSuccessAssuranceMessage =>
      'No child profile or invitation has been created.';

  @override
  String get householdCreationSuccessFootnote =>
      'Continuing does not automatically create a profile or invitation.';

  @override
  String get householdCreationRecoverableOverline => 'NOT YET CONFIRMED';

  @override
  String get householdCreationRecoverableTitle =>
      'The result is not confirmed yet';

  @override
  String get householdCreationRecoverableMessage =>
      'The app has not received the final response. You can retry the same creation.';

  @override
  String get householdCreationRecoverableAssuranceTitle =>
      'This is not sent as a new creation';

  @override
  String get householdCreationRecoverableAssuranceMessage =>
      'Retrying continues the previous request to avoid a duplicate.';

  @override
  String get householdCreationRecoverableFootnote =>
      'The display name is not recorded in the app activity log.';

  @override
  String get householdCreationConflictTitle =>
      'The repeated information no longer matches';

  @override
  String get householdCreationConflictMessage =>
      'The app will not continue to avoid an incorrect creation. Return and open the latest information.';

  @override
  String get householdCreationConflictAssuranceMessage =>
      'No new change was recorded from this repeat request.';

  @override
  String get householdCreationBlockingOverline => 'CANNOT COMPLETE YET';

  @override
  String get householdCreationBlockingTitle => 'The space was not created';

  @override
  String get householdCreationBlockingMessage =>
      'A required part could not finish safely. Return or open help.';

  @override
  String get householdCreationLimitTitle =>
      'You cannot create another space yet';

  @override
  String get householdCreationLimitMessage =>
      'You have reached the number of family spaces you can join.';

  @override
  String get householdCreationBlockingAssuranceTitle =>
      'No change was completed';

  @override
  String get householdCreationBlockingAssuranceMessage =>
      'No partial space or management access was retained.';

  @override
  String get householdCreationBlockingFootnote =>
      'This page does not offer a price, upgrade, or purchase path.';

  @override
  String get householdCreationOfflineOverline => 'NO CONNECTION';

  @override
  String get householdCreationOfflineTitle => 'Connect to create the space';

  @override
  String get householdCreationOfflineMessage =>
      'The information on screen was not sent. Reconnect and try again.';

  @override
  String get householdCreationOfflineAssuranceTitle =>
      'The space is not confirmed';

  @override
  String get householdCreationOfflineAssuranceMessage =>
      'The app does not report completion without a response.';

  @override
  String get householdCreationOfflineFootnote =>
      'Retrying continues the same creation.';

  @override
  String get householdCreationDeniedOverline => 'CANNOT CREATE YET';

  @override
  String get householdCreationDeniedTitle => 'You cannot create this space';

  @override
  String get householdCreationDeniedMessage =>
      'Your current access does not allow this step.';

  @override
  String get householdCreationDeniedAssuranceTitle =>
      'Family information remains unchanged';

  @override
  String get householdCreationDeniedAssuranceMessage =>
      'No space, child profile, or invitation was created.';

  @override
  String get householdCreationDeniedFootnote => 'You can return or open help.';

  @override
  String get householdCreationExpiredOverline => 'SIGN IN AGAIN';

  @override
  String get householdCreationExpiredTitle => 'Your sign-in has expired';

  @override
  String get householdCreationExpiredMessage =>
      'Sign in again before creating a family space.';

  @override
  String get householdCreationExpiredAssuranceTitle =>
      'The creation result is not confirmed';

  @override
  String get householdCreationExpiredAssuranceMessage =>
      'The app does not treat the space as created in this sign-in.';

  @override
  String get householdCreationExpiredFootnote =>
      'Information on screen is not resent automatically.';

  @override
  String get householdCreationReducedMotionMessage =>
      'A shared place for adults to manage cards and profiles; decorative motion has been reduced.';

  @override
  String get householdCreationLargeTitle => 'Create a family space';

  @override
  String get householdCreationLargeMessage =>
      'The display name is optional. Content scrolls and every action remains reachable.';

  @override
  String get householdCreationLargeFootnote =>
      'You can scroll to review everything before creating.';

  @override
  String get familyInvitationDevelopmentAction => 'Open member invitation';

  @override
  String get familyInvitationBackLabel => 'Return to the member list';

  @override
  String get familyInvitationHelpAction => 'Help';

  @override
  String get familyInvitationHelpMessage =>
      'You can return without creating an invitation or review each access choice before continuing.';

  @override
  String get familyInvitationProgressLabel => 'Invitation creation progress';

  @override
  String get familyInvitationProgressInformation => 'Information';

  @override
  String get familyInvitationProgressReview => 'Review';

  @override
  String get familyInvitationProgressNext => 'Next: review';

  @override
  String get familyInvitationProgressFinal => 'Final step before creation';

  @override
  String get familyInvitationDefaultOverline => 'INVITE WITH CLEAR ACCESS';

  @override
  String get familyInvitationDefaultTitle => 'Invite an adult';

  @override
  String get familyInvitationDefaultMessage =>
      'Choose what they can see before creating the invitation.';

  @override
  String get familyInvitationConfirmationOverline => 'CHECK BEFORE CREATING';

  @override
  String get familyInvitationConfirmationTitle => 'Is everything correct?';

  @override
  String get familyInvitationConfirmationMessage =>
      'The recipient will see how they participate and which profiles are shared.';

  @override
  String get familyInvitationLoadingOverline => 'CREATING INVITATION';

  @override
  String get familyInvitationLoadingTitle => 'Please wait a moment';

  @override
  String get familyInvitationLoadingMessage =>
      'The app is confirming the information. There is no need to submit again.';

  @override
  String get familyInvitationSuccessOverline => 'INVITATION CREATED';

  @override
  String get familyInvitationSuccessTitle => 'Waiting for the recipient';

  @override
  String get familyInvitationSuccessMessage =>
      'The invitation was recorded and is waiting for the recipient to accept.';

  @override
  String get familyInvitationRecoverableOverline => 'INVITATION NOT CONFIRMED';

  @override
  String get familyInvitationRecoverableTitle =>
      'The result is not confirmed yet';

  @override
  String get familyInvitationRecoverableMessage =>
      'The information remains visible so you can review it and try again.';

  @override
  String get familyInvitationBlockingOverline => 'STOPPED SAFELY';

  @override
  String get familyInvitationBlockingTitle =>
      'The invitation cannot be created yet';

  @override
  String get familyInvitationBlockingMessage =>
      'The app could not complete this change. You can return or open help.';

  @override
  String get familyInvitationLimitTitle =>
      'The family already has the allowed caregivers';

  @override
  String get familyInvitationLimitMessage =>
      'Review the current member list before inviting another person.';

  @override
  String get familyInvitationOfflineOverline => 'NO NETWORK CONNECTION';

  @override
  String get familyInvitationOfflineTitle =>
      'The invitation cannot be created yet';

  @override
  String get familyInvitationOfflineMessage =>
      'Reconnect and try again. The information on screen was not sent.';

  @override
  String get familyInvitationDeniedOverline =>
      'FAMILY INFORMATION IS PROTECTED';

  @override
  String get familyInvitationDeniedTitle => 'You cannot invite another person';

  @override
  String get familyInvitationDeniedMessage =>
      'Your current access does not allow changes to this family\'s members.';

  @override
  String get familyInvitationExpiredOverline => 'SIGN IN AGAIN';

  @override
  String get familyInvitationExpiredTitle => 'Verify again before continuing';

  @override
  String get familyInvitationExpiredMessage =>
      'Sign in again to protect the information before creating the invitation.';

  @override
  String get familyInvitationEmailLabel => 'Recipient email';

  @override
  String get familyInvitationEmailHelper =>
      'Each adult uses a separate account.';

  @override
  String get familyInvitationEmailRequired => 'Enter the recipient email.';

  @override
  String get familyInvitationEmailInvalid => 'Check the email address.';

  @override
  String get familyInvitationEmailTooLong =>
      'The email cannot exceed 320 characters.';

  @override
  String get familyInvitationParticipationLabel => 'How they participate';

  @override
  String get familyInvitationCaregiverRole => 'Caregiver';

  @override
  String get familyInvitationCaregiverHelp =>
      'Can play together and view the profiles you choose.';

  @override
  String get familyInvitationAdminRole => 'Co-manager';

  @override
  String get familyInvitationAdminHelp =>
      'Can manage members and profiles within the allowed limits.';

  @override
  String get familyInvitationAccessTitle => 'What they can view';

  @override
  String get familyInvitationAccessHelper =>
      'You can change this before creating the invitation';

  @override
  String get familyInvitationNoChildAccess => 'No profile is shared';

  @override
  String get familyInvitationContentTitle => 'Content they can use';

  @override
  String get familyInvitationContentValue => 'Based on the shared profiles';

  @override
  String get familyInvitationExpiryLabel => 'Can respond until';

  @override
  String get familyInvitationExpiryHelper =>
      'The invitation can be used only once.';

  @override
  String get familyInvitationRecipientNotAuthorizedTitle =>
      'The invited person does not have access yet.';

  @override
  String get familyInvitationRecipientNotAuthorizedMessage =>
      'Access takes effect only after they accept.';

  @override
  String get familyInvitationNotChangedTitle =>
      'No invitation or new access was created.';

  @override
  String get familyInvitationNotChangedMessage =>
      'Current family information remains unchanged.';

  @override
  String get familyInvitationDeliveryBoundary =>
      'The app only confirms that the invitation was created; delivery to the recipient is not confirmed at this step.';

  @override
  String get familyInvitationReviewAction => 'Review invitation';

  @override
  String get familyInvitationConfirmAction => 'Confirm and create';

  @override
  String get familyInvitationCreatingAction => 'Creating';

  @override
  String get familyInvitationRetryAction => 'Try again';

  @override
  String get familyInvitationBackAction => 'Go back';

  @override
  String get familyInvitationCancelAction => 'Cancel';

  @override
  String get familyInvitationEditAction => 'Edit';

  @override
  String get familyInvitationMemberListAction => 'Return to member list';

  @override
  String get familyInvitationInviteAnotherAction => 'Invite another person';

  @override
  String get familyInvitationSignInAction => 'Sign in again';

  @override
  String get familyInvitationStageLabel =>
      'Illustration of an invitation connecting an adult to the family';

  @override
  String get familyInvitationFieldSummaryLabel =>
      'Invitation information to be created';

  @override
  String get familyMembersDevelopmentAction => 'Open member directory';

  @override
  String get familyMembersBackLabel => 'Return to the family area';

  @override
  String get familyMembersHelpAction => 'Help';

  @override
  String get familyMembersHelpMessage =>
      'This list is for viewing information. Every access change has a separate review step.';

  @override
  String get familyMembersDetailsUnavailableMessage =>
      'Details will open in the next member-management step.';

  @override
  String get familyMembersStageLabel =>
      'Illustration of adults participating in one family';

  @override
  String get familyMembersDefaultOverline => 'A CLEAR CARE CIRCLE';

  @override
  String get familyMembersDefaultTitle => 'Who is in the family?';

  @override
  String get familyMembersDefaultMessage =>
      'Each adult uses a separate account. You can see who participates and which invitations are pending.';

  @override
  String get familyMembersLoadingOverline => 'UPDATING';

  @override
  String get familyMembersLoadingTitle => 'Getting the latest list';

  @override
  String get familyMembersLoadingMessage =>
      'Family information appears after it is confirmed.';

  @override
  String get familyMembersEmptyOverline => 'NO PENDING INVITATIONS';

  @override
  String get familyMembersEmptyMessage =>
      'Current participants remain unchanged. You can invite another adult when needed.';

  @override
  String get familyMembersSuccessOverline => 'INVITATION ADDED';

  @override
  String get familyMembersSuccessTitle =>
      'The invitation is awaiting a response';

  @override
  String get familyMembersSuccessMessage =>
      'The new invitation was recorded. The recipient has no access before accepting.';

  @override
  String get familyMembersRecoverableOverline => 'NOT UPDATED YET';

  @override
  String get familyMembersRecoverableTitle => 'Showing saved information';

  @override
  String get familyMembersRecoverableMessage =>
      'The latest list could not be loaded. You can view the saved copy and try again.';

  @override
  String get familyMembersBlockingOverline => 'STOPPED SAFELY';

  @override
  String get familyMembersBlockingTitle => 'The list cannot be shown yet';

  @override
  String get familyMembersBlockingMessage =>
      'The required information could not be confirmed in full. No family data is displayed.';

  @override
  String get familyMembersOfflineOverline => 'NO NETWORK CONNECTION';

  @override
  String get familyMembersOfflineTitle => 'Reconnect to manage members';

  @override
  String get familyMembersOfflineMessage =>
      'You can view the latest saved copy, but cannot open any change steps yet.';

  @override
  String get familyMembersDeniedOverline => 'FAMILY INFORMATION IS PROTECTED';

  @override
  String get familyMembersDeniedTitle => 'You cannot view this list';

  @override
  String get familyMembersDeniedMessage =>
      'Your current access does not allow viewing this family\'s members or invitations.';

  @override
  String get familyMembersExpiredOverline => 'SIGN IN AGAIN';

  @override
  String get familyMembersExpiredTitle => 'Your sign-in has expired';

  @override
  String get familyMembersExpiredMessage =>
      'Sign in again to protect member information. No change was made.';

  @override
  String get familyMembersReadOnlyOverline => 'YOUR INFORMATION';

  @override
  String get familyMembersReadOnlyTitle => 'Your access in this family';

  @override
  String get familyMembersReadOnlyMessage =>
      'You can only view your own information. Other people and invitations are hidden.';

  @override
  String get familyMembersReadOnlyAssuranceTitle => 'You are viewing only';

  @override
  String get familyMembersReadOnlyAssuranceMessage =>
      'No member-management action is available on this screen.';

  @override
  String get familyMembersActiveTitle => 'Participating';

  @override
  String get familyMembersAdultsLabel => 'adults';

  @override
  String get familyMembersPendingTitle => 'Pending invitations';

  @override
  String get familyMembersInvitationsLabel => 'invitations';

  @override
  String get familyMembersPendingEmptyTitle => 'No pending invitations';

  @override
  String get familyMembersPendingEmptyMessage =>
      'Nobody is waiting to accept an invitation.';

  @override
  String get familyMembersActiveStatus => 'Participating';

  @override
  String get familyMembersPendingStatus => 'Pending';

  @override
  String get familyMembersViewAction => 'View';

  @override
  String get familyMembersCurrentAccountLabel => 'You';

  @override
  String get familyMembersRespondByLabel => 'Can respond before';

  @override
  String get familyMembersOwnerRole => 'Family owner';

  @override
  String get familyMembersAdminRole => 'Co-manager';

  @override
  String get familyMembersCaregiverRole => 'Caregiver';

  @override
  String get familyMembersOwnerDescription =>
      'Family owner · Manages the space and members';

  @override
  String get familyMembersAdminDescription =>
      'Co-manager · Manages members and profiles';

  @override
  String get familyMembersCaregiverDescription =>
      'Caregiver · Uses shared profiles';

  @override
  String get familyMembersUpdatedTitle => 'The list is up to date';

  @override
  String get familyMembersUpdatedMessage =>
      'Every change must be recorded before access takes effect. Updated';

  @override
  String get familyMembersPendingAccessTitle =>
      'The invited person does not have access yet';

  @override
  String get familyMembersPendingAccessMessage =>
      'Access takes effect only after the recipient accepts. Updated';

  @override
  String get familyMembersSavedCopyTitle => 'This is the latest saved copy';

  @override
  String get familyMembersSavedCopyMessage =>
      'This copy cannot be used to change access. Updated';

  @override
  String get familyMembersNoChangeTitle =>
      'No access or invitation was changed';

  @override
  String get familyMembersNoChangeMessage =>
      'You can return or try again after the information is confirmed.';

  @override
  String get familyMembersInviteAction => 'Invite an adult';

  @override
  String get familyMembersInviteAnotherAction => 'Invite another person';

  @override
  String get familyMembersLoadingAction => 'Updating';

  @override
  String get familyMembersRetryAction => 'Try again';

  @override
  String get familyMembersReconnectAction => 'Try reconnecting';

  @override
  String get familyMembersSignInAction => 'Sign in again';

  @override
  String get familyMembersBackAction => 'Go back';

  @override
  String get familyMembersAccountSeparationNote =>
      'Each adult uses a separate account.';

  @override
  String get caregiverChildAccessDevelopmentAction =>
      'Open child profile access';

  @override
  String get caregiverChildAccessBackLabel => 'Return to the family area';

  @override
  String get caregiverChildAccessHelpAction => 'Help';

  @override
  String get caregiverChildAccessHelpMessage =>
      'Choose each child profile the caregiver can view. Current access changes only after you confirm and save.';

  @override
  String get caregiverChildAccessStageLabel =>
      'Illustration of a caregiver connected to shared child profiles';

  @override
  String get caregiverChildAccessDefaultOverline => 'SHARE WITH PURPOSE';

  @override
  String caregiverChildAccessDefaultTitle(String caregiverName) {
    return 'Which profiles can $caregiverName view?';
  }

  @override
  String get caregiverChildAccessDefaultMessage =>
      'Choose each suitable child profile. Profiles you do not select remain private.';

  @override
  String get caregiverChildAccessLoadingOverline => 'UPDATING';

  @override
  String get caregiverChildAccessLoadingTitle => 'Getting the latest list';

  @override
  String get caregiverChildAccessLoadingMessage =>
      'You can choose only after the profiles and current access are confirmed.';

  @override
  String get caregiverChildAccessEmptyOverline => 'NO CHILD PROFILES YET';

  @override
  String get caregiverChildAccessEmptyTitle =>
      'Create a profile before sharing';

  @override
  String get caregiverChildAccessEmptyMessage =>
      'There are no child profiles to choose. The caregiver\'s access has not changed.';

  @override
  String get caregiverChildAccessSuccessOverline => 'CHANGES SAVED';

  @override
  String get caregiverChildAccessSuccessTitle => 'Profile access is up to date';

  @override
  String caregiverChildAccessSuccessMessage(
    String caregiverName,
    int selectedCount,
  ) {
    return '$caregiverName can now view $selectedCount profiles.';
  }

  @override
  String get caregiverChildAccessRecoverableOverline => 'NOT SAVED YET';

  @override
  String get caregiverChildAccessRecoverableTitle =>
      'The list needs to be reloaded';

  @override
  String get caregiverChildAccessRecoverableMessage =>
      'The list changed or could not be loaded. Your latest choice was not saved and current access remains unchanged.';

  @override
  String get caregiverChildAccessBlockingOverline => 'STOPPED SAFELY';

  @override
  String get caregiverChildAccessBlockingTitle =>
      'This list cannot be managed yet';

  @override
  String get caregiverChildAccessBlockingMessage =>
      'The required information could not be fully confirmed. No change was made.';

  @override
  String get caregiverChildAccessOfflineOverline => 'NO NETWORK CONNECTION';

  @override
  String get caregiverChildAccessOfflineTitle => 'Reconnect to save changes';

  @override
  String get caregiverChildAccessOfflineMessage =>
      'You can view the latest saved copy but cannot change access. Current access remains unchanged.';

  @override
  String get caregiverChildAccessDeniedOverline =>
      'CHILD PROFILES ARE PROTECTED';

  @override
  String get caregiverChildAccessDeniedTitle => 'You cannot manage this list';

  @override
  String get caregiverChildAccessDeniedMessage =>
      'Your current access does not allow you to view or change these profiles.';

  @override
  String get caregiverChildAccessExpiredOverline => 'SIGN IN AGAIN';

  @override
  String get caregiverChildAccessExpiredTitle => 'Your sign-in has expired';

  @override
  String get caregiverChildAccessExpiredMessage =>
      'Sign in again to protect child information. Unsaved choices were discarded and current access remains unchanged.';

  @override
  String get caregiverChildAccessReadOnlyOverline => 'VIEW ONLY';

  @override
  String get caregiverChildAccessReadOnlyTitle =>
      'Profiles currently being shared';

  @override
  String get caregiverChildAccessReadOnlyMessage =>
      'You can view the current choices but cannot change access on this screen.';

  @override
  String get caregiverChildAccessConfirmationOverline => 'CHECK BEFORE SAVING';

  @override
  String caregiverChildAccessConfirmationTitle(String caregiverName) {
    return 'Review changes for $caregiverName';
  }

  @override
  String get caregiverChildAccessConfirmationMessage =>
      'Review the choices to make sure the caregiver sees only the profiles you selected.';

  @override
  String get caregiverChildAccessCaregiverLabel => 'Caregiver';

  @override
  String get caregiverChildAccessActiveStatus => 'Participating';

  @override
  String get caregiverChildAccessProfilesTitle => 'Child profiles';

  @override
  String get caregiverChildAccessUnnamedProfileLabel => 'Unnamed child profile';

  @override
  String caregiverChildAccessSelectionSummary(
    int selectedCount,
    int totalCount,
  ) {
    return 'Selecting $selectedCount of $totalCount profiles';
  }

  @override
  String get caregiverChildAccessSelectionAssurance =>
      'Only choices you save will take effect.';

  @override
  String get caregiverChildAccessSavedAssurance =>
      'New access is active. Profiles you did not select remain private.';

  @override
  String get caregiverChildAccessOfflineAssurance =>
      'This is the latest saved copy and cannot be used to change access.';

  @override
  String get caregiverChildAccessReadOnlyAssurance =>
      'No access-changing action is available on this screen.';

  @override
  String get caregiverChildAccessAddedTitle => 'Will be shared';

  @override
  String get caregiverChildAccessRemovedTitle => 'Will remain private';

  @override
  String get caregiverChildAccessUnchangedTitle => 'Still shared';

  @override
  String get caregiverChildAccessNoProfilesLabel => 'No profiles';

  @override
  String caregiverChildAccessProfileDescription(
    String ageBand,
    String language,
  ) {
    return '$ageBand · $language';
  }

  @override
  String get caregiverChildAccessAgeZeroToFiveMonths => '0–5 months';

  @override
  String get caregiverChildAccessAgeSixToElevenMonths => '6–11 months';

  @override
  String get caregiverChildAccessAgeTwelveToSeventeenMonths => '12–17 months';

  @override
  String get caregiverChildAccessAgeEighteenToTwentyThreeMonths =>
      '18–23 months';

  @override
  String get caregiverChildAccessAgeTwentyFourToThirtyFiveMonths =>
      '24–35 months';

  @override
  String get caregiverChildAccessAgeThirtySixToFortySevenMonths =>
      '36–47 months';

  @override
  String get caregiverChildAccessAgeFortyEightToFiftyNineMonths =>
      '48–59 months';

  @override
  String get caregiverChildAccessLanguageVietnamese => 'Vietnamese';

  @override
  String get caregiverChildAccessLanguageBridge => 'Vietnamese–English';

  @override
  String get caregiverChildAccessLanguageEnglish => 'English';

  @override
  String get caregiverChildAccessReviewAction => 'Save changes';

  @override
  String get caregiverChildAccessConfirmAction => 'Confirm and save';

  @override
  String get caregiverChildAccessSavingAction => 'Saving';

  @override
  String get caregiverChildAccessLoadingAction => 'Updating';

  @override
  String get caregiverChildAccessCreateProfileAction =>
      'Create a child profile';

  @override
  String get caregiverChildAccessCreateProfileUnavailableMessage =>
      'The child profile creation step will open after the profile-management screen is connected to this flow.';

  @override
  String get caregiverChildAccessReloadAction => 'Reload the list';

  @override
  String get caregiverChildAccessReconnectAction => 'Try reconnecting';

  @override
  String get caregiverChildAccessBackAction => 'Go back';

  @override
  String get caregiverChildAccessCancelAction => 'Cancel';

  @override
  String get caregiverChildAccessEditAction => 'Edit choices';

  @override
  String get caregiverChildAccessDoneAction => 'Done';

  @override
  String get caregiverChildAccessReviewAgainAction => 'Review again';

  @override
  String get caregiverChildAccessSignInAction => 'Sign in again';

  @override
  String get caregiverChildAccessAuthenticateAction => 'Verify to continue';

  @override
  String get childProfileCreationDevelopmentAction =>
      'Try creating a child profile';

  @override
  String get childProfileCreationBackLabel => 'Back to the family space';

  @override
  String get childProfileCreationHelpAction => 'Help';

  @override
  String get childProfileCreationHelpMessage =>
      'Choose an age range and language. A familiar name is optional, and the child does not receive a separate sign-in account.';

  @override
  String get childProfileCreationStageLabel =>
      'Minimum information for the child';

  @override
  String get childProfileCreationIllustrationLabel => 'Child profile symbol';

  @override
  String get childProfileCreationDefaultOverline => 'ONLY WHAT IS NEEDED';

  @override
  String get childProfileCreationDefaultTitle => 'Create a child profile';

  @override
  String get childProfileCreationDefaultMessage =>
      'Choose an age range and language so content can be presented appropriately. A familiar name is optional.';

  @override
  String get childProfileCreationLoadingOverline => 'CREATING THE PROFILE';

  @override
  String get childProfileCreationLoadingTitle =>
      'Saving the child\'s information';

  @override
  String get childProfileCreationLoadingMessage =>
      'The information is being sent. This should only take a moment.';

  @override
  String get childProfileCreationSuccessOverline => 'PROFILE READY';

  @override
  String childProfileCreationSuccessTitle(String nickname) {
    return 'Created a profile for $nickname';
  }

  @override
  String get childProfileCreationSuccessMessage =>
      'The age range and language were saved so content can be presented appropriately.';

  @override
  String get childProfileCreationRecoverableOverline => 'CHECK AGAIN';

  @override
  String get childProfileCreationRecoverableTitle =>
      'The result is not confirmed yet';

  @override
  String get childProfileCreationRecoverableMessage =>
      'Check the choices and try again. The profile has not been confirmed as created.';

  @override
  String get childProfileCreationMinimumOverline => 'MORE INFORMATION NEEDED';

  @override
  String get childProfileCreationMinimumTitle =>
      'Choose an age range and language';

  @override
  String get childProfileCreationMinimumMessage =>
      'These choices help present suitable content. A familiar name is still optional.';

  @override
  String get childProfileCreationBlockingOverline => 'STOPPED SAFELY';

  @override
  String get childProfileCreationBlockingTitle =>
      'The profile cannot be created right now';

  @override
  String get childProfileCreationBlockingMessage =>
      'We stopped before saving, so no profile was created.';

  @override
  String get childProfileCreationOfflineOverline => 'NO INTERNET CONNECTION';

  @override
  String get childProfileCreationOfflineTitle =>
      'Reconnect to create the profile';

  @override
  String get childProfileCreationOfflineMessage =>
      'Your choices were not sent. Reconnect and try again.';

  @override
  String get childProfileCreationDeniedOverline => 'YOUR ACCESS IS DIFFERENT';

  @override
  String get childProfileCreationDeniedTitle =>
      'You cannot create this profile';

  @override
  String get childProfileCreationDeniedMessage =>
      'Your current family access does not allow adding or changing child profiles.';

  @override
  String get childProfileCreationExpiredOverline => 'SIGN IN AGAIN TO CONTINUE';

  @override
  String get childProfileCreationExpiredTitle => 'Your sign-in has expired';

  @override
  String get childProfileCreationExpiredMessage =>
      'Sign in again to protect family information, then create the profile from the beginning.';

  @override
  String get childProfileCreationConfirmationOverline =>
      'CHECK BEFORE CREATING';

  @override
  String get childProfileCreationConfirmationTitle =>
      'Is this information correct?';

  @override
  String get childProfileCreationConfirmationMessage =>
      'The profile will use the three details below. The child still has no separate sign-in account.';

  @override
  String get childProfileCreationNicknameLabel => 'Familiar name';

  @override
  String get childProfileCreationOptionalLabel => 'Optional';

  @override
  String get childProfileCreationNicknameHint => 'For example: May';

  @override
  String get childProfileCreationNicknameHelper =>
      'Helps adults recognize the profile.';

  @override
  String get childProfileCreationNicknameTooLong =>
      'The familiar name cannot be longer than 80 characters.';

  @override
  String get childProfileCreationAgeLabel => 'Age range';

  @override
  String get childProfileCreationAgeHint => 'Choose an age range';

  @override
  String get childProfileCreationAgeHelper =>
      'An exact date of birth is not needed.';

  @override
  String get childProfileCreationAgeRequired =>
      'Choose an age range to continue.';

  @override
  String get childProfileCreationAgeZeroToFiveMonths => '0–5 months';

  @override
  String get childProfileCreationAgeSixToElevenMonths => '6–11 months';

  @override
  String get childProfileCreationAgeTwelveToSeventeenMonths => '12–17 months';

  @override
  String get childProfileCreationAgeEighteenToTwentyThreeMonths =>
      '18–23 months';

  @override
  String get childProfileCreationAgeTwentyFourToThirtyFiveMonths =>
      '24–35 months';

  @override
  String get childProfileCreationAgeThirtySixToFortySevenMonths =>
      '36–47 months';

  @override
  String get childProfileCreationAgeFortyEightToFiftyNineMonths =>
      '48–59 months';

  @override
  String get childProfileCreationLanguageLabel => 'Language';

  @override
  String get childProfileCreationLanguageVietnamese => 'Vietnamese';

  @override
  String get childProfileCreationLanguageVietnameseDescription =>
      'Content in Vietnamese';

  @override
  String get childProfileCreationLanguageBridge => 'Vietnamese + English';

  @override
  String get childProfileCreationLanguageBridgeDescription =>
      'Vietnamese leads, with added English';

  @override
  String get childProfileCreationLanguageEnglish => 'English';

  @override
  String get childProfileCreationLanguageEnglishDescription =>
      'Content in English';

  @override
  String get childProfileCreationLanguageRequired =>
      'Choose a language to continue.';

  @override
  String get childProfileCreationSummaryLabel => 'Child profile information';

  @override
  String get childProfileCreationNoNickname => 'No familiar name';

  @override
  String get childProfileCreationGenericChildName => 'the child';

  @override
  String get childProfileCreationPrivacyLine =>
      'No exact date of birth, photo, or voice is requested.';

  @override
  String get childProfileCreationDefaultNoticeTitle =>
      'No information has been saved';

  @override
  String get childProfileCreationDefaultNoticeMessage =>
      'You can do this later and return when convenient.';

  @override
  String get childProfileCreationLoadingNoticeTitle => 'Creating the profile';

  @override
  String get childProfileCreationLoadingNoticeMessage =>
      'The profile appears only after saving is complete.';

  @override
  String get childProfileCreationSuccessNoticeTitle =>
      'The profile was created';

  @override
  String get childProfileCreationSuccessNoticeMessage =>
      'No separate sign-in account was created for the child.';

  @override
  String get childProfileCreationRecoverableNoticeTitle =>
      'The profile is not confirmed';

  @override
  String get childProfileCreationRecoverableNoticeMessage =>
      'Retry with the same information to check the result without starting a new request.';

  @override
  String get childProfileCreationBlockingNoticeTitle =>
      'The information was not saved';

  @override
  String get childProfileCreationBlockingNoticeMessage =>
      'Existing family profiles remain unchanged.';

  @override
  String get childProfileCreationOfflineNoticeTitle =>
      'The profile was not created';

  @override
  String get childProfileCreationOfflineNoticeMessage =>
      'The name, age range, and language are only visible on this screen.';

  @override
  String get childProfileCreationDeniedNoticeTitle => 'No profile was created';

  @override
  String get childProfileCreationDeniedNoticeMessage =>
      'Go back or ask a family manager for help.';

  @override
  String get childProfileCreationExpiredNoticeTitle =>
      'The profile was not created';

  @override
  String get childProfileCreationExpiredNoticeMessage =>
      'The information you entered was not sent or saved.';

  @override
  String get childProfileCreationConfirmationNoticeTitle =>
      'Nothing has been saved';

  @override
  String get childProfileCreationConfirmationNoticeMessage =>
      'The information is sent only after you choose Create profile.';

  @override
  String get childProfileCreationReducedMotionNoticeTitle =>
      'Unnecessary motion is reduced';

  @override
  String get childProfileCreationReducedMotionNoticeMessage =>
      'The content and choices are unchanged.';

  @override
  String get childProfileCreationLargeTextNoticeTitle =>
      'Information is not saved yet';

  @override
  String get childProfileCreationLargeTextNoticeMessage =>
      'Scroll to review everything.';

  @override
  String get childProfileCreationCreateAction => 'Create profile';

  @override
  String get childProfileCreationCreatingAction => 'Creating profile';

  @override
  String get childProfileCreationContinueAction => 'Continue';

  @override
  String get childProfileCreationHouseholdAction => 'Back to the family space';

  @override
  String get childProfileCreationLaterAction => 'Do this later';

  @override
  String get childProfileCreationEditAction => 'Go back and edit';

  @override
  String get childProfileCreationRetryAction => 'Try again';

  @override
  String get childProfileCreationReconnectAction => 'Try reconnecting';

  @override
  String get childProfileCreationSignInAction => 'Sign in again';

  @override
  String get childProfileCreationBackAction => 'Go back';

  @override
  String get childProfileCreationNoAccountFootnote =>
      'The child does not have a separate sign-in account.';

  @override
  String get childProfileCreationSuccessFootnote =>
      'You can review the profile in the family area.';

  @override
  String get childProfileCreationSafeFootnote =>
      'You can return and create the profile later.';

  @override
  String get childProfileManagementDevelopmentAction =>
      'Try managing a child profile';

  @override
  String get childProfileManagementBackLabel => 'Back to the family space';

  @override
  String get childProfileManagementHelpAction => 'Help';

  @override
  String get childProfileManagementHelpMessage =>
      'You can edit the minimal information or archive the profile. Archiving is not permanent deletion.';

  @override
  String get childProfileManagementStageLabel => 'Manage the child profile';

  @override
  String get childProfileManagementIllustrationLabel =>
      'Child profile management symbol';

  @override
  String get childProfileManagementDefaultOverline => 'INFORMATION IN USE';

  @override
  String get childProfileManagementDefaultTitle =>
      'View and edit the child profile';

  @override
  String get childProfileManagementDefaultMessage =>
      'Only a familiar name, age range, and language are kept in this profile.';

  @override
  String get childProfileManagementLoadingOverline => 'CHECKING THE PROFILE';

  @override
  String get childProfileManagementLoadingTitle =>
      'Loading the latest information';

  @override
  String get childProfileManagementLoadingMessage =>
      'Please wait a moment before making changes.';

  @override
  String get childProfileManagementUpdateConfirmationOverline =>
      'CHECK BEFORE SAVING';

  @override
  String get childProfileManagementUpdateConfirmationTitle =>
      'Are these changes correct?';

  @override
  String get childProfileManagementUpdateConfirmationMessage =>
      'The current information changes only after saving is complete.';

  @override
  String get childProfileManagementUpdateSuccessOverline => 'CHANGES SAVED';

  @override
  String get childProfileManagementUpdateSuccessTitle =>
      'The profile was updated';

  @override
  String get childProfileManagementUpdateSuccessMessage =>
      'The new familiar name, age range, and language are ready.';

  @override
  String get childProfileManagementArchiveConfirmationOverline =>
      'CONFIRM ARCHIVING';

  @override
  String get childProfileManagementArchiveConfirmationTitle =>
      'Archive this profile?';

  @override
  String get childProfileManagementArchiveConfirmationMessage =>
      'The profile will stop being used and caregivers will no longer be able to view it. This is not permanent deletion.';

  @override
  String get childProfileManagementArchiveSuccessOverline => 'PROFILE ARCHIVED';

  @override
  String get childProfileManagementArchiveSuccessTitle =>
      'The profile is no longer in use';

  @override
  String get childProfileManagementArchiveSuccessMessage =>
      'Caregivers can no longer view this profile. System audit history remains.';

  @override
  String get childProfileManagementRecoverableOverline => 'CHECK AGAIN';

  @override
  String get childProfileManagementRecoverableTitle =>
      'The change is not confirmed';

  @override
  String get childProfileManagementRecoverableMessage =>
      'Retry to check the result without starting another change request.';

  @override
  String get childProfileManagementStaleTitle =>
      'The profile changed somewhere else';

  @override
  String get childProfileManagementStaleMessage =>
      'Reload the latest information before continuing.';

  @override
  String get childProfileManagementMinimumTitle =>
      'Check the required information';

  @override
  String get childProfileManagementMinimumMessage =>
      'An age range and language are required. The familiar name remains optional.';

  @override
  String get childProfileManagementBlockingOverline => 'STOPPED SAFELY';

  @override
  String get childProfileManagementBlockingTitle =>
      'The profile cannot be opened right now';

  @override
  String get childProfileManagementBlockingMessage =>
      'No new change was saved.';

  @override
  String get childProfileManagementOfflineOverline => 'NO INTERNET CONNECTION';

  @override
  String get childProfileManagementOfflineTitle => 'Reconnect to continue';

  @override
  String get childProfileManagementOfflineMessage =>
      'Changes on this screen are not confirmed as saved.';

  @override
  String get childProfileManagementDeniedOverline => 'YOUR ACCESS IS DIFFERENT';

  @override
  String get childProfileManagementDeniedTitle =>
      'You cannot manage this profile';

  @override
  String get childProfileManagementDeniedMessage =>
      'Only an eligible family manager can edit or archive the profile.';

  @override
  String get childProfileManagementExpiredOverline =>
      'SIGN IN AGAIN TO CONTINUE';

  @override
  String get childProfileManagementExpiredTitle => 'Your sign-in has expired';

  @override
  String get childProfileManagementExpiredMessage =>
      'Sign in again to protect family information.';

  @override
  String get childProfileManagementRecentAuthTitle =>
      'Verify again before archiving';

  @override
  String get childProfileManagementRecentAuthMessage =>
      'Archiving affects caregiver access, so your identity must be verified again.';

  @override
  String get childProfileManagementReadOnlyOverline => 'PROFILE ARCHIVED';

  @override
  String get childProfileManagementReadOnlyTitle => 'This profile is view-only';

  @override
  String get childProfileManagementReadOnlyMessage =>
      'The profile is no longer used and cannot be edited. Restore is not available in this version.';

  @override
  String get childProfileManagementSummaryLabel => 'Child profile information';

  @override
  String get childProfileManagementDefaultNoticeTitle =>
      'Only minimal data is kept';

  @override
  String get childProfileManagementDefaultNoticeMessage =>
      'No exact birth date, photo, voice, or separate child sign-in is needed.';

  @override
  String get childProfileManagementLoadingNoticeTitle =>
      'Editing is not available yet';

  @override
  String get childProfileManagementLoadingNoticeMessage =>
      'Change actions stay locked until loading finishes.';

  @override
  String get childProfileManagementUpdateConfirmationNoticeTitle =>
      'Nothing has changed yet';

  @override
  String get childProfileManagementUpdateConfirmationNoticeMessage =>
      'Choose Save changes to send the information you reviewed.';

  @override
  String get childProfileManagementUpdateSuccessNoticeTitle =>
      'Only the selected fields changed';

  @override
  String get childProfileManagementUpdateSuccessNoticeMessage =>
      'Family permissions and other data were not changed.';

  @override
  String get childProfileManagementArchiveConfirmationNoticeTitle =>
      'What will happen';

  @override
  String get childProfileManagementArchiveConfirmationNoticeMessage =>
      'The profile stops being used; caregiver access is blocked; system audit history is not deleted.';

  @override
  String get childProfileManagementArchiveSuccessNoticeTitle =>
      'This is not permanent deletion';

  @override
  String get childProfileManagementArchiveSuccessNoticeMessage =>
      'A retention period and restore capability are not offered in this version.';

  @override
  String get childProfileManagementRecoverableNoticeTitle =>
      'Keep the current request';

  @override
  String get childProfileManagementRecoverableNoticeMessage =>
      'Retry uses the same safety key so the change is not duplicated.';

  @override
  String get childProfileManagementBlockingNoticeTitle =>
      'The existing profile was not changed';

  @override
  String get childProfileManagementBlockingNoticeMessage =>
      'You can go back or ask for help.';

  @override
  String get childProfileManagementOfflineNoticeTitle =>
      'Sensitive changes are not saved offline';

  @override
  String get childProfileManagementOfflineNoticeMessage =>
      'Reconnect and try again; the app does not queue this change.';

  @override
  String get childProfileManagementDeniedNoticeTitle =>
      'Family information stays protected';

  @override
  String get childProfileManagementDeniedNoticeMessage =>
      'The screen does not reveal more data when access is not allowed.';

  @override
  String get childProfileManagementExpiredNoticeTitle =>
      'The change was not sent';

  @override
  String get childProfileManagementExpiredNoticeMessage =>
      'After signing in, reopen the profile and check the latest information.';

  @override
  String get childProfileManagementReadOnlyNoticeTitle =>
      'There is no restore action here';

  @override
  String get childProfileManagementReadOnlyNoticeMessage =>
      'The app does not guess a retention period or restore conditions.';

  @override
  String get childProfileManagementReducedMotionNoticeTitle =>
      'Unnecessary motion is reduced';

  @override
  String get childProfileManagementReducedMotionNoticeMessage =>
      'The content, permissions, and confirmation steps are unchanged.';

  @override
  String get childProfileManagementLargeTextNoticeTitle =>
      'All content remains available';

  @override
  String get childProfileManagementLargeTextNoticeMessage =>
      'Scroll to review and act with larger text.';

  @override
  String get childProfileManagementReviewAction => 'Review changes';

  @override
  String get childProfileManagementSaveAction => 'Save changes';

  @override
  String get childProfileManagementSavingAction => 'Saving changes';

  @override
  String get childProfileManagementArchiveAction => 'Archive profile';

  @override
  String get childProfileManagementConfirmArchiveAction => 'Confirm archiving';

  @override
  String get childProfileManagementArchivingAction => 'Archiving profile';

  @override
  String get childProfileManagementEditAction => 'Go back and edit';

  @override
  String get childProfileManagementManageMoreAction => 'Continue managing';

  @override
  String get childProfileManagementDoneAction => 'Back to the family space';

  @override
  String get childProfileManagementRetryAction => 'Try again';

  @override
  String get childProfileManagementReloadAction => 'Reload profile';

  @override
  String get childProfileManagementReconnectAction => 'Try reconnecting';

  @override
  String get childProfileManagementSignInAction => 'Sign in again';

  @override
  String get childProfileManagementVerifyAction => 'Verify identity';

  @override
  String get childProfileManagementBackAction => 'Go back';

  @override
  String get childProfileManagementSafeFootnote =>
      'No new data is added beyond the three minimal fields.';

  @override
  String get childProfileManagementArchiveFootnote =>
      'Permanent deletion and restore are not available in this version.';

  @override
  String get deviceListDevelopmentAction => 'Try the device list';

  @override
  String get deviceListBackLabel => 'Back to settings';

  @override
  String get deviceListHelpAction => 'Help';

  @override
  String get deviceListHelpMessage =>
      'Check the name, platform, and recent activity. The app does not show network addresses or precise location.';

  @override
  String get deviceListIllustrationLabel =>
      'Illustration of devices using the account';

  @override
  String get deviceListDefaultOverline => 'DEVICES USING THIS ACCOUNT';

  @override
  String get deviceListDefaultTitle => 'Do you recognize these devices?';

  @override
  String get deviceListDefaultMessage =>
      'Review names, platforms, and recent activity. Precise location is not shown.';

  @override
  String get deviceListLoadingOverline => 'GETTING THE LATEST INFORMATION';

  @override
  String get deviceListLoadingTitle => 'Checking your devices';

  @override
  String get deviceListLoadingMessage =>
      'Please wait while the list is updated.';

  @override
  String get deviceListEmptyOverline => 'NO DEVICES IN THE LIST';

  @override
  String get deviceListEmptyTitle => 'No device was found';

  @override
  String get deviceListEmptyMessage =>
      'Try loading again. No information is guessed or added.';

  @override
  String get deviceListSuccessOverline => 'UPDATED';

  @override
  String get deviceListSuccessTitle => 'The device list is up to date';

  @override
  String get deviceListSuccessMessage =>
      'You can continue reviewing devices using the account.';

  @override
  String get deviceListRecoverableOverline => 'INFORMATION MAY BE OUT OF DATE';

  @override
  String get deviceListRecoverableTitle => 'The list could not be updated';

  @override
  String get deviceListRecoverableMessage =>
      'The connection was interrupted. Try again for the latest information.';

  @override
  String get deviceListBlockingOverline => 'STOPPED SAFELY';

  @override
  String get deviceListBlockingTitle => 'The list cannot be opened right now';

  @override
  String get deviceListBlockingMessage =>
      'The information could not be verified, so no devices are shown.';

  @override
  String get deviceListOfflineOverline => 'NO INTERNET CONNECTION';

  @override
  String get deviceListOfflineTitle => 'Showing the last saved information';

  @override
  String get deviceListOfflineMessage =>
      'This information may be old. Reconnect before making a change.';

  @override
  String get deviceListDeniedOverline => 'INFORMATION IS PROTECTED';

  @override
  String get deviceListDeniedTitle => 'You cannot view the devices';

  @override
  String get deviceListDeniedMessage =>
      'The current account is not allowed to view this information.';

  @override
  String get deviceListExpiredOverline => 'SIGN IN AGAIN';

  @override
  String get deviceListExpiredTitle => 'Your sign-in has expired';

  @override
  String get deviceListExpiredMessage =>
      'Sign in again to protect the account and continue viewing devices.';

  @override
  String get deviceListReadOnlyOverline => 'VIEW ONLY';

  @override
  String get deviceListReadOnlyTitle => 'You can view but cannot make changes';

  @override
  String get deviceListReadOnlyMessage =>
      'Device names, platforms, and recent activity remain visible.';

  @override
  String get deviceListConfirmationOverline => 'CHECK AN UNRECOGNIZED DEVICE';

  @override
  String get deviceListConfirmationTitle => 'Do you recognize this device?';

  @override
  String get deviceListConfirmationMessage =>
      'Review its name, platform, and activity before choosing the next step.';

  @override
  String get deviceListDestructiveOverline => 'CHECK BEFORE SIGNING OUT';

  @override
  String get deviceListDestructiveTitle => 'Sign out from other devices?';

  @override
  String get deviceListDestructiveMessage =>
      'This device stays active. Other devices will need to sign in again.';

  @override
  String get deviceListReducedMotionMessage =>
      'Unnecessary motion is reduced; information and actions remain unchanged.';

  @override
  String get deviceListLargeTextMessage =>
      'Scroll to review every device name, platform, and activity.';

  @override
  String get deviceListRecentDevicesTitle => 'Recent devices';

  @override
  String get deviceListCurrentDeviceTitle => 'Current device';

  @override
  String deviceListDeviceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count devices',
      one: '1 device',
      zero: 'No devices',
    );
    return '$_temp0';
  }

  @override
  String get deviceListCurrentLabel => 'This device';

  @override
  String get deviceListUntrustedLabel => 'Needs review';

  @override
  String get deviceListPendingLabel => 'Awaiting confirmation';

  @override
  String get deviceListTrustedLabel => 'Confirmed';

  @override
  String get deviceListRevokedLabel => 'Signed out';

  @override
  String get deviceListAndroidPlatform => 'Android';

  @override
  String get deviceListIosPlatform => 'Apple device';

  @override
  String get deviceListWebPlatform => 'Web browser';

  @override
  String get deviceListUnnamedAndroid => 'Android device';

  @override
  String get deviceListUnnamedIos => 'Apple device';

  @override
  String get deviceListUnnamedWeb => 'Unnamed browser';

  @override
  String deviceListLastActive(String time) {
    return 'Active $time';
  }

  @override
  String get deviceListNeverActive => 'No recent activity';

  @override
  String deviceListUpdatedAt(String time) {
    return 'List updated $time';
  }

  @override
  String get deviceListNoChangeNotice =>
      'No device was changed on this screen.';

  @override
  String get deviceListOfflineNotice =>
      'A change cannot be sent. The list below may be old.';

  @override
  String get deviceListLoadingNotice =>
      'No change is made while the list is loading.';

  @override
  String get deviceListProtectedNotice =>
      'No device information is shown or changed.';

  @override
  String get deviceListConfirmationNotice =>
      'Opening details does not sign out the device.';

  @override
  String get deviceListDestructiveNotice =>
      'The action completes only after the service confirms it.';

  @override
  String get deviceListReadOnlyNotice => 'Change actions are hidden.';

  @override
  String get deviceListReviewAction => 'Review a device';

  @override
  String get deviceListViewCurrentAction => 'View this device';

  @override
  String get deviceListCheckAction => 'Check this device';

  @override
  String get deviceListSignOutOthersAction => 'Sign out from other devices';

  @override
  String get deviceListConfirmSignOutAction => 'Sign out other devices';

  @override
  String get deviceListRetryAction => 'Try again';

  @override
  String get deviceListReconnectAction => 'Try reconnecting';

  @override
  String get deviceListSignInAction => 'Sign in again';

  @override
  String get deviceListBackAction => 'Go back';

  @override
  String get deviceListCancelAction => 'Cancel';

  @override
  String get deviceListDetailsAction => 'View';

  @override
  String get deviceListFootnote =>
      'Network addresses and precise location are not shown.';

  @override
  String get deviceAccessDetailBackLabel => 'Back to device list';

  @override
  String get deviceAccessDetailHelpAction => 'Help';

  @override
  String get deviceAccessDetailHelpMessage =>
      'You can review the information before changing access.';

  @override
  String get deviceAccessDetailIllustrationLabel =>
      'Protected device access symbol';

  @override
  String get deviceAccessDetailOverline => 'YOUR DEVICE';

  @override
  String get deviceAccessDetailLoginOverline => 'YOUR SIGN-IN';

  @override
  String get deviceAccessDetailTitle => 'Device details';

  @override
  String get deviceAccessDetailLoginTitle => 'Sign-in details';

  @override
  String get deviceAccessDetailMessage =>
      'Review the essential information before changing access.';

  @override
  String get deviceAccessDetailLoadingOverline => 'CHECKING SAFELY';

  @override
  String get deviceAccessDetailLoadingTitle => 'Opening details';

  @override
  String get deviceAccessDetailLoadingMessage =>
      'No changes are made while you wait.';

  @override
  String get deviceAccessDetailSuccessOverline => 'UPDATED SAFELY';

  @override
  String get deviceAccessDetailSuccessTitle => 'Access has ended';

  @override
  String get deviceAccessDetailAlreadyRevokedTitle =>
      'Access had already ended';

  @override
  String get deviceAccessDetailSuccessMessage =>
      'The device will need to sign in again. Account data was not deleted.';

  @override
  String get deviceAccessDetailRecoverableOverline => 'NOT COMPLETED';

  @override
  String get deviceAccessDetailRecoverableTitle => 'The change was not sent';

  @override
  String get deviceAccessDetailRecoverableMessage =>
      'Try again. Current access has not changed.';

  @override
  String get deviceAccessDetailRecentAuthTitle => 'Verify again to continue';

  @override
  String get deviceAccessDetailRecentAuthMessage =>
      'Confirm your identity before ending access.';

  @override
  String get deviceAccessDetailStaleTitle => 'The information just changed';

  @override
  String get deviceAccessDetailStaleMessage =>
      'Load the latest information before continuing.';

  @override
  String get deviceAccessDetailBlockingOverline => 'STOPPED SAFELY';

  @override
  String get deviceAccessDetailBlockingTitle =>
      'Details cannot be opened right now';

  @override
  String get deviceAccessDetailBlockingMessage =>
      'We could not verify the information, so no details are shown.';

  @override
  String get deviceAccessDetailOfflineOverline => 'NO NETWORK CONNECTION';

  @override
  String get deviceAccessDetailOfflineTitle =>
      'Showing the latest saved information';

  @override
  String get deviceAccessDetailOfflineMessage =>
      'Reconnect before making a change.';

  @override
  String get deviceAccessDetailDeniedOverline => 'INFORMATION PROTECTED';

  @override
  String get deviceAccessDetailDeniedTitle => 'You cannot view these details';

  @override
  String get deviceAccessDetailDeniedMessage =>
      'This account is not allowed to view or change this access.';

  @override
  String get deviceAccessDetailExpiredOverline => 'SIGN IN AGAIN';

  @override
  String get deviceAccessDetailExpiredTitle => 'Your sign-in has expired';

  @override
  String get deviceAccessDetailExpiredMessage =>
      'Sign in again to protect your account and continue.';

  @override
  String get deviceAccessDetailReadOnlyOverline => 'VIEW ONLY';

  @override
  String get deviceAccessDetailReadOnlyTitle =>
      'You can view but cannot make changes';

  @override
  String get deviceAccessDetailReadOnlyMessage =>
      'Essential information remains visible; change actions are hidden.';

  @override
  String get deviceAccessDetailConfirmationOverline => 'REVIEW THE IMPACT';

  @override
  String get deviceAccessDetailConfirmationTitle =>
      'End access for this device?';

  @override
  String get deviceAccessDetailConfirmationMessage =>
      'This device will need to sign in again. Account data will not be deleted.';

  @override
  String get deviceAccessDetailDestructiveOverline => 'FINAL CHECK';

  @override
  String get deviceAccessDetailDestructiveTitle => 'End access now?';

  @override
  String get deviceAccessDetailDestructiveMessage =>
      'The change is complete only after a successful confirmation.';

  @override
  String get deviceAccessDetailReducedMotionMessage =>
      'Unnecessary motion is reduced; information and actions remain unchanged.';

  @override
  String get deviceAccessDetailLargeTextMessage =>
      'Scroll to review all information and choices.';

  @override
  String get deviceAccessDetailCurrentDeviceLabel => 'Current';

  @override
  String get deviceAccessDetailCurrentLoginLabel => 'Current';

  @override
  String get deviceAccessDetailDeviceSectionLabel => 'This device';

  @override
  String get deviceAccessDetailLoginSectionLabel => 'This sign-in';

  @override
  String get deviceAccessDetailActiveStatus => 'Allowed to access the account';

  @override
  String get deviceAccessDetailPlatformLabel => 'Device type';

  @override
  String get deviceAccessDetailAppVersionLabel => 'App';

  @override
  String deviceAccessDetailAppVersionValue(String version) {
    return 'Version $version';
  }

  @override
  String get deviceAccessDetailLastActiveLabel => 'Recent activity';

  @override
  String deviceAccessDetailTodayValue(String time) {
    return 'Today, $time';
  }

  @override
  String get deviceAccessDetailLocationLabel => 'Location';

  @override
  String get deviceAccessDetailLocationValue =>
      'Precise location is not collected';

  @override
  String deviceAccessDetailActiveLoginCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active sign-ins',
      one: '1 active sign-in',
      zero: 'No active sign-ins',
    );
    return '$_temp0';
  }

  @override
  String get deviceAccessDetailUnknownValue => 'Not available';

  @override
  String get deviceAccessDetailPrivacyNotice =>
      'Network address and precise location are not displayed.';

  @override
  String get deviceAccessDetailNoChangeNotice =>
      'Opening this screen does not end access.';

  @override
  String get deviceAccessDetailOfflineNotice =>
      'A change cannot be sent without a connection.';

  @override
  String get deviceAccessDetailProtectedNotice =>
      'No information is displayed or changed.';

  @override
  String get deviceAccessDetailConfirmationNotice =>
      'You can still go back; no change has been sent.';

  @override
  String get deviceAccessDetailSuccessNotice =>
      'If the device is offline, the change takes effect when it reconnects.';

  @override
  String get deviceAccessDetailRevokeAction => 'End access';

  @override
  String get deviceAccessDetailContinueAction => 'Continue';

  @override
  String get deviceAccessDetailConfirmAction => 'Confirm end access';

  @override
  String get deviceAccessDetailRetryAction => 'Try again';

  @override
  String get deviceAccessDetailReloadAction => 'Reload details';

  @override
  String get deviceAccessDetailVerifyAction => 'Verify again';

  @override
  String get deviceAccessDetailViewDevicesAction => 'View devices';

  @override
  String get deviceAccessDetailSignInAction => 'Sign in again';

  @override
  String get deviceAccessDetailBackAction => 'Go back';

  @override
  String get deviceAccessDetailCancelAction => 'Cancel';

  @override
  String get deviceAccessDetailWorkingLabel => 'Sending change';

  @override
  String get authenticationMethodsDevelopmentAction => 'Review sign-in methods';

  @override
  String get authenticationMethodsBackLabel => 'Back to account protection';

  @override
  String get authenticationMethodsHelpAction => 'Help';

  @override
  String get authenticationMethodsHelpMessage =>
      'You can learn about passkeys or go back without changing how you sign in.';

  @override
  String get authenticationMethodsIllustrationLabel =>
      'Passkey protecting an account';

  @override
  String get authenticationMethodsOverline => 'PROTECT YOUR ACCOUNT';

  @override
  String get authenticationMethodsTitle => 'Your sign-in methods';

  @override
  String get authenticationMethodsMessage =>
      'Review supported methods without displaying secret information.';

  @override
  String get authenticationMethodsLoadingOverline => 'CHECKING SAFELY';

  @override
  String get authenticationMethodsLoadingTitle => 'Loading sign-in methods';

  @override
  String get authenticationMethodsLoadingMessage =>
      'Nothing is changed while you wait.';

  @override
  String get authenticationMethodsEmptyOverline => 'START WHEN YOU ARE READY';

  @override
  String get authenticationMethodsEmptyTitle => 'No passkey yet';

  @override
  String get authenticationMethodsEmptyMessage =>
      'A passkey lets your device verify you without entering a password.';

  @override
  String get authenticationMethodsSuccessOverline => 'UPDATED SAFELY';

  @override
  String get authenticationMethodsSuccessTitle => 'Passkey added';

  @override
  String get authenticationMethodsSuccessMessage =>
      'You can use the new passkey the next time you verify.';

  @override
  String get authenticationMethodsRecoverableOverline => 'NOT COMPLETED YET';

  @override
  String get authenticationMethodsRecoverableTitle =>
      'The passkey was not added';

  @override
  String get authenticationMethodsRecoverableMessage =>
      'The last step was interrupted. Your current sign-in methods are unchanged.';

  @override
  String get authenticationMethodsRecentAuthTitle => 'Verify again to continue';

  @override
  String get authenticationMethodsRecentAuthMessage =>
      'Please verify that it is you before adding another sign-in method.';

  @override
  String get authenticationMethodsStaleTitle => 'The information just changed';

  @override
  String get authenticationMethodsStaleMessage =>
      'Reload the latest information before continuing.';

  @override
  String get authenticationMethodsBlockingOverline => 'STOPPED SAFELY';

  @override
  String get authenticationMethodsBlockingTitle =>
      'Sign-in methods cannot be managed right now';

  @override
  String get authenticationMethodsBlockingMessage =>
      'We could not confirm the required information, so no change was sent.';

  @override
  String get authenticationMethodsOfflineOverline => 'NO NETWORK CONNECTION';

  @override
  String get authenticationMethodsOfflineTitle =>
      'The passkey cannot be added yet';

  @override
  String get authenticationMethodsOfflineMessage =>
      'Reconnect before sending the change. Your current methods still work.';

  @override
  String get authenticationMethodsPermissionOverline =>
      'CONTINUE ON THIS DEVICE';

  @override
  String get authenticationMethodsPermissionTitle =>
      'Your device needs confirmation';

  @override
  String get authenticationMethodsPermissionMessage =>
      'Continue when you are ready. You can cancel before the change is completed.';

  @override
  String get authenticationMethodsDeniedOverline => 'STOPPED SAFELY';

  @override
  String get authenticationMethodsDeniedTitle =>
      'You cannot change sign-in methods';

  @override
  String get authenticationMethodsDeniedMessage =>
      'The account in use is not allowed to make this change.';

  @override
  String get authenticationMethodsExpiredOverline => 'SIGN IN AGAIN';

  @override
  String get authenticationMethodsExpiredTitle => 'Your sign-in has expired';

  @override
  String get authenticationMethodsExpiredMessage =>
      'Sign in again before changing your sign-in methods.';

  @override
  String get authenticationMethodsReadOnlyOverline => 'VIEW ONLY';

  @override
  String get authenticationMethodsReadOnlyTitle =>
      'You can view but cannot make changes';

  @override
  String get authenticationMethodsReadOnlyMessage =>
      'Supported methods remain visible; the add action is hidden.';

  @override
  String get authenticationMethodsConfirmationOverline => 'CHECK BEFORE ADDING';

  @override
  String get authenticationMethodsConfirmationTitle =>
      'Add a passkey on this device?';

  @override
  String get authenticationMethodsConfirmationMessage =>
      'Make sure this is the device you want to use for verification.';

  @override
  String get authenticationMethodsDestructiveOverline =>
      'CHECK BEFORE REMOVING';

  @override
  String get authenticationMethodsDestructiveTitle =>
      'Keep the current passkey';

  @override
  String get authenticationMethodsDestructiveMessage =>
      'A passkey cannot be removed here yet. No sign-in method was changed.';

  @override
  String get authenticationMethodsReducedMotionMessage =>
      'Unnecessary motion is reduced; the information and actions stay the same.';

  @override
  String get authenticationMethodsLargeTextMessage =>
      'Scroll to review every supported method and available choice.';

  @override
  String get authenticationMethodsSupportedSectionLabel => 'SUPPORTED METHODS';

  @override
  String get authenticationMethodsSupportedTitle =>
      'You have 2 ways to continue';

  @override
  String get authenticationMethodsPasskeyTitle => 'Passkey';

  @override
  String get authenticationMethodsPasskeyMessage =>
      'Your device verifies you without entering a password.';

  @override
  String get authenticationMethodsPasskeyStatus => 'Can be added';

  @override
  String get authenticationMethodsEmailTitle => 'Code sent by email';

  @override
  String get authenticationMethodsEmailMessage =>
      'Use this when you need another way to continue.';

  @override
  String get authenticationMethodsEmailStatus => 'Backup';

  @override
  String get authenticationMethodsRecoveryTitle => 'Regain access';

  @override
  String get authenticationMethodsRecoveryMessage =>
      'Use help if you cannot sign in with your available methods.';

  @override
  String get authenticationMethodsRecoveryStatus => 'Guidance available';

  @override
  String get authenticationMethodsEmptyCardTitle =>
      'Add a passkey when you are ready';

  @override
  String get authenticationMethodsEmptyCardMessage =>
      'Email remains available until the system confirms the change.';

  @override
  String get authenticationMethodsConfirmationCardTitle =>
      'Nothing has changed yet';

  @override
  String get authenticationMethodsConfirmationCardMessage =>
      'The passkey is added only after you verify again and the system confirms completion.';

  @override
  String get authenticationMethodsPermissionCardTitle =>
      'Ready to add a passkey';

  @override
  String get authenticationMethodsPermissionCardMessage =>
      'Verification is complete. Continue to send the request to add a passkey.';

  @override
  String get authenticationMethodsSuccessCardTitle => 'Your passkey is ready';

  @override
  String get authenticationMethodsSuccessCardMessage =>
      'Email and account access were not removed.';

  @override
  String get authenticationMethodsProtectedNotice =>
      'No secret information is displayed or changed.';

  @override
  String get authenticationMethodsNoChangeNotice =>
      'Opening this screen does not add or remove a sign-in method.';

  @override
  String get authenticationMethodsConfirmationNotice =>
      'You can still go back; no change has been sent.';

  @override
  String get authenticationMethodsPermissionNotice =>
      'The request is sent only when you choose to continue.';

  @override
  String get authenticationMethodsSuccessNotice =>
      'The change is shown as complete only after the system confirms it.';

  @override
  String get authenticationMethodsOfflineNotice =>
      'A change cannot be sent without a connection.';

  @override
  String get authenticationMethodsRemovalUnavailableNotice =>
      'Your current sign-in methods remain unchanged.';

  @override
  String get authenticationMethodsAddAction => 'Add passkey';

  @override
  String get authenticationMethodsLearnAction => 'Learn about passkeys';

  @override
  String get authenticationMethodsVerifyAction => 'Verify again';

  @override
  String get authenticationMethodsContinueAction => 'Verify and continue';

  @override
  String get authenticationMethodsDeviceContinueAction =>
      'Continue adding passkey';

  @override
  String get authenticationMethodsRetryAction => 'Try again';

  @override
  String get authenticationMethodsReloadAction => 'Reload information';

  @override
  String get authenticationMethodsReconnectAction => 'Try reconnecting';

  @override
  String get authenticationMethodsSignInAction => 'Sign in again';

  @override
  String get authenticationMethodsDoneAction => 'Done';

  @override
  String get authenticationMethodsBackAction => 'Go back';

  @override
  String get authenticationMethodsCancelAction => 'Cancel';

  @override
  String get authenticationMethodsWorkingLabel => 'Adding passkey';

  @override
  String get authenticationMethodsFooter =>
      'Do not share verification codes or information used to verify you.';

  @override
  String get securityAlertDevelopmentAction => 'Try security alert';

  @override
  String get securityAlertBackLabel => 'Go back to security';

  @override
  String get securityAlertHelpAction => 'Help';

  @override
  String get securityAlertHelpMessage =>
      'Check the device and time before changing access. This screen does not show precise location or secret information.';

  @override
  String get securityAlertIllustrationLabel =>
      'Illustration of a device activity notice';

  @override
  String get securityAlertDefaultOverline => 'ACTIVITY TO REVIEW';

  @override
  String get securityAlertDefaultTitle => 'Activity for you to review';

  @override
  String get securityAlertDefaultMessage =>
      'Review each notice at your own pace. There is no pressure to act immediately.';

  @override
  String get securityAlertLoadingOverline => 'CHECKING INFORMATION';

  @override
  String get securityAlertLoadingTitle => 'Loading the latest activity';

  @override
  String get securityAlertLoadingMessage =>
      'Please wait while we check the information.';

  @override
  String get securityAlertEmptyOverline => 'NO ACTIVITY TO REVIEW';

  @override
  String get securityAlertEmptyTitle => 'No activity needs review';

  @override
  String get securityAlertEmptyMessage =>
      'Relevant information will appear here when available.';

  @override
  String get securityAlertSuccessOverline => 'UPDATED';

  @override
  String get securityAlertSuccessTitle => 'Marked as viewed';

  @override
  String get securityAlertSuccessMessage =>
      'The notice is kept so you can open it again.';

  @override
  String get securityAlertRecoverableOverline => 'YOU CAN TRY AGAIN';

  @override
  String get securityAlertRecoverableTitle => 'The notice could not be updated';

  @override
  String get securityAlertRecoverableMessage =>
      'The connection was interrupted. The notice is still not marked as viewed.';

  @override
  String get securityAlertBlockingOverline => 'STOPPED SAFELY';

  @override
  String get securityAlertBlockingTitle => 'This notice cannot be opened';

  @override
  String get securityAlertBlockingMessage =>
      'The current information is not sufficient to continue safely.';

  @override
  String get securityAlertOfflineOverline => 'NO NETWORK CONNECTION';

  @override
  String get securityAlertOfflineTitle => 'Viewing saved information';

  @override
  String get securityAlertOfflineMessage =>
      'The information may not be current. Reconnect before updating it.';

  @override
  String get securityAlertDeniedOverline => 'PROTECTED INFORMATION';

  @override
  String get securityAlertDeniedTitle => 'You cannot view this notice';

  @override
  String get securityAlertDeniedMessage =>
      'The account in use is not allowed to open this information.';

  @override
  String get securityAlertExpiredOverline => 'SIGN IN AGAIN';

  @override
  String get securityAlertExpiredTitle => 'Your sign-in has expired';

  @override
  String get securityAlertExpiredMessage =>
      'Sign in again to view activity in your account.';

  @override
  String get securityAlertReadOnlyOverline => 'VIEW ONLY';

  @override
  String get securityAlertReadOnlyTitle => 'Activity for you to review';

  @override
  String get securityAlertReadOnlyMessage =>
      'You can read this notice but cannot mark it or open the device.';

  @override
  String get securityAlertConfirmationOverline => 'CHECK BEFORE MARKING';

  @override
  String get securityAlertConfirmationTitle => 'Check before marking';

  @override
  String get securityAlertConfirmationMessage =>
      'You can open this notice again after marking it as viewed.';

  @override
  String get securityAlertReducedMotionMessage =>
      'The information is unchanged; unnecessary motion has been reduced.';

  @override
  String get securityAlertLargeTextMessage =>
      'Scroll to review all information and available choices.';

  @override
  String get securityAlertEmptyCardTitle => 'Everything looks calm';

  @override
  String get securityAlertEmptyCardMessage =>
      'There is no information for you to check.';

  @override
  String get securityAlertConfirmationCardTitle =>
      'Mark this notice as viewed?';

  @override
  String get securityAlertConfirmationCardMessage =>
      'This changes only how the notice is shown. Device access is unchanged.';

  @override
  String get securityAlertProtectedCardTitle => 'Go back safely';

  @override
  String get securityAlertProtectedCardMessage =>
      'No information or access has changed.';

  @override
  String get securityAlertNeedsReviewLabel => 'NEEDS YOUR REVIEW';

  @override
  String get securityAlertSeenLabel => 'VIEWED';

  @override
  String get securityAlertCardTitle => 'A device was recently active';

  @override
  String get securityAlertDeviceLabel => 'Device';

  @override
  String get securityAlertTimeLabel => 'Time';

  @override
  String get securityAlertLocationLabel => 'Location information';

  @override
  String get securityAlertLocationValue => 'Precise location is not shown';

  @override
  String get securityAlertAndroidDevice => 'Android phone';

  @override
  String get securityAlertAppleDevice => 'Apple device';

  @override
  String get securityAlertWebDevice => 'Web browser';

  @override
  String securityAlertTimeToday(String time) {
    return 'Today, $time';
  }

  @override
  String securityAlertCardSemanticLabel(
    String status,
    String title,
    String device,
    String time,
    String location,
  ) {
    return '$status. $title. $device. $time. $location';
  }

  @override
  String get securityAlertPrivacyNote =>
      'The notice contains no code or secret information.';

  @override
  String get securityAlertSavedInformationNote =>
      'Saved information may not be current.';

  @override
  String get securityAlertLoadingSemanticLabel =>
      'Loading activity information';

  @override
  String get securityAlertNoChangeNotice =>
      'Opening this notice does not change device access.';

  @override
  String get securityAlertSuccessNotice => 'Device access is unchanged.';

  @override
  String get securityAlertRecoverableNotice =>
      'The notice is not marked and device access is unchanged.';

  @override
  String get securityAlertOfflineNotice =>
      'The notice cannot be updated without a connection.';

  @override
  String get securityAlertProtectedNotice =>
      'No information or access has changed.';

  @override
  String get securityAlertReadOnlyNotice =>
      'The notice and device access remain unchanged.';

  @override
  String get securityAlertConfirmationNotice =>
      'No change has been sent. You can keep the notice unchanged.';

  @override
  String get securityAlertOpenDeviceAction => 'View device';

  @override
  String get securityAlertReviewAcknowledgementAction => 'Mark as viewed';

  @override
  String get securityAlertAcknowledgeAction => 'Mark as viewed';

  @override
  String get securityAlertKeepUnseenAction => 'Keep unchanged';

  @override
  String get securityAlertOpenDevicesAction => 'View your devices';

  @override
  String get securityAlertBackToAccountAction => 'Go back to account';

  @override
  String get securityAlertDoneAction => 'Done';

  @override
  String get securityAlertRetryAction => 'Try again';

  @override
  String get securityAlertSignInAction => 'Sign in again';

  @override
  String get securityAlertLoadingAction => 'Checking…';

  @override
  String get securityAlertWorkingLabel => 'Marking the notice';

  @override
  String get securityAlertBackAction => 'Go back';

  @override
  String get securityAlertFooter =>
      'If you do not recognize the device, open its details before changing access.';

  @override
  String get appSettingsDevelopmentAction => 'View app preferences';

  @override
  String get appSettingsBackLabel => 'Go back';

  @override
  String get appSettingsHelpAction => 'Help';

  @override
  String get appSettingsHelpMessage =>
      'You can adjust each choice and review it before saving.';

  @override
  String get appSettingsDefaultOverline => 'MAKE THE APP YOURS';

  @override
  String get appSettingsDefaultTitle => 'An experience that works for you';

  @override
  String get appSettingsDefaultMessage =>
      'Adjust display, motion, language, and data use.';

  @override
  String get appSettingsLoadingOverline => 'CHECKING YOUR CHOICES';

  @override
  String get appSettingsLoadingTitle => 'Opening your preferences';

  @override
  String get appSettingsLoadingMessage => 'Please wait a moment.';

  @override
  String get appSettingsLoadingCardTitle => 'Getting things ready';

  @override
  String get appSettingsLoadingCardMessage => 'No choice has been changed.';

  @override
  String get appSettingsSuccessOverline => 'CHOICES SAVED';

  @override
  String get appSettingsSuccessTitle => 'Your preferences are updated';

  @override
  String get appSettingsSuccessMessage =>
      'The app will use the choices you confirmed.';

  @override
  String get appSettingsSuccessCardTitle => 'Saved successfully';

  @override
  String get appSettingsSuccessCardMessage =>
      'You can come back and change these choices at any time.';

  @override
  String get appSettingsRecoverableOverline => 'YOU CAN TRY AGAIN';

  @override
  String get appSettingsRecoverableTitle => 'Preferences could not be saved';

  @override
  String get appSettingsRecoverableMessage =>
      'The connection was interrupted. Your on-screen choices are still here.';

  @override
  String get appSettingsRecoverableCardTitle => 'Choices not sent';

  @override
  String get appSettingsRecoverableCardMessage =>
      'Try again when the connection is stable.';

  @override
  String get appSettingsBlockingOverline => 'STOPPED SAFELY';

  @override
  String get appSettingsBlockingTitle => 'Preferences cannot be opened yet';

  @override
  String get appSettingsBlockingMessage =>
      'There is not enough information to continue safely.';

  @override
  String get appSettingsProtectedCardTitle => 'Your choices are unchanged';

  @override
  String get appSettingsProtectedCardMessage =>
      'No preference or device permission has changed.';

  @override
  String get appSettingsOfflineOverline => 'NO NETWORK CONNECTION';

  @override
  String get appSettingsOfflineTitle => 'Viewing saved choices';

  @override
  String get appSettingsOfflineMessage =>
      'This information may not be current. Reconnect before saving.';

  @override
  String get appSettingsOfflineCardTitle => 'Unable to update';

  @override
  String get appSettingsOfflineCardMessage =>
      'The displayed choices have not been sent.';

  @override
  String get appSettingsPermissionOverline => 'DEVICE PERMISSION NEEDED';

  @override
  String get appSettingsPermissionTitle =>
      'Allow notifications on this device?';

  @override
  String get appSettingsPermissionMessage =>
      'This permission is only used for notifications on the device you are using.';

  @override
  String get appSettingsPermissionCardTitle =>
      'Only notifications need this permission';

  @override
  String get appSettingsPermissionCardMessage =>
      'Text size, motion, captions, language, and data saver are unaffected.';

  @override
  String get appSettingsDeniedOverline => 'NOTIFICATIONS ARE OFF';

  @override
  String get appSettingsDeniedTitle =>
      'This device has not allowed notifications';

  @override
  String get appSettingsDeniedMessage =>
      'You can open device settings or keep notifications off.';

  @override
  String get appSettingsDeniedCardTitle => 'Your other choices are still here';

  @override
  String get appSettingsDeniedCardMessage =>
      'Denying permission only affects notifications on this device.';

  @override
  String get appSettingsExpiredOverline => 'SIGN IN AGAIN';

  @override
  String get appSettingsExpiredTitle => 'Your sign-in has expired';

  @override
  String get appSettingsExpiredMessage =>
      'Sign in again to view and save preferences.';

  @override
  String get appSettingsReadOnlyOverline => 'VIEW CHOICES ONLY';

  @override
  String get appSettingsReadOnlyTitle => 'You are viewing preferences';

  @override
  String get appSettingsReadOnlyMessage =>
      'The account in use cannot change these choices.';

  @override
  String get appSettingsConfirmationOverline => 'REVIEW BEFORE SAVING';

  @override
  String get appSettingsConfirmationTitle => 'Save these choices?';

  @override
  String get appSettingsConfirmationMessage =>
      'Only the choices you adjusted will be updated.';

  @override
  String get appSettingsConfirmationCardTitle => 'Ready to save';

  @override
  String get appSettingsConfirmationCardMessage =>
      'You can go back and edit before confirming.';

  @override
  String get appSettingsReducedMotionMessage =>
      'Unnecessary motion is reduced while content and actions stay the same.';

  @override
  String get appSettingsLargeTextMessage =>
      'Content reflows so you can scroll and read everything at a large text size.';

  @override
  String get appSettingsDisplaySectionTitle => 'Display and motion';

  @override
  String get appSettingsLanguageDataSectionTitle => 'Language and data';

  @override
  String get appSettingsTextSizeLabel => 'Text size';

  @override
  String get appSettingsTextSizeHelper =>
      'Choose a text size that is easy for you to read.';

  @override
  String get appSettingsTextSizeStandard => 'Standard';

  @override
  String get appSettingsTextSizeLarge => 'Large';

  @override
  String get appSettingsReduceMotionLabel => 'Reduce motion';

  @override
  String get appSettingsReduceMotionHelper =>
      'Reduce unnecessary effects while keeping the same content.';

  @override
  String get appSettingsCaptionsLabel => 'Always show captions when available';

  @override
  String get appSettingsCaptionsHelper =>
      'Show speech and important sounds as text.';

  @override
  String get appSettingsLanguageLabel => 'Language';

  @override
  String get appSettingsLanguageHelper =>
      'Choose the language shown in the app.';

  @override
  String get appSettingsLanguageVietnamese => 'Tiếng Việt';

  @override
  String get appSettingsLanguageEnglish => 'English';

  @override
  String get appSettingsDataSaverLabel => 'Data saver';

  @override
  String get appSettingsDataSaverHelper =>
      'Reduce large downloads when using mobile data.';

  @override
  String get appSettingsNotificationsLabel => 'Notifications on this device';

  @override
  String get appSettingsNotificationsHelper =>
      'Receive important updates on the device you are using.';

  @override
  String appSettingsChangedCount(int count) {
    return '$count choices will be updated';
  }

  @override
  String get appSettingsNoChangeNotice =>
      'On-screen changes are only sent after you review and confirm them.';

  @override
  String get appSettingsSavedNotice =>
      'Other choices and account access are unchanged.';

  @override
  String get appSettingsNotificationPermissionNotice =>
      'This decision only affects notifications on the device you are using.';

  @override
  String get appSettingsReadOnlyNotice =>
      'No choice changes while you are viewing.';

  @override
  String get appSettingsConfirmationNotice =>
      'No change has been sent. You can still go back and edit.';

  @override
  String get appSettingsRetryNotice =>
      'Your choices have not been sent and remain on screen.';

  @override
  String get appSettingsProtectedNotice =>
      'No preference or device permission has changed.';

  @override
  String get appSettingsSaveAction => 'Continue to save';

  @override
  String get appSettingsRestoreAction => 'Restore initial choices';

  @override
  String get appSettingsConfirmAction => 'Confirm and save';

  @override
  String get appSettingsKeepEditingAction => 'Keep editing';

  @override
  String get appSettingsAllowNotificationsAction => 'Allow notifications';

  @override
  String get appSettingsOpenDeviceSettingsAction => 'Open device settings';

  @override
  String get appSettingsKeepNotificationsOffAction => 'Keep notifications off';

  @override
  String get appSettingsRetryAction => 'Try again';

  @override
  String get appSettingsSignInAction => 'Sign in again';

  @override
  String get appSettingsDoneAction => 'Done';

  @override
  String get appSettingsBackAction => 'Go back';

  @override
  String get appSettingsLoadingAction => 'Checking…';

  @override
  String get appSettingsLoadingSemanticLabel => 'Loading your choices';

  @override
  String get appSettingsPermissionWorkingLabel =>
      'Checking notification permission';

  @override
  String get appSettingsSavingSemanticLabel => 'Saving your choices';

  @override
  String get inviteResponseBackLabel => 'Go back';

  @override
  String get inviteResponseHelpAction => 'Help';

  @override
  String get inviteResponseHelpMessage =>
      'You can close this screen and ask the sender if you need to check anything.';

  @override
  String get inviteResponseDefaultOverline => 'FAMILY INVITATION';

  @override
  String get inviteResponseDefaultTitle => 'You have been invited';

  @override
  String get inviteResponseDefaultMessage =>
      'Review the shared access before choosing.';

  @override
  String get inviteResponseLoadingOverline => 'CHECKING INVITATION';

  @override
  String get inviteResponseLoadingTitle => 'Opening the latest information';

  @override
  String get inviteResponseLoadingMessage =>
      'Please wait while the invitation is checked.';

  @override
  String get inviteResponseSuccessOverline => 'INVITATION ANSWERED';

  @override
  String get inviteResponseAcceptSuccessTitle => 'You joined the family';

  @override
  String get inviteResponseDeclineSuccessTitle => 'You declined the invitation';

  @override
  String get inviteResponseAcceptSuccessMessage =>
      'The access you reviewed applies after the system records the action.';

  @override
  String get inviteResponseDeclineSuccessMessage =>
      'You were not added to the family and the invitation cannot be reused.';

  @override
  String get inviteResponseRecoverableOverline => 'YOU CAN TRY AGAIN';

  @override
  String get inviteResponseRecoverableTitle =>
      'The invitation was not answered';

  @override
  String get inviteResponseRecoverableMessage =>
      'The connection was interrupted. It is safe to try again.';

  @override
  String get inviteResponseBlockingOverline => 'UNABLE TO JOIN';

  @override
  String get inviteResponseBlockingTitle =>
      'The family cannot add a member yet';

  @override
  String get inviteResponseBlockingMessage =>
      'You were not added and no access changed.';

  @override
  String get inviteResponseOfflineOverline => 'NO INTERNET CONNECTION';

  @override
  String get inviteResponseOfflineTitle => 'Connect to check the invitation';

  @override
  String get inviteResponseOfflineMessage =>
      'A connection is required to review current information and send your choice.';

  @override
  String get inviteResponseDeniedOverline => 'UNABLE TO OPEN INVITATION';

  @override
  String get inviteResponseDeniedTitle => 'This account cannot continue';

  @override
  String get inviteResponseDeniedMessage =>
      'Sign in with the invited account or go back.';

  @override
  String get inviteResponseExpiredOverline => 'SIGN IN AGAIN';

  @override
  String get inviteResponseExpiredTitle => 'Your sign-in has expired';

  @override
  String get inviteResponseExpiredMessage =>
      'Sign in again to protect the information and continue.';

  @override
  String get inviteResponseReadOnlyOverline => 'INVITATION NO LONGER ACTIVE';

  @override
  String get inviteResponseReadOnlyTitle => 'This invitation cannot be used';

  @override
  String get inviteResponseReadOnlyMessage =>
      'It expired, was withdrawn, or was already answered.';

  @override
  String get inviteResponseConfirmationOverline => 'REVIEW BEFORE JOINING';

  @override
  String get inviteResponseConfirmationTitle => 'Join this family?';

  @override
  String get inviteResponseConfirmationMessage =>
      'Confirm to receive exactly the access listed below.';

  @override
  String get inviteResponseReducedMotionNotice =>
      'Motion is reduced. Content and choices are unchanged.';

  @override
  String get inviteResponseLargeTextNotice =>
      'Scroll to review everything. No choice has been sent.';

  @override
  String get inviteResponseSummaryLabel => 'Access included in the invitation';

  @override
  String get inviteResponseFamilyLabel => 'Family';

  @override
  String get inviteResponseFamilyValue => 'Inviting family';

  @override
  String get inviteResponseRoleLabel => 'Family access';

  @override
  String get inviteResponseCaregiverRole => 'Caregiver';

  @override
  String get inviteResponseAdminRole => 'Co-manager';

  @override
  String get inviteResponseScopeLabel => 'Child profiles you can view';

  @override
  String inviteResponseScopeCount(int count) {
    return '$count shared profiles';
  }

  @override
  String get inviteResponseExpiryLabel =>
      'This invitation has an expiry and can be used once.';

  @override
  String get inviteResponseNoChangeTitle => 'Nothing has changed';

  @override
  String get inviteResponseNoChangeMessage =>
      'You can accept, decline, or go back.';

  @override
  String get inviteResponseConfirmationNotice =>
      'Access changes only after confirmation. You can still go back.';

  @override
  String get inviteResponseLoadingNotice =>
      'No choice is sent while the invitation is being checked.';

  @override
  String get inviteResponseRetryNotice =>
      'You have not joined the family. The invitation remains unused.';

  @override
  String get inviteResponseProtectedNotice => 'No access has changed.';

  @override
  String get inviteResponseAcceptAction => 'Accept invitation';

  @override
  String get inviteResponseConfirmAction => 'Confirm and join';

  @override
  String get inviteResponseDeclineAction => 'Decline';

  @override
  String get inviteResponseReviewAction => 'Review invitation';

  @override
  String get inviteResponseRetryAction => 'Try again';

  @override
  String get inviteResponseReconnectAction => 'Reconnect';

  @override
  String get inviteResponseSignInAction => 'Sign in again';

  @override
  String get inviteResponseDoneAction => 'Done';

  @override
  String get inviteResponseCloseAction => 'Close';

  @override
  String get inviteResponseWorkingLabel => 'Sending your choice';

  @override
  String get inviteResponseFootnote =>
      'Your answer is recorded only after the action completes.';

  @override
  String get familyMemberDetailBackLabel => 'Back to members';

  @override
  String get familyMemberDetailHelpAction => 'Help';

  @override
  String get familyMemberDetailHelpMessage =>
      'Current access stays unchanged until you confirm and the action completes.';

  @override
  String get familyMemberDetailDefaultOverline => 'CLEAR ACCESS';

  @override
  String familyMemberDetailDefaultTitle(String name) {
    return '$name\'s access';
  }

  @override
  String get familyMemberDetailGenericName => 'Member';

  @override
  String get familyMemberDetailDefaultMessage =>
      'Review what this person can do and how many child profiles they can view.';

  @override
  String get familyMemberDetailLoadingOverline => 'OPENING INFORMATION';

  @override
  String get familyMemberDetailLoadingTitle => 'Getting the latest access';

  @override
  String get familyMemberDetailLoadingMessage =>
      'Please wait while member information is refreshed.';

  @override
  String get familyMemberDetailSuccessOverline => 'CHANGE SAVED';

  @override
  String get familyMemberDetailUpdateSuccessTitle => 'The new access is active';

  @override
  String get familyMemberDetailRevokeSuccessTitle => 'Access has stopped';

  @override
  String get familyMemberDetailUpdateSuccessMessage =>
      'The member receives new access when the system checks again.';

  @override
  String get familyMemberDetailRevokeSuccessMessage =>
      'The member account remains and family data is preserved.';

  @override
  String get familyMemberDetailRecoverableOverline => 'INFORMATION CHANGED';

  @override
  String get familyMemberDetailRecoverableTitle =>
      'Review the latest information';

  @override
  String get familyMemberDetailRecoverableMessage =>
      'Your change was not saved and previous access remains.';

  @override
  String get familyMemberDetailBlockingOverline => 'STOPPED SAFELY';

  @override
  String get familyMemberDetailBlockingTitle => 'Unable to save the change';

  @override
  String get familyMemberDetailBlockingMessage =>
      'No access changed. You can go back and try later.';

  @override
  String get familyMemberDetailOfflineOverline => 'NO INTERNET CONNECTION';

  @override
  String get familyMemberDetailOfflineTitle =>
      'Viewing the latest saved information';

  @override
  String get familyMemberDetailOfflineMessage =>
      'Reconnect before changing or stopping access.';

  @override
  String get familyMemberDetailVerifyOverline =>
      'PROTECTING AN IMPORTANT CHANGE';

  @override
  String get familyMemberDetailVerifyTitle => 'Verify again to continue';

  @override
  String get familyMemberDetailVerifyMessage =>
      'No access changes before you verify.';

  @override
  String get familyMemberDetailDeniedOverline => 'INFORMATION PROTECTED';

  @override
  String get familyMemberDetailDeniedTitle => 'You cannot manage this member';

  @override
  String get familyMemberDetailDeniedMessage =>
      'Member information is hidden and no access changed.';

  @override
  String get familyMemberDetailExpiredOverline => 'SIGN IN AGAIN';

  @override
  String get familyMemberDetailExpiredTitle => 'Your sign-in has expired';

  @override
  String get familyMemberDetailExpiredMessage =>
      'Sign in again to protect the information and continue.';

  @override
  String get familyMemberDetailReadOnlyOverline => 'YOUR ACCESS';

  @override
  String get familyMemberDetailReadOnlyTitle =>
      'You can only view this information';

  @override
  String get familyMemberDetailReadOnlyMessage =>
      'The current account cannot change this person\'s access.';

  @override
  String get familyMemberDetailConfirmationOverline => 'REVIEW BEFORE SAVING';

  @override
  String get familyMemberDetailConfirmationTitle =>
      'Confirm this access change?';

  @override
  String get familyMemberDetailConfirmationMessage =>
      'Ownership stays unchanged. No change has been sent.';

  @override
  String get familyMemberDetailRevokeOverline => 'CONFIRM ACCESS REMOVAL';

  @override
  String get familyMemberDetailRevokeTitle => 'Stop this member\'s access?';

  @override
  String get familyMemberDetailRevokeMessage =>
      'This person will no longer open family content or shared child profiles.';

  @override
  String get familyMemberDetailCurrentRoleLabel => 'Current access';

  @override
  String get familyMemberDetailChooseRoleLabel =>
      'Choose one appropriate level';

  @override
  String get familyMemberDetailCaregiverRole => 'Caregiver';

  @override
  String get familyMemberDetailCaregiverDescription =>
      'Use content and view shared profiles.';

  @override
  String get familyMemberDetailAdminRole => 'Co-manager';

  @override
  String get familyMemberDetailAdminDescription =>
      'Manage members and profiles without changing ownership.';

  @override
  String get familyMemberDetailActiveStatus => 'Active member';

  @override
  String get familyMemberDetailScopeTitle =>
      'Child profiles this person can view';

  @override
  String familyMemberDetailScopeCount(int count) {
    return '$count shared profiles';
  }

  @override
  String get familyMemberDetailAdjustScopeAction => 'Adjust';

  @override
  String get familyMemberDetailBeforeLabel => 'Before';

  @override
  String get familyMemberDetailAfterLabel => 'After';

  @override
  String get familyMemberDetailNoChangeTitle => 'Nothing has changed';

  @override
  String get familyMemberDetailNoChangeMessage =>
      'Current access remains unchanged.';

  @override
  String get familyMemberDetailReducedMotionNotice =>
      'Motion is reduced. Content and actions are unchanged.';

  @override
  String get familyMemberDetailLargeTextNotice =>
      'Scroll to review everything. Current access remains.';

  @override
  String get familyMemberDetailRevokeImpactTitle =>
      'Access stops after confirmation';

  @override
  String get familyMemberDetailRevokeImpactMessage =>
      'The member cannot continue opening family content.';

  @override
  String get familyMemberDetailPreservedTitle => 'Family data is preserved';

  @override
  String get familyMemberDetailPreservedMessage =>
      'Child profiles and owned content are not deleted.';

  @override
  String get familyMemberDetailSaveAction => 'Save changes';

  @override
  String get familyMemberDetailConfirmAction => 'Confirm change';

  @override
  String get familyMemberDetailRevokeAction => 'Stop access';

  @override
  String get familyMemberDetailKeepAccessAction => 'Keep access';

  @override
  String get familyMemberDetailEditAction => 'Continue editing';

  @override
  String get familyMemberDetailRetryAction => 'Load latest information';

  @override
  String get familyMemberDetailReconnectAction => 'Reconnect';

  @override
  String get familyMemberDetailVerifyAction => 'Verify again';

  @override
  String get familyMemberDetailSignInAction => 'Sign in again';

  @override
  String get familyMemberDetailDoneAction => 'Done';

  @override
  String get familyMemberDetailBackAction => 'Go back';

  @override
  String get familyMemberDetailWorkingLabel => 'Recording the change';

  @override
  String get familyMemberDetailFootnote =>
      'You can always review before a change is recorded.';

  @override
  String get recentAuthActionSharedDeviceDisable =>
      'turn off shared-device mode';

  @override
  String get sharedDeviceModeDevelopmentAction => 'View shared-device mode';

  @override
  String get sharedDeviceModeBackLabel => 'Back to security';

  @override
  String get sharedDeviceModeHelpAction => 'Help';

  @override
  String get sharedDeviceModeHelpMessage =>
      'Each adult uses their own account. A child does not need an account to use the shared device.';

  @override
  String get sharedDeviceModeDefaultOverline => 'SHARED DEVICE';

  @override
  String get sharedDeviceModeDefaultTitle => 'Keep the adult area protected';

  @override
  String get sharedDeviceModeDefaultMessage =>
      'Each adult enters with their own account. The adult area locks automatically after 5 minutes.';

  @override
  String get sharedDeviceModeLoadingOverline => 'CHECKING THIS DEVICE';

  @override
  String get sharedDeviceModeLoadingTitle => 'Opening the shared-device status';

  @override
  String get sharedDeviceModeLoadingMessage => 'Please wait a moment.';

  @override
  String get sharedDeviceModeEmptyOverline => 'NOT ENABLED ON THIS DEVICE';

  @override
  String get sharedDeviceModeEmptyTitle => 'This device is working normally';

  @override
  String get sharedDeviceModeEmptyMessage =>
      'You can enable shared-device mode after reviewing how the adult area is protected.';

  @override
  String get sharedDeviceModeSuccessOverline => 'UPDATED';

  @override
  String get sharedDeviceModeSuccessTitle => 'The change has been recorded';

  @override
  String get sharedDeviceModeSuccessMessage =>
      'The new status has been saved. You can continue safely.';

  @override
  String get sharedDeviceModeRecoverableOverline => 'YOU CAN TRY AGAIN';

  @override
  String get sharedDeviceModeRecoverableTitle =>
      'The change could not be recorded';

  @override
  String get sharedDeviceModeRecoverableMessage =>
      'The device keeps its last safe status. Load the latest status before continuing.';

  @override
  String get sharedDeviceModeBlockingOverline => 'STOPPED SAFELY';

  @override
  String get sharedDeviceModeBlockingTitle =>
      'Shared-device mode cannot be opened';

  @override
  String get sharedDeviceModeBlockingMessage =>
      'No change was recorded. You can go back or view help.';

  @override
  String get sharedDeviceModeOfflineOverline => 'NO NETWORK CONNECTION';

  @override
  String get sharedDeviceModeOfflineTitle => 'Changes are paused';

  @override
  String get sharedDeviceModeOfflineMessage =>
      'No request is queued. If you just left the adult area, this device has locked it locally.';

  @override
  String get sharedDeviceModePermissionOverline => 'VERIFY AGAIN';

  @override
  String get sharedDeviceModePermissionTitle =>
      'Confirm it is you before continuing';

  @override
  String get sharedDeviceModePermissionMessage =>
      'This step protects shared-device settings. No change has been made yet.';

  @override
  String get sharedDeviceModeDeniedOverline => 'SETTINGS PROTECTED';

  @override
  String get sharedDeviceModeDeniedTitle =>
      'You cannot change this setting yet';

  @override
  String get sharedDeviceModeDeniedMessage =>
      'The current status is unchanged. The household owner can change shared-device settings.';

  @override
  String get sharedDeviceModeExpiredOverline => 'SIGN IN AGAIN';

  @override
  String get sharedDeviceModeExpiredTitle => 'Your sign-in has expired';

  @override
  String get sharedDeviceModeExpiredMessage =>
      'Sign in again with an adult account to load the latest status.';

  @override
  String get sharedDeviceModeReadOnlyOverline => 'VIEW ONLY';

  @override
  String get sharedDeviceModeReadOnlyTitle =>
      'You are viewing shared-device status';

  @override
  String get sharedDeviceModeReadOnlyMessage =>
      'You cannot change this setting. The current status is not affected.';

  @override
  String get sharedDeviceModeConfirmationOverline => 'REVIEW BEFORE CHANGING';

  @override
  String get sharedDeviceModeEnableConfirmationTitle =>
      'Enable shared-device mode on this device?';

  @override
  String get sharedDeviceModeEnableConfirmationMessage =>
      'Each adult will use their own account. The adult area locks automatically after 5 minutes.';

  @override
  String get sharedDeviceModeDisableConfirmationTitle =>
      'Turn off shared-device mode on this device?';

  @override
  String get sharedDeviceModeDisableConfirmationMessage =>
      'The device will stop using separate adult entry. Household data is not deleted.';

  @override
  String get sharedDeviceModeReducedMotionMessage =>
      'Motion is reduced. Status and protection steps are unchanged.';

  @override
  String get sharedDeviceModeLargeTextMessage =>
      'Scroll to view everything. Protection actions remain available.';

  @override
  String get sharedDeviceModeStatusSectionTitle => 'Status on this device';

  @override
  String get sharedDeviceModeStatusLabel => 'Current status';

  @override
  String get sharedDeviceModeStatusNotEnabled => 'Not enabled';

  @override
  String get sharedDeviceModeStatusAdultReady => 'Ready to share';

  @override
  String get sharedDeviceModeStatusParentMode => 'Adult area is open';

  @override
  String get sharedDeviceModeStatusDisabled => 'Turned off';

  @override
  String get sharedDeviceModeStatusRevoked => 'Device is no longer allowed';

  @override
  String get sharedDeviceModeSeparateAccountsTitle =>
      'Each adult uses a separate account';

  @override
  String get sharedDeviceModeSeparateAccountsMessage =>
      'There is no shared code and no child account is created.';

  @override
  String get sharedDeviceModeAutoLockTitle =>
      'Locks automatically after 5 minutes';

  @override
  String get sharedDeviceModeAutoLockMessage =>
      'The adult area cannot remain open indefinitely.';

  @override
  String get sharedDeviceModeOnlineOnlyTitle =>
      'Changes need a network connection';

  @override
  String get sharedDeviceModeOnlineOnlyMessage =>
      'The app does not queue enable, disable, or user-switch requests while disconnected.';

  @override
  String get sharedDeviceModeNoChangeNotice =>
      'Nothing has changed. The current status is preserved.';

  @override
  String get sharedDeviceModeSuccessNotice =>
      'Only shared-device status on this device changed.';

  @override
  String get sharedDeviceModeOfflineNotice =>
      'No remote change is confirmed while the device is disconnected.';

  @override
  String get sharedDeviceModeProtectedNotice =>
      'Household data and child profiles are not deleted by this action.';

  @override
  String get sharedDeviceModeLocalExitNotice =>
      'The adult area is locked on this device. Reconnect to check the shared status.';

  @override
  String get sharedDeviceModeEnableAction => 'Enable on this device';

  @override
  String get sharedDeviceModeEnterParentAction => 'Enter the adult area';

  @override
  String get sharedDeviceModeExitParentAction => 'Leave the adult area';

  @override
  String get sharedDeviceModeDisableAction => 'Turn off shared-device mode';

  @override
  String get sharedDeviceModeConfirmEnableAction => 'Confirm enable';

  @override
  String get sharedDeviceModeConfirmDisableAction => 'Confirm turn off';

  @override
  String get sharedDeviceModeKeepAction => 'Keep current setting';

  @override
  String get sharedDeviceModeAuthenticateAction => 'Verify again';

  @override
  String get sharedDeviceModeRetryAction => 'Load latest status';

  @override
  String get sharedDeviceModeSignInAction => 'Sign in again';

  @override
  String get sharedDeviceModeDoneAction => 'Done';

  @override
  String get sharedDeviceModeBackAction => 'Go back';

  @override
  String get sharedDeviceModeLoadingAction => 'Checking…';

  @override
  String get sharedDeviceModeWorkingLabel => 'Recording the change';

  @override
  String get sharedDeviceModeFooter =>
      'A child does not need an account, passcode, or biometric data to use the shared device.';

  @override
  String get parentHomeLogoLabel => 'Active Playbook';

  @override
  String get parentHomeHelpAction => 'Help';

  @override
  String get parentHomeHelpMessage =>
      'From here you can open a child profile, manage the household, review devices, or change settings.';

  @override
  String get parentHomeOverline => 'FAMILY SPACE';

  @override
  String get parentHomeTitle => 'Begin gently, together.';

  @override
  String get parentHomeMessage =>
      'Profiles, caregivers, and devices are arranged in one place.';

  @override
  String get parentHomeProfileLabel => 'Child profile';

  @override
  String get parentHomeUnnamedProfile => 'Child profile';

  @override
  String get parentHomeOpenProfileAction => 'View child profile';

  @override
  String get parentHomeCreateProfileAction => 'Create a child profile';

  @override
  String parentHomePortraitLabel(String childName) {
    return 'Profile for $childName';
  }

  @override
  String parentHomeCareSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adults are caring together',
      one: '1 adult is caring for this child',
      zero: 'No adults in this household yet',
    );
    return '$_temp0';
  }

  @override
  String parentHomePendingSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invitations are awaiting a response',
      one: '1 invitation is awaiting a response',
      zero: 'No pending invitations',
    );
    return '$_temp0';
  }

  @override
  String get parentHomeManageOverline => 'FOR ADULTS';

  @override
  String get parentHomeManageTitle => 'What would you like to manage?';

  @override
  String get parentHomeFamilyTitle => 'Family';

  @override
  String get parentHomeFamilyDetail =>
      'Members, invitations, and child profiles';

  @override
  String get parentHomeFamilyActionLabel => 'Open family management';

  @override
  String get parentHomeSecurityTitle => 'Devices and sign-in';

  @override
  String get parentHomeSecurityDetail =>
      'Devices used and ways to protect the account';

  @override
  String get parentHomeSecurityActionLabel => 'Open devices and sign-in';

  @override
  String get parentHomeSettingsTitle => 'Settings';

  @override
  String get parentHomeSettingsDetail => 'Display, notifications, and data use';

  @override
  String get parentHomeSettingsActionLabel => 'Open settings';

  @override
  String get parentHomePrivacyNote =>
      'A child uses a dependent profile and does not need a separate sign-in account.';

  @override
  String get parentHomeLoadingLabel => 'Preparing the family space';

  @override
  String get parentHomeEmptyTitle => 'Start a space for your family';

  @override
  String get parentHomeEmptyMessage =>
      'You do not have a family space yet. Create one shared place before adding a child profile.';

  @override
  String get parentHomeCreateHouseholdAction => 'Create family space';

  @override
  String get parentHomeOfflineWithCache =>
      'There is no network connection. You are viewing the most recently loaded information.';

  @override
  String get parentHomeOfflineTitle => 'Connect to open the family space';

  @override
  String get parentHomeOfflineMessage =>
      'Family information has not been loaded on this device. Connect and try again.';

  @override
  String get parentHomeRecoverableTitle =>
      'The family space could not be loaded';

  @override
  String get parentHomeRecoverableMessage =>
      'Current information has not changed. You can try loading it again.';

  @override
  String get parentHomeBlockingTitle =>
      'The right family space cannot be opened yet';

  @override
  String get parentHomeBlockingMessage =>
      'You have more than one family space or some information is incomplete. Open Help to continue.';

  @override
  String get parentHomeDeniedTitle => 'You cannot view this space';

  @override
  String get parentHomeDeniedMessage =>
      'Your current access does not allow this family information to be opened.';

  @override
  String get parentHomeExpiredTitle => 'Sign in again';

  @override
  String get parentHomeExpiredMessage =>
      'Your sign-in has expired. Family information has not been shown.';

  @override
  String get parentHomeRetryAction => 'Try again';

  @override
  String get parentHomeSignInAction => 'Sign in again';

  @override
  String get parentHomeNoChildMessage =>
      'There is no child profile in this space yet.';
}
