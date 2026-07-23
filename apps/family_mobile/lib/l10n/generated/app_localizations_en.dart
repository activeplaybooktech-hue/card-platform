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
}
