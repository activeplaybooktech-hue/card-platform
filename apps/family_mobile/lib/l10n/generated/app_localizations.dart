import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In vi, this message translates to:
  /// **'Active Playbook'**
  String get appTitle;

  /// No description provided for @notFoundTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy trang'**
  String get notFoundTitle;

  /// No description provided for @notFoundMessage.
  ///
  /// In vi, this message translates to:
  /// **'Trang này không có trong ứng dụng. Bạn có thể quay lại trang đầu.'**
  String get notFoundMessage;

  /// No description provided for @homeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Active Playbook dành cho gia đình'**
  String get homeTitle;

  /// No description provided for @homeNotice.
  ///
  /// In vi, this message translates to:
  /// **'Bản minh hoạ này không kết nối tài khoản, máy ảnh hoặc dữ liệu thật.'**
  String get homeNotice;

  /// No description provided for @parentAreaAction.
  ///
  /// In vi, this message translates to:
  /// **'Khu vực phụ huynh'**
  String get parentAreaAction;

  /// No description provided for @playAreaAction.
  ///
  /// In vi, this message translates to:
  /// **'Khu vực vui chơi'**
  String get playAreaAction;

  /// No description provided for @componentsAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem thư viện thành phần'**
  String get componentsAction;

  /// No description provided for @statesAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem các cách ứng dụng phản hồi'**
  String get statesAction;

  /// No description provided for @typographyAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem mẫu chữ tiếng Việt'**
  String get typographyAction;

  /// No description provided for @motionAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem chuyển động minh hoạ'**
  String get motionAction;

  /// No description provided for @parentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khu vực phụ huynh'**
  String get parentTitle;

  /// No description provided for @parentNotice.
  ///
  /// In vi, this message translates to:
  /// **'Không có dữ liệu gia đình nào được đọc hoặc thay đổi trong bản minh hoạ này.'**
  String get parentNotice;

  /// No description provided for @playTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khoảnh khắc khám phá'**
  String get playTitle;

  /// No description provided for @startMomentAction.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu khoảnh khắc minh hoạ'**
  String get startMomentAction;

  /// No description provided for @handoffTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã đến điểm dừng'**
  String get handoffTitle;

  /// No description provided for @handoffMessage.
  ///
  /// In vi, this message translates to:
  /// **'Khoảnh khắc minh hoạ đã kết thúc. Hãy cùng phụ huynh chọn bước tiếp theo.'**
  String get handoffMessage;

  /// No description provided for @continueWithParentAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục cùng phụ huynh'**
  String get continueWithParentAction;

  /// No description provided for @parentGateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần phụ huynh hỗ trợ'**
  String get parentGateTitle;

  /// No description provided for @parentGateMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hãy đưa thiết bị cho phụ huynh để tiếp tục.'**
  String get parentGateMessage;

  /// No description provided for @backAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get backAction;

  /// No description provided for @closeAction.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get closeAction;

  /// No description provided for @retryAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get retryAction;

  /// No description provided for @allowAction.
  ///
  /// In vi, this message translates to:
  /// **'Cho phép truy cập'**
  String get allowAction;

  /// No description provided for @signInAgainAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại'**
  String get signInAgainAction;

  /// No description provided for @loadingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải nội dung'**
  String get loadingLabel;

  /// No description provided for @emptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có nội dung'**
  String get emptyTitle;

  /// No description provided for @emptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung sẽ xuất hiện ở đây khi đã sẵn sàng.'**
  String get emptyMessage;

  /// No description provided for @offlineWithCacheMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không có kết nối mạng. Nội dung đã lưu vẫn có thể xem.'**
  String get offlineWithCacheMessage;

  /// No description provided for @offlineWithoutCacheTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải nội dung'**
  String get offlineWithoutCacheTitle;

  /// No description provided for @offlineWithoutCacheMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị không có kết nối mạng và chưa có bản đã lưu. Dữ liệu của bạn chưa bị thay đổi.'**
  String get offlineWithoutCacheMessage;

  /// No description provided for @recoverableErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được nội dung'**
  String get recoverableErrorTitle;

  /// No description provided for @recoverableErrorMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể thử lại. Dữ liệu của bạn chưa bị thay đổi.'**
  String get recoverableErrorMessage;

  /// No description provided for @blockingErrorTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tiếp tục'**
  String get blockingErrorTitle;

  /// No description provided for @blockingErrorMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng chưa thể hoàn thành bước này. Dữ liệu của bạn chưa bị thay đổi.'**
  String get blockingErrorMessage;

  /// No description provided for @permissionRequiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần quyền truy cập'**
  String get permissionRequiredTitle;

  /// No description provided for @permissionRequiredMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hãy cho phép quyền cần thiết để dùng tính năng này.'**
  String get permissionRequiredMessage;

  /// No description provided for @permissionDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền truy cập chưa được cho phép'**
  String get permissionDeniedTitle;

  /// No description provided for @permissionDeniedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể tiếp tục mà không dùng tính năng này hoặc thay đổi quyền trong cài đặt.'**
  String get permissionDeniedMessage;

  /// No description provided for @signedOutTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần đăng nhập lại'**
  String get signedOutTitle;

  /// No description provided for @signedOutMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin đăng nhập không còn hiệu lực. Dữ liệu đã lưu của bạn không bị xoá.'**
  String get signedOutMessage;

  /// No description provided for @readOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ có thể xem'**
  String get readOnlyTitle;

  /// No description provided for @readOnlyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể xem nội dung nhưng chưa thể thay đổi nội dung lúc này.'**
  String get readOnlyMessage;

  /// No description provided for @componentGalleryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thư viện thành phần'**
  String get componentGalleryTitle;

  /// No description provided for @stateGalleryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Các cách ứng dụng phản hồi'**
  String get stateGalleryTitle;

  /// No description provided for @typographyGalleryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu chữ tiếng Việt'**
  String get typographyGalleryTitle;

  /// No description provided for @motionGalleryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển động minh hoạ'**
  String get motionGalleryTitle;

  /// No description provided for @primaryActionSample.
  ///
  /// In vi, this message translates to:
  /// **'Hành động chính'**
  String get primaryActionSample;

  /// No description provided for @secondaryActionSample.
  ///
  /// In vi, this message translates to:
  /// **'Hành động phụ'**
  String get secondaryActionSample;

  /// No description provided for @tertiaryActionSample.
  ///
  /// In vi, this message translates to:
  /// **'Tìm hiểu thêm'**
  String get tertiaryActionSample;

  /// No description provided for @destructiveActionSample.
  ///
  /// In vi, this message translates to:
  /// **'Xoá bản minh hoạ'**
  String get destructiveActionSample;

  /// No description provided for @disabledActionSample.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể chọn'**
  String get disabledActionSample;

  /// No description provided for @inputLabelSample.
  ///
  /// In vi, this message translates to:
  /// **'Tên hiển thị'**
  String get inputLabelSample;

  /// No description provided for @inputHelperSample.
  ///
  /// In vi, this message translates to:
  /// **'Dùng tên mà gia đình dễ nhận ra.'**
  String get inputHelperSample;

  /// No description provided for @inputErrorSample.
  ///
  /// In vi, this message translates to:
  /// **'Hãy nhập ít nhất hai ký tự.'**
  String get inputErrorSample;

  /// No description provided for @searchLabelSample.
  ///
  /// In vi, this message translates to:
  /// **'Tìm nội dung'**
  String get searchLabelSample;

  /// No description provided for @searchIconLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng tìm kiếm'**
  String get searchIconLabel;

  /// No description provided for @trustNoticeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin quan trọng'**
  String get trustNoticeLabel;

  /// No description provided for @trustNoticeSample.
  ///
  /// In vi, this message translates to:
  /// **'Không có dữ liệu thật nào được dùng trong thư viện này.'**
  String get trustNoticeSample;

  /// No description provided for @vietnameseSampleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt rõ ràng ở mọi kích thước'**
  String get vietnameseSampleTitle;

  /// No description provided for @vietnameseSampleBody.
  ///
  /// In vi, this message translates to:
  /// **'Bé khám phá chú hươu cao cổ, quả bưởi và những điều kỳ diệu dịu dàng.'**
  String get vietnameseSampleBody;

  /// No description provided for @pluralCards.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =0{Chưa có thẻ} =1{Có 1 thẻ} other{Có {count} thẻ}}'**
  String pluralCards(int count);

  /// No description provided for @motionReducedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giảm chuyển động'**
  String get motionReducedLabel;

  /// No description provided for @motionStandardLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển động tiêu chuẩn'**
  String get motionStandardLabel;

  /// No description provided for @motionStaticDescription.
  ///
  /// In vi, this message translates to:
  /// **'Hình minh hoạ tĩnh'**
  String get motionStaticDescription;

  /// No description provided for @motionAnimatedDescription.
  ///
  /// In vi, this message translates to:
  /// **'Hình minh hoạ chuyển nhẹ'**
  String get motionAnimatedDescription;

  /// No description provided for @logoSemanticLabel.
  ///
  /// In vi, this message translates to:
  /// **'Active Playbook'**
  String get logoSemanticLabel;

  /// No description provided for @readOnlyContentSample.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung minh hoạ chỉ để xem'**
  String get readOnlyContentSample;

  /// No description provided for @cachedContentSample.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung minh hoạ đã lưu'**
  String get cachedContentSample;

  /// No description provided for @regularContentSample.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung minh hoạ đã sẵn sàng'**
  String get regularContentSample;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
