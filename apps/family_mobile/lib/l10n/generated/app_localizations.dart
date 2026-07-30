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

  /// No description provided for @bootstrapBrandKicker.
  ///
  /// In vi, this message translates to:
  /// **'ACTIVE PLAYBOOK'**
  String get bootstrapBrandKicker;

  /// No description provided for @bootstrapSafeStartLabel.
  ///
  /// In vi, this message translates to:
  /// **'Khởi động an toàn'**
  String get bootstrapSafeStartLabel;

  /// No description provided for @bootstrapBrandOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHẠM THẺ. MỞ THẾ GIỚI.'**
  String get bootstrapBrandOverline;

  /// No description provided for @bootstrapIllustrationLabel.
  ///
  /// In vi, this message translates to:
  /// **'Active Playbook đang khởi động'**
  String get bootstrapIllustrationLabel;

  /// No description provided for @bootstrapDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mọi thứ đã sẵn sàng'**
  String get bootstrapDefaultTitle;

  /// No description provided for @bootstrapDefaultMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng đã kiểm tra xong trên thiết bị này. Bạn có thể tiếp tục khi sẵn sàng.'**
  String get bootstrapDefaultMessage;

  /// No description provided for @bootstrapLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang chuẩn bị trải nghiệm'**
  String get bootstrapLoadingTitle;

  /// No description provided for @bootstrapLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi đang chuẩn bị để bạn có thể tiếp tục an toàn trên thiết bị này.'**
  String get bootstrapLoadingMessage;

  /// No description provided for @bootstrapSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã chuẩn bị xong'**
  String get bootstrapSuccessTitle;

  /// No description provided for @bootstrapSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng đã sẵn sàng để bạn tiếp tục.'**
  String get bootstrapSuccessMessage;

  /// No description provided for @bootstrapRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể hoàn tất'**
  String get bootstrapRecoverableTitle;

  /// No description provided for @bootstrapRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối vừa bị gián đoạn. Bạn có thể thử lại mà không mất thay đổi.'**
  String get bootstrapRecoverableMessage;

  /// No description provided for @bootstrapBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tiếp tục'**
  String get bootstrapBlockingTitle;

  /// No description provided for @bootstrapBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng chưa thể hoàn tất bước kiểm tra trên thiết bị này.'**
  String get bootstrapBlockingMessage;

  /// No description provided for @bootstrapOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có kết nối mạng'**
  String get bootstrapOfflineTitle;

  /// No description provided for @bootstrapOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Một số nội dung có thể chưa sẵn sàng cho đến khi thiết bị kết nối lại.'**
  String get bootstrapOfflineMessage;

  /// No description provided for @bootstrapSignedOutTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần đăng nhập lại'**
  String get bootstrapSignedOutTitle;

  /// No description provided for @bootstrapSignedOutMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại để tiếp tục. Thao tác trước đó chưa được ghi nhận.'**
  String get bootstrapSignedOutMessage;

  /// No description provided for @bootstrapReadOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang ở chế độ chỉ xem'**
  String get bootstrapReadOnlyTitle;

  /// No description provided for @bootstrapReadOnlyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể xem nội dung hiện có nhưng chưa thể thực hiện thay đổi.'**
  String get bootstrapReadOnlyMessage;

  /// No description provided for @bootstrapReadyLabel.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng trên thiết bị này'**
  String get bootstrapReadyLabel;

  /// No description provided for @bootstrapReadyDetail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào khi bạn chưa chọn tiếp tục'**
  String get bootstrapReadyDetail;

  /// No description provided for @bootstrapCompleteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra đã hoàn tất'**
  String get bootstrapCompleteLabel;

  /// No description provided for @bootstrapCompleteDetail.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể tiếp tục khi sẵn sàng'**
  String get bootstrapCompleteDetail;

  /// No description provided for @bootstrapLoadingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra để tiếp tục'**
  String get bootstrapLoadingLabel;

  /// No description provided for @bootstrapLoadingDetail.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chờ trong giây lát'**
  String get bootstrapLoadingDetail;

  /// No description provided for @bootstrapLoadingAction.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra…'**
  String get bootstrapLoadingAction;

  /// No description provided for @bootstrapRecoverableLabel.
  ///
  /// In vi, this message translates to:
  /// **'Có thể thử lại'**
  String get bootstrapRecoverableLabel;

  /// No description provided for @bootstrapBlockingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cần thử lại'**
  String get bootstrapBlockingLabel;

  /// No description provided for @bootstrapOfflineLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị chưa kết nối mạng'**
  String get bootstrapOfflineLabel;

  /// No description provided for @bootstrapSignedOutLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cần đăng nhập lại'**
  String get bootstrapSignedOutLabel;

  /// No description provided for @bootstrapReadOnlyLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quyền chỉnh sửa chưa khả dụng'**
  String get bootstrapReadOnlyLabel;

  /// No description provided for @bootstrapNoChangeDetail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào được thực hiện'**
  String get bootstrapNoChangeDetail;

  /// No description provided for @bootstrapUnsentDetail.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin chưa gửi vẫn chưa được xử lý'**
  String get bootstrapUnsentDetail;

  /// No description provided for @bootstrapOfflineUnsentDetail.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào được gửi'**
  String get bootstrapOfflineUnsentDetail;

  /// No description provided for @bootstrapReadOnlyDetail.
  ///
  /// In vi, this message translates to:
  /// **'Mọi nội dung hiện có vẫn được giữ nguyên'**
  String get bootstrapReadOnlyDetail;

  /// No description provided for @bootstrapReducedMotionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng đã kiểm tra xong và giảm các chuyển động không cần thiết.'**
  String get bootstrapReducedMotionMessage;

  /// No description provided for @bootstrapReducedMotionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đã giảm chuyển động'**
  String get bootstrapReducedMotionLabel;

  /// No description provided for @bootstrapReducedMotionDetail.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung và thao tác vẫn được giữ nguyên'**
  String get bootstrapReducedMotionDetail;

  /// No description provided for @bootstrapLargeTextLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chữ lớn đang được bật'**
  String get bootstrapLargeTextLabel;

  /// No description provided for @bootstrapLargeTextDetail.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung có thể cuộn và không bị cắt'**
  String get bootstrapLargeTextDetail;

  /// No description provided for @bootstrapContinueAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get bootstrapContinueAction;

  /// No description provided for @bootstrapContinueViewingAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục xem'**
  String get bootstrapContinueViewingAction;

  /// No description provided for @bootstrapReconnectAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử kết nối lại'**
  String get bootstrapReconnectAction;

  /// No description provided for @bootstrapUseOfflineAction.
  ///
  /// In vi, this message translates to:
  /// **'Dùng khi không có mạng'**
  String get bootstrapUseOfflineAction;

  /// No description provided for @bootstrapUseOfflineShortAction.
  ///
  /// In vi, this message translates to:
  /// **'Dùng ngoại tuyến'**
  String get bootstrapUseOfflineShortAction;

  /// No description provided for @bootstrapStopAction.
  ///
  /// In vi, this message translates to:
  /// **'Dừng và quay lại sau'**
  String get bootstrapStopAction;

  /// No description provided for @bootstrapSafeStopNote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn luôn có thể dừng tại đây và quay lại sau.'**
  String get bootstrapSafeStopNote;

  /// No description provided for @adultAuthBackAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get adultAuthBackAction;

  /// No description provided for @adultAuthOverline.
  ///
  /// In vi, this message translates to:
  /// **'DÀNH CHO NGƯỜI LỚN'**
  String get adultAuthOverline;

  /// No description provided for @adultAuthLoginTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng bạn'**
  String get adultAuthLoginTitle;

  /// No description provided for @adultAuthLoginMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập để tiếp tục với không gian gia đình của bạn.'**
  String get adultAuthLoginMessage;

  /// No description provided for @adultAuthRegisterTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản người lớn'**
  String get adultAuthRegisterTitle;

  /// No description provided for @adultAuthRegisterMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản người lớn để bắt đầu không gian gia đình.'**
  String get adultAuthRegisterMessage;

  /// No description provided for @adultAuthEmailLabel.
  ///
  /// In vi, this message translates to:
  /// **'Email của bạn'**
  String get adultAuthEmailLabel;

  /// No description provided for @adultAuthEmailHint.
  ///
  /// In vi, this message translates to:
  /// **'ten@example.com'**
  String get adultAuthEmailHint;

  /// No description provided for @adultAuthEmailHelper.
  ///
  /// In vi, this message translates to:
  /// **'Email giúp ứng dụng chuẩn bị đúng bước xác minh tiếp theo.'**
  String get adultAuthEmailHelper;

  /// No description provided for @adultAuthEmailRequiredError.
  ///
  /// In vi, this message translates to:
  /// **'Hãy nhập email của bạn.'**
  String get adultAuthEmailRequiredError;

  /// No description provided for @adultAuthEmailInvalidError.
  ///
  /// In vi, this message translates to:
  /// **'Hãy kiểm tra lại địa chỉ email.'**
  String get adultAuthEmailInvalidError;

  /// No description provided for @adultAuthPasskeyAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục bằng khóa truy cập'**
  String get adultAuthPasskeyAction;

  /// No description provided for @adultAuthPasskeyExplanation.
  ///
  /// In vi, this message translates to:
  /// **'Khóa truy cập giúp thiết bị xác minh bạn mà không cần mật khẩu.'**
  String get adultAuthPasskeyExplanation;

  /// No description provided for @adultAuthEmailOtpAction.
  ///
  /// In vi, this message translates to:
  /// **'Dùng mã gửi qua email'**
  String get adultAuthEmailOtpAction;

  /// No description provided for @adultAuthSwitchToRegister.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài khoản? Tạo tài khoản'**
  String get adultAuthSwitchToRegister;

  /// No description provided for @adultAuthSwitchToLogin.
  ///
  /// In vi, this message translates to:
  /// **'Đã có tài khoản? Đăng nhập'**
  String get adultAuthSwitchToLogin;

  /// No description provided for @adultAuthHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Tôi cần trợ giúp'**
  String get adultAuthHelpAction;

  /// No description provided for @adultAuthLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang chuẩn bị bước tiếp theo'**
  String get adultAuthLoadingTitle;

  /// No description provided for @adultAuthLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chờ trong giây lát.'**
  String get adultAuthLoadingMessage;

  /// No description provided for @adultAuthLoadingAction.
  ///
  /// In vi, this message translates to:
  /// **'Đang tiếp tục…'**
  String get adultAuthLoadingAction;

  /// No description provided for @adultAuthSuccessPasskeyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị đã sẵn sàng'**
  String get adultAuthSuccessPasskeyTitle;

  /// No description provided for @adultAuthSuccessPasskeyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể tiếp tục với hướng dẫn xác minh trên thiết bị.'**
  String get adultAuthSuccessPasskeyMessage;

  /// No description provided for @adultAuthSuccessEmailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra email của bạn'**
  String get adultAuthSuccessEmailTitle;

  /// No description provided for @adultAuthSuccessEmailMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nếu thông tin phù hợp, mã xác minh đã được gửi đến email bạn cung cấp.'**
  String get adultAuthSuccessEmailMessage;

  /// No description provided for @adultAuthUniformResponseNote.
  ///
  /// In vi, this message translates to:
  /// **'Vì sự an toàn của bạn, thông báo luôn giống nhau dù email đã được đăng ký hay chưa.'**
  String get adultAuthUniformResponseNote;

  /// No description provided for @adultAuthRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tiếp tục'**
  String get adultAuthRecoverableTitle;

  /// No description provided for @adultAuthRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối vừa bị gián đoạn. Email của bạn vẫn được giữ để thử lại.'**
  String get adultAuthRecoverableMessage;

  /// No description provided for @adultAuthRecoverableNote.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có yêu cầu nào được hoàn tất.'**
  String get adultAuthRecoverableNote;

  /// No description provided for @adultAuthBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạm thời chưa thể tiếp tục'**
  String get adultAuthBlockingTitle;

  /// No description provided for @adultAuthBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu đang bị giới hạn. Hãy quay lại sau hoặc chọn trợ giúp.'**
  String get adultAuthBlockingMessage;

  /// No description provided for @adultAuthBlockingNote.
  ///
  /// In vi, this message translates to:
  /// **'Không có thay đổi nào được thực hiện.'**
  String get adultAuthBlockingNote;

  /// No description provided for @adultAuthOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có kết nối mạng'**
  String get adultAuthOfflineTitle;

  /// No description provided for @adultAuthOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hãy kết nối mạng để tiếp tục đăng nhập hoặc tạo tài khoản.'**
  String get adultAuthOfflineMessage;

  /// No description provided for @adultAuthOfflineNote.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có yêu cầu nào được gửi.'**
  String get adultAuthOfflineNote;

  /// No description provided for @adultAuthRetryAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get adultAuthRetryAction;

  /// No description provided for @adultAuthBackToEntryAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get adultAuthBackToEntryAction;

  /// No description provided for @adultAuthHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Minh hoạ tài khoản người lớn được bảo vệ'**
  String get adultAuthHeroLabel;

  /// No description provided for @adultAuthSafeFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể dừng ở đây và quay lại sau.'**
  String get adultAuthSafeFootnote;

  /// No description provided for @adultAuthHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại màn trước hoặc dùng mã gửi qua email để tiếp tục.'**
  String get adultAuthHelpMessage;

  /// No description provided for @passkeyBackAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get passkeyBackAction;

  /// No description provided for @passkeyHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get passkeyHelpAction;

  /// No description provided for @passkeyHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể thử lại hoặc dùng mã gửi qua email để tiếp tục.'**
  String get passkeyHelpMessage;

  /// No description provided for @passkeyHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Minh hoạ xác minh bằng khóa truy cập trên thiết bị'**
  String get passkeyHeroLabel;

  /// No description provided for @passkeyGuideLabel.
  ///
  /// In vi, this message translates to:
  /// **'Các bước tiếp theo'**
  String get passkeyGuideLabel;

  /// No description provided for @passkeyDefaultOverline.
  ///
  /// In vi, this message translates to:
  /// **'XÁC MINH TRÊN THIẾT BỊ'**
  String get passkeyDefaultOverline;

  /// No description provided for @passkeyDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục bằng khóa truy cập'**
  String get passkeyDefaultTitle;

  /// No description provided for @passkeyDefaultMessage.
  ///
  /// In vi, this message translates to:
  /// **'Khóa truy cập (Passkey) cho phép thiết bị xác minh bạn mà không cần nhập mật khẩu. Bạn luôn có thể hủy.'**
  String get passkeyDefaultMessage;

  /// No description provided for @passkeyDefaultFirstStep.
  ///
  /// In vi, this message translates to:
  /// **'Chạm Tiếp tục'**
  String get passkeyDefaultFirstStep;

  /// No description provided for @passkeyDefaultFirstNote.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào được thực hiện.'**
  String get passkeyDefaultFirstNote;

  /// No description provided for @passkeyDefaultSecondStep.
  ///
  /// In vi, this message translates to:
  /// **'Làm theo hướng dẫn của thiết bị'**
  String get passkeyDefaultSecondStep;

  /// No description provided for @passkeyDefaultSecondNote.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị sẽ cho biết cách tiếp tục hoặc hủy.'**
  String get passkeyDefaultSecondNote;

  /// No description provided for @passkeyContinueAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục bằng khóa truy cập'**
  String get passkeyContinueAction;

  /// No description provided for @passkeyAlternativeAction.
  ///
  /// In vi, this message translates to:
  /// **'Dùng cách khác'**
  String get passkeyAlternativeAction;

  /// No description provided for @passkeyLoadingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG CHỜ THIẾT BỊ'**
  String get passkeyLoadingOverline;

  /// No description provided for @passkeyLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở hướng dẫn trên thiết bị'**
  String get passkeyLoadingTitle;

  /// No description provided for @passkeyLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng làm theo hướng dẫn đang hiển thị trên thiết bị.'**
  String get passkeyLoadingMessage;

  /// No description provided for @passkeyLoadingStatus.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị đang kiểm tra'**
  String get passkeyLoadingStatus;

  /// No description provided for @passkeyLoadingNote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể hủy ngay trên hướng dẫn của thiết bị.'**
  String get passkeyLoadingNote;

  /// No description provided for @passkeyLoadingAction.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ thiết bị…'**
  String get passkeyLoadingAction;

  /// No description provided for @passkeyCancelAction.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get passkeyCancelAction;

  /// No description provided for @passkeySuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ XÁC NHẬN'**
  String get passkeySuccessOverline;

  /// No description provided for @passkeySuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã xác minh xong'**
  String get passkeySuccessTitle;

  /// No description provided for @passkeySuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị đã xác nhận. Bạn có thể tiếp tục khi sẵn sàng.'**
  String get passkeySuccessMessage;

  /// No description provided for @passkeySuccessStatus.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tất trên thiết bị này'**
  String get passkeySuccessStatus;

  /// No description provided for @passkeySuccessNote.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng không hiển thị hoặc lưu thông tin dùng để xác minh.'**
  String get passkeySuccessNote;

  /// No description provided for @passkeySuccessAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get passkeySuccessAction;

  /// No description provided for @passkeyRecoverableOverline.
  ///
  /// In vi, this message translates to:
  /// **'CÓ THỂ THỬ LẠI'**
  String get passkeyRecoverableOverline;

  /// No description provided for @passkeyRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể xác minh'**
  String get passkeyRecoverableTitle;

  /// No description provided for @passkeyRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bước vừa rồi đã bị hủy hoặc gián đoạn. Bạn có thể thử lại.'**
  String get passkeyRecoverableMessage;

  /// No description provided for @passkeyRecoverableStatus.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào được thực hiện'**
  String get passkeyRecoverableStatus;

  /// No description provided for @passkeyRecoverableNote.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại hoặc chọn một cách khác để tiếp tục.'**
  String get passkeyRecoverableNote;

  /// No description provided for @passkeyRetryAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get passkeyRetryAction;

  /// No description provided for @passkeyBlockingOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHƯA THỂ TIẾP TỤC'**
  String get passkeyBlockingOverline;

  /// No description provided for @passkeyBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khóa truy cập chưa dùng được'**
  String get passkeyBlockingTitle;

  /// No description provided for @passkeyBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị này hiện chưa thể xác minh bằng khóa truy cập.'**
  String get passkeyBlockingMessage;

  /// No description provided for @passkeyBlockingStatus.
  ///
  /// In vi, this message translates to:
  /// **'Bước xác minh đã dừng an toàn'**
  String get passkeyBlockingStatus;

  /// No description provided for @passkeyBlockingNote.
  ///
  /// In vi, this message translates to:
  /// **'Không có thay đổi nào được thực hiện.'**
  String get passkeyBlockingNote;

  /// No description provided for @passkeyOfflineOverline.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG CÓ KẾT NỐI MẠNG'**
  String get passkeyOfflineOverline;

  /// No description provided for @passkeyOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần kết nối mạng'**
  String get passkeyOfflineTitle;

  /// No description provided for @passkeyOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hãy kết nối lại để bắt đầu xác minh.'**
  String get passkeyOfflineMessage;

  /// No description provided for @passkeyOfflineStatus.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có yêu cầu nào được gửi'**
  String get passkeyOfflineStatus;

  /// No description provided for @passkeyOfflineNote.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối lại hoặc quay lại để chọn bước khác.'**
  String get passkeyOfflineNote;

  /// No description provided for @passkeyReconnectAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử kết nối lại'**
  String get passkeyReconnectAction;

  /// No description provided for @passkeyPermissionOverline.
  ///
  /// In vi, this message translates to:
  /// **'TRƯỚC KHI TIẾP TỤC'**
  String get passkeyPermissionOverline;

  /// No description provided for @passkeyPermissionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị cần bạn xác nhận'**
  String get passkeyPermissionTitle;

  /// No description provided for @passkeyPermissionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ở bước tiếp theo, thiết bị sẽ cho bạn chọn tiếp tục hoặc hủy.'**
  String get passkeyPermissionMessage;

  /// No description provided for @passkeyPermissionFirstStep.
  ///
  /// In vi, this message translates to:
  /// **'Mở hướng dẫn của thiết bị'**
  String get passkeyPermissionFirstStep;

  /// No description provided for @passkeyPermissionFirstNote.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ bắt đầu khi bạn chọn tiếp tục.'**
  String get passkeyPermissionFirstNote;

  /// No description provided for @passkeyPermissionSecondStep.
  ///
  /// In vi, this message translates to:
  /// **'Bạn luôn có thể hủy'**
  String get passkeyPermissionSecondStep;

  /// No description provided for @passkeyPermissionSecondNote.
  ///
  /// In vi, this message translates to:
  /// **'Hủy sẽ không xác minh bạn.'**
  String get passkeyPermissionSecondNote;

  /// No description provided for @passkeyOpenAction.
  ///
  /// In vi, this message translates to:
  /// **'Mở bước xác minh'**
  String get passkeyOpenAction;

  /// No description provided for @passkeyLaterAction.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get passkeyLaterAction;

  /// No description provided for @passkeyDeniedOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ DỪNG AN TOÀN'**
  String get passkeyDeniedOverline;

  /// No description provided for @passkeyDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị chưa cho phép tiếp tục'**
  String get passkeyDeniedTitle;

  /// No description provided for @passkeyDeniedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bước xác minh đã bị từ chối hoặc đóng trước khi hoàn tất.'**
  String get passkeyDeniedMessage;

  /// No description provided for @passkeyDeniedStatus.
  ///
  /// In vi, this message translates to:
  /// **'Không có thay đổi nào được thực hiện'**
  String get passkeyDeniedStatus;

  /// No description provided for @passkeyDeniedNote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể thử lại hoặc dùng cách khác.'**
  String get passkeyDeniedNote;

  /// No description provided for @passkeyExpiredOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN ĐĂNG NHẬP LẠI'**
  String get passkeyExpiredOverline;

  /// No description provided for @passkeyExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần đăng nhập lại'**
  String get passkeyExpiredTitle;

  /// No description provided for @passkeyExpiredMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại để bắt đầu một lần xác minh mới.'**
  String get passkeyExpiredMessage;

  /// No description provided for @passkeyExpiredStatus.
  ///
  /// In vi, this message translates to:
  /// **'Bước cũ sẽ không tiếp tục'**
  String get passkeyExpiredStatus;

  /// No description provided for @passkeyExpiredNote.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác trước đó chưa được ghi nhận.'**
  String get passkeyExpiredNote;

  /// No description provided for @passkeySignInAgainAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại'**
  String get passkeySignInAgainAction;

  /// No description provided for @passkeyConfirmationOverline.
  ///
  /// In vi, this message translates to:
  /// **'KIỂM TRA TRƯỚC KHI MỞ'**
  String get passkeyConfirmationOverline;

  /// No description provided for @passkeyConfirmationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra trước khi tiếp tục'**
  String get passkeyConfirmationTitle;

  /// No description provided for @passkeyConfirmationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hãy chắc chắn đây là thiết bị bạn muốn dùng để xác minh.'**
  String get passkeyConfirmationMessage;

  /// No description provided for @passkeyConfirmationFirstStep.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục trên thiết bị này'**
  String get passkeyConfirmationFirstStep;

  /// No description provided for @passkeyConfirmationFirstNote.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị sẽ hiển thị hướng dẫn tiếp theo.'**
  String get passkeyConfirmationFirstNote;

  /// No description provided for @passkeyConfirmationSecondStep.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu thay đổi'**
  String get passkeyConfirmationSecondStep;

  /// No description provided for @passkeyConfirmationSecondNote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn vẫn có thể quay lại trước khi hoàn tất.'**
  String get passkeyConfirmationSecondNote;

  /// No description provided for @passkeyConfirmAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận và tiếp tục'**
  String get passkeyConfirmAction;

  /// No description provided for @passkeyReducedMotionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Khóa truy cập (Passkey) cho phép thiết bị xác minh bạn; các chuyển động không cần thiết đã được giảm.'**
  String get passkeyReducedMotionMessage;

  /// No description provided for @passkeyLargeTextMessage.
  ///
  /// In vi, this message translates to:
  /// **'Khóa truy cập (Passkey) cho phép thiết bị xác minh bạn. Bạn có thể hủy và quay lại.'**
  String get passkeyLargeTextMessage;

  /// No description provided for @emailCodeBackAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get emailCodeBackAction;

  /// No description provided for @emailCodeHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get emailCodeHelpAction;

  /// No description provided for @emailCodeHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể nhập mã trong email, yêu cầu mã mới khi được phép hoặc quay lại đổi email.'**
  String get emailCodeHelpMessage;

  /// No description provided for @emailCodeHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Minh hoạ mã xác minh được gửi qua email'**
  String get emailCodeHeroLabel;

  /// No description provided for @emailCodeDefaultOverline.
  ///
  /// In vi, this message translates to:
  /// **'XÁC MINH EMAIL'**
  String get emailCodeDefaultOverline;

  /// No description provided for @emailCodeDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã trong email'**
  String get emailCodeDefaultTitle;

  /// No description provided for @emailCodeDefaultMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mã xác minh đã được gửi tới'**
  String get emailCodeDefaultMessage;

  /// No description provided for @emailCodeLargeTextMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mã xác minh đã được gửi tới email bên dưới. Nội dung có thể cuộn và không bị cắt.'**
  String get emailCodeLargeTextMessage;

  /// No description provided for @emailCodeChangeEmailAction.
  ///
  /// In vi, this message translates to:
  /// **'Đổi email'**
  String get emailCodeChangeEmailAction;

  /// No description provided for @emailCodeFieldLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã xác minh'**
  String get emailCodeFieldLabel;

  /// No description provided for @emailCodeFieldHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã xác minh'**
  String get emailCodeFieldHint;

  /// No description provided for @emailCodeFieldHelper.
  ///
  /// In vi, this message translates to:
  /// **'Mã chỉ dùng một lần.'**
  String get emailCodeFieldHelper;

  /// No description provided for @emailCodeReducedMotionHelper.
  ///
  /// In vi, this message translates to:
  /// **'Các chuyển động không cần thiết đã được giảm; nội dung và thao tác vẫn giữ nguyên.'**
  String get emailCodeReducedMotionHelper;

  /// No description provided for @emailCodeRequiredError.
  ///
  /// In vi, this message translates to:
  /// **'Hãy nhập mã xác minh trong email.'**
  String get emailCodeRequiredError;

  /// No description provided for @emailCodeDigitsError.
  ///
  /// In vi, this message translates to:
  /// **'Mã xác minh chỉ gồm chữ số.'**
  String get emailCodeDigitsError;

  /// No description provided for @emailCodeVerifyAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh'**
  String get emailCodeVerifyAction;

  /// No description provided for @emailCodeVerifyAgainAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh lại'**
  String get emailCodeVerifyAgainAction;

  /// No description provided for @emailCodeResendPrompt.
  ///
  /// In vi, this message translates to:
  /// **'Chưa nhận được mã?'**
  String get emailCodeResendPrompt;

  /// No description provided for @emailCodeResendWait.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại sau {time}'**
  String emailCodeResendWait(String time);

  /// No description provided for @emailCodeResendAction.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại mã'**
  String get emailCodeResendAction;

  /// No description provided for @emailCodeLoadingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG XỬ LÝ'**
  String get emailCodeLoadingOverline;

  /// No description provided for @emailCodeLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang xác minh mã'**
  String get emailCodeLoadingTitle;

  /// No description provided for @emailCodeLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chờ trong khi yêu cầu được kiểm tra.'**
  String get emailCodeLoadingMessage;

  /// No description provided for @emailCodeLoadingStatus.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu đang được xác minh'**
  String get emailCodeLoadingStatus;

  /// No description provided for @emailCodeLoadingNote.
  ///
  /// In vi, this message translates to:
  /// **'Không đóng ứng dụng trong lúc xử lý.'**
  String get emailCodeLoadingNote;

  /// No description provided for @emailCodeLoadingAction.
  ///
  /// In vi, this message translates to:
  /// **'Đang xác minh…'**
  String get emailCodeLoadingAction;

  /// No description provided for @emailCodeCancelAction.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get emailCodeCancelAction;

  /// No description provided for @emailCodeSuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ HOÀN TẤT'**
  String get emailCodeSuccessOverline;

  /// No description provided for @emailCodeSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Email đã được xác minh'**
  String get emailCodeSuccessTitle;

  /// No description provided for @emailCodeSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mã đã được xác nhận. Bạn có thể tiếp tục khi sẵn sàng.'**
  String get emailCodeSuccessMessage;

  /// No description provided for @emailCodeSuccessStatus.
  ///
  /// In vi, this message translates to:
  /// **'Bước xác minh đã hoàn tất'**
  String get emailCodeSuccessStatus;

  /// No description provided for @emailCodeSuccessNote.
  ///
  /// In vi, this message translates to:
  /// **'Mã cũ không thể được dùng lại.'**
  String get emailCodeSuccessNote;

  /// No description provided for @emailCodeContinueAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get emailCodeContinueAction;

  /// No description provided for @emailCodeRecoverableOverline.
  ///
  /// In vi, this message translates to:
  /// **'CÓ THỂ THỬ LẠI'**
  String get emailCodeRecoverableOverline;

  /// No description provided for @emailCodeRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mã chưa hợp lệ'**
  String get emailCodeRecoverableTitle;

  /// No description provided for @emailCodeRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mã có thể chưa đúng hoặc không còn hiệu lực. Hãy thử lại.'**
  String get emailCodeRecoverableMessage;

  /// No description provided for @emailCodeRecoverableNote.
  ///
  /// In vi, this message translates to:
  /// **'Lần thử này chưa đăng nhập bạn vào ứng dụng.'**
  String get emailCodeRecoverableNote;

  /// No description provided for @emailCodeNeedNewPrompt.
  ///
  /// In vi, this message translates to:
  /// **'Cần một mã mới?'**
  String get emailCodeNeedNewPrompt;

  /// No description provided for @emailCodeBlockingOverline.
  ///
  /// In vi, this message translates to:
  /// **'TẠM DỪNG XÁC MINH'**
  String get emailCodeBlockingOverline;

  /// No description provided for @emailCodeBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạm thời chưa thể tiếp tục'**
  String get emailCodeBlockingTitle;

  /// No description provided for @emailCodeBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã thử quá nhiều lần hoặc dịch vụ đang tạm gián đoạn. Hãy quay lại sau hoặc chọn trợ giúp.'**
  String get emailCodeBlockingMessage;

  /// No description provided for @emailCodeBlockingStatus.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa được đăng nhập'**
  String get emailCodeBlockingStatus;

  /// No description provided for @emailCodeBlockingNote.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chờ trước khi yêu cầu mã mới.'**
  String get emailCodeBlockingNote;

  /// No description provided for @emailCodeBackActionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get emailCodeBackActionLabel;

  /// No description provided for @emailCodeNeedHelpPrompt.
  ///
  /// In vi, this message translates to:
  /// **'Cần thêm trợ giúp?'**
  String get emailCodeNeedHelpPrompt;

  /// No description provided for @emailCodeNeedHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Tôi cần trợ giúp'**
  String get emailCodeNeedHelpAction;

  /// No description provided for @emailCodeOfflineOverline.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG CÓ KẾT NỐI MẠNG'**
  String get emailCodeOfflineOverline;

  /// No description provided for @emailCodeOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần kết nối mạng'**
  String get emailCodeOfflineTitle;

  /// No description provided for @emailCodeOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối lại để gửi mã xác minh và tiếp tục.'**
  String get emailCodeOfflineMessage;

  /// No description provided for @emailCodeOfflineStatus.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có yêu cầu nào được gửi'**
  String get emailCodeOfflineStatus;

  /// No description provided for @emailCodeOfflineNote.
  ///
  /// In vi, this message translates to:
  /// **'Mã chưa được xác minh trên thiết bị này.'**
  String get emailCodeOfflineNote;

  /// No description provided for @emailCodeReconnectAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử kết nối lại'**
  String get emailCodeReconnectAction;

  /// No description provided for @emailCodeUnsentPrompt.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi yêu cầu.'**
  String get emailCodeUnsentPrompt;

  /// No description provided for @accountRecoveryBackAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại đăng nhập'**
  String get accountRecoveryBackAction;

  /// No description provided for @accountRecoveryHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get accountRecoveryHelpAction;

  /// No description provided for @accountRecoveryHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại đăng nhập hoặc dừng tại đây. Không có thay đổi nào được thực hiện khi bạn chưa hoàn tất xác minh.'**
  String get accountRecoveryHelpMessage;

  /// No description provided for @accountRecoveryDefaultOverline.
  ///
  /// In vi, this message translates to:
  /// **'LẤY LẠI QUYỀN TRUY CẬP'**
  String get accountRecoveryDefaultOverline;

  /// No description provided for @accountRecoveryDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cùng tìm cách để bạn quay lại'**
  String get accountRecoveryDefaultTitle;

  /// No description provided for @accountRecoveryDefaultMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi sẽ kiểm tra thông tin và hướng dẫn từng bước. Chưa có thay đổi nào khi bạn mới bắt đầu.'**
  String get accountRecoveryDefaultMessage;

  /// No description provided for @accountRecoveryDefaultAssuranceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Điều cần biết trước khi bắt đầu'**
  String get accountRecoveryDefaultAssuranceLabel;

  /// No description provided for @accountRecoveryDefaultAssuranceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn luôn kiểm soát'**
  String get accountRecoveryDefaultAssuranceTitle;

  /// No description provided for @accountRecoveryDefaultAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn sẽ biết điều cần làm ở mỗi bước và có thể dừng bất cứ lúc nào.'**
  String get accountRecoveryDefaultAssuranceMessage;

  /// No description provided for @accountRecoveryStartAction.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get accountRecoveryStartAction;

  /// No description provided for @accountRecoveryBackToLoginAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại đăng nhập'**
  String get accountRecoveryBackToLoginAction;

  /// No description provided for @accountRecoveryDefaultFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu ở đây chưa làm thay đổi thông tin tài khoản.'**
  String get accountRecoveryDefaultFootnote;

  /// No description provided for @accountRecoveryDefaultHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đường dẫn an toàn để quay lại tài khoản'**
  String get accountRecoveryDefaultHeroLabel;

  /// No description provided for @accountRecoveryLoadingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG CHUẨN BỊ'**
  String get accountRecoveryLoadingOverline;

  /// No description provided for @accountRecoveryLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang chuẩn bị bước tiếp theo'**
  String get accountRecoveryLoadingTitle;

  /// No description provided for @accountRecoveryLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chờ trong giây lát. Thông tin tài khoản của bạn chưa thay đổi.'**
  String get accountRecoveryLoadingMessage;

  /// No description provided for @accountRecoveryLoadingAssuranceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin trong lúc chờ'**
  String get accountRecoveryLoadingAssuranceLabel;

  /// No description provided for @accountRecoveryLoadingAssuranceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi'**
  String get accountRecoveryLoadingAssuranceTitle;

  /// No description provided for @accountRecoveryLoadingAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại đăng nhập nếu không muốn tiếp tục chờ.'**
  String get accountRecoveryLoadingAssuranceMessage;

  /// No description provided for @accountRecoveryLoadingAction.
  ///
  /// In vi, this message translates to:
  /// **'Đang chuẩn bị…'**
  String get accountRecoveryLoadingAction;

  /// No description provided for @accountRecoveryLoadingFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn vẫn có thể rời màn hình trong lúc chờ.'**
  String get accountRecoveryLoadingFootnote;

  /// No description provided for @accountRecoveryLoadingHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đang chuẩn bị đường dẫn để quay lại tài khoản'**
  String get accountRecoveryLoadingHeroLabel;

  /// No description provided for @accountRecoverySuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ HOÀN TẤT'**
  String get accountRecoverySuccessOverline;

  /// No description provided for @accountRecoverySuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã có thể quay lại'**
  String get accountRecoverySuccessTitle;

  /// No description provided for @accountRecoverySuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bước xác minh đã hoàn tất. Bạn có thể tiếp tục vào ứng dụng khi sẵn sàng.'**
  String get accountRecoverySuccessMessage;

  /// No description provided for @accountRecoverySuccessAssuranceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả vừa hoàn tất'**
  String get accountRecoverySuccessAssuranceLabel;

  /// No description provided for @accountRecoverySuccessAssuranceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền truy cập đã sẵn sàng'**
  String get accountRecoverySuccessAssuranceTitle;

  /// No description provided for @accountRecoverySuccessAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nếu bạn không nhận ra thay đổi này, hãy chọn Trợ giúp trước khi tiếp tục.'**
  String get accountRecoverySuccessAssuranceMessage;

  /// No description provided for @accountRecoveryContinueAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get accountRecoveryContinueAction;

  /// No description provided for @accountRecoverySuccessFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn luôn có thể dừng tại đây và kiểm tra lại.'**
  String get accountRecoverySuccessFootnote;

  /// No description provided for @accountRecoverySuccessHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đường dẫn quay lại tài khoản đã sẵn sàng'**
  String get accountRecoverySuccessHeroLabel;

  /// No description provided for @accountRecoveryConfirmationOverline.
  ///
  /// In vi, this message translates to:
  /// **'KIỂM TRA TRƯỚC KHI TIẾP TỤC'**
  String get accountRecoveryConfirmationOverline;

  /// No description provided for @accountRecoveryConfirmationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn muốn tiếp tục tìm cách quay lại?'**
  String get accountRecoveryConfirmationTitle;

  /// No description provided for @accountRecoveryConfirmationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bước tiếp theo sẽ hướng dẫn bạn xác minh thông tin. Tài khoản chưa thay đổi ở thời điểm này.'**
  String get accountRecoveryConfirmationMessage;

  /// No description provided for @accountRecoveryConfirmationAssuranceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trước khi bạn quyết định'**
  String get accountRecoveryConfirmationAssuranceLabel;

  /// No description provided for @accountRecoveryConfirmationAssuranceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn vẫn có thể quay lại'**
  String get accountRecoveryConfirmationAssuranceTitle;

  /// No description provided for @accountRecoveryConfirmationAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ tiếp tục khi bạn nhận ra yêu cầu này.'**
  String get accountRecoveryConfirmationAssuranceMessage;

  /// No description provided for @accountRecoveryConfirmAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get accountRecoveryConfirmAction;

  /// No description provided for @accountRecoveryConfirmationFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào khi bạn chưa hoàn tất xác minh.'**
  String get accountRecoveryConfirmationFootnote;

  /// No description provided for @accountRecoveryConfirmationHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đường dẫn quay lại đang chờ bạn xác nhận'**
  String get accountRecoveryConfirmationHeroLabel;

  /// No description provided for @accountRecoveryRecoverableOverline.
  ///
  /// In vi, this message translates to:
  /// **'CÓ THỂ THỬ LẠI'**
  String get accountRecoveryRecoverableOverline;

  /// No description provided for @accountRecoveryRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể kiểm tra xong'**
  String get accountRecoveryRecoverableTitle;

  /// No description provided for @accountRecoveryRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bước vừa rồi bị gián đoạn. Bạn có thể thử lại khi sẵn sàng.'**
  String get accountRecoveryRecoverableMessage;

  /// No description provided for @accountRecoveryRecoverableAssuranceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả lần thử vừa rồi'**
  String get accountRecoveryRecoverableAssuranceLabel;

  /// No description provided for @accountRecoveryRecoverableAssuranceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi'**
  String get accountRecoveryRecoverableAssuranceTitle;

  /// No description provided for @accountRecoveryRecoverableAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Lần thử vừa rồi chưa làm thay đổi thông tin tài khoản.'**
  String get accountRecoveryRecoverableAssuranceMessage;

  /// No description provided for @accountRecoveryRetryAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get accountRecoveryRetryAction;

  /// No description provided for @accountRecoveryRecoverableFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể dừng và quay lại sau.'**
  String get accountRecoveryRecoverableFootnote;

  /// No description provided for @accountRecoveryRecoverableHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đường dẫn quay lại đang chờ thử lại'**
  String get accountRecoveryRecoverableHeroLabel;

  /// No description provided for @accountRecoveryBlockingOverline.
  ///
  /// In vi, this message translates to:
  /// **'TẠM DỪNG AN TOÀN'**
  String get accountRecoveryBlockingOverline;

  /// No description provided for @accountRecoveryBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạm thời chưa thể tiếp tục'**
  String get accountRecoveryBlockingTitle;

  /// No description provided for @accountRecoveryBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Để bảo vệ thông tin, bước này đã dừng. Không có thay đổi nào được thực hiện.'**
  String get accountRecoveryBlockingMessage;

  /// No description provided for @accountRecoveryBlockingAssuranceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Điều bạn có thể làm tiếp'**
  String get accountRecoveryBlockingAssuranceLabel;

  /// No description provided for @accountRecoveryBlockingAssuranceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể rời màn hình'**
  String get accountRecoveryBlockingAssuranceTitle;

  /// No description provided for @accountRecoveryBlockingAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại đăng nhập hoặc chọn Trợ giúp nếu bạn cần hỗ trợ.'**
  String get accountRecoveryBlockingAssuranceMessage;

  /// No description provided for @accountRecoveryBlockingFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại khi sẵn sàng.'**
  String get accountRecoveryBlockingFootnote;

  /// No description provided for @accountRecoveryBlockingHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đường dẫn quay lại đã dừng an toàn'**
  String get accountRecoveryBlockingHeroLabel;

  /// No description provided for @accountRecoveryOfflineOverline.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG CÓ KẾT NỐI MẠNG'**
  String get accountRecoveryOfflineOverline;

  /// No description provided for @accountRecoveryOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần kết nối mạng để tiếp tục'**
  String get accountRecoveryOfflineTitle;

  /// No description provided for @accountRecoveryOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hãy kết nối lại rồi thử tiếp. Chưa có yêu cầu nào được gửi từ màn hình này.'**
  String get accountRecoveryOfflineMessage;

  /// No description provided for @accountRecoveryOfflineAssuranceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin khi mất kết nối'**
  String get accountRecoveryOfflineAssuranceLabel;

  /// No description provided for @accountRecoveryOfflineAssuranceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản vẫn được giữ nguyên'**
  String get accountRecoveryOfflineAssuranceTitle;

  /// No description provided for @accountRecoveryOfflineAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối lại hoặc quay lại đăng nhập; bạn không cần thao tác liên tục.'**
  String get accountRecoveryOfflineAssuranceMessage;

  /// No description provided for @accountRecoveryReconnectAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử kết nối lại'**
  String get accountRecoveryReconnectAction;

  /// No description provided for @accountRecoveryOfflineFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại sau khi thiết bị có mạng.'**
  String get accountRecoveryOfflineFootnote;

  /// No description provided for @accountRecoveryOfflineHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đường dẫn quay lại đang chờ kết nối mạng'**
  String get accountRecoveryOfflineHeroLabel;

  /// No description provided for @accountRecoveryReadOnlyOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHỈ XEM HƯỚNG DẪN'**
  String get accountRecoveryReadOnlyOverline;

  /// No description provided for @accountRecoveryReadOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hiện bạn chưa thể bắt đầu'**
  String get accountRecoveryReadOnlyTitle;

  /// No description provided for @accountRecoveryReadOnlyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể xem hướng dẫn, nhưng chưa thể thay đổi thông tin từ màn hình này.'**
  String get accountRecoveryReadOnlyMessage;

  /// No description provided for @accountRecoveryReadOnlyAssuranceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Phạm vi có thể thực hiện'**
  String get accountRecoveryReadOnlyAssuranceLabel;

  /// No description provided for @accountRecoveryReadOnlyAssuranceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin vẫn được giữ nguyên'**
  String get accountRecoveryReadOnlyAssuranceTitle;

  /// No description provided for @accountRecoveryReadOnlyAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không có thao tác thay đổi nào đang được thực hiện.'**
  String get accountRecoveryReadOnlyAssuranceMessage;

  /// No description provided for @accountRecoveryReadOnlyFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp có thể hướng dẫn bước an toàn tiếp theo.'**
  String get accountRecoveryReadOnlyFootnote;

  /// No description provided for @accountRecoveryReadOnlyHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đường dẫn quay lại hiện chỉ có thể xem'**
  String get accountRecoveryReadOnlyHeroLabel;

  /// No description provided for @accountRecoveryReducedMotionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi sẽ hướng dẫn từng bước với các chuyển động không cần thiết đã được giảm.'**
  String get accountRecoveryReducedMotionMessage;

  /// No description provided for @accountRecoveryReducedMotionAssuranceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung và hành động vẫn giữ nguyên'**
  String get accountRecoveryReducedMotionAssuranceTitle;

  /// No description provided for @accountRecoveryReducedMotionAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể dừng hoặc quay lại bất cứ lúc nào.'**
  String get accountRecoveryReducedMotionAssuranceMessage;

  /// No description provided for @accountRecoveryReducedMotionHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đường dẫn tĩnh để quay lại tài khoản'**
  String get accountRecoveryReducedMotionHeroLabel;

  /// No description provided for @accountRecoveryLargeTextMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi sẽ kiểm tra thông tin và hướng dẫn từng bước.'**
  String get accountRecoveryLargeTextMessage;

  /// No description provided for @accountRecoveryLargeTextAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể dừng hoặc quay lại bất cứ lúc nào.'**
  String get accountRecoveryLargeTextAssuranceMessage;

  /// No description provided for @accountRecoveryLargeTextFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào khi bạn mới bắt đầu.'**
  String get accountRecoveryLargeTextFootnote;

  /// No description provided for @recentAuthBackAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get recentAuthBackAction;

  /// No description provided for @recentAuthHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get recentAuthHelpAction;

  /// No description provided for @recentAuthHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại mà không thay đổi gì, hoặc dùng mã gửi qua email nếu khóa truy cập chưa dùng được.'**
  String get recentAuthHelpMessage;

  /// No description provided for @recentAuthDefaultOverline.
  ///
  /// In vi, this message translates to:
  /// **'BẢO VỆ THAO TÁC CỦA BẠN'**
  String get recentAuthDefaultOverline;

  /// No description provided for @recentAuthDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh lại để tiếp tục'**
  String get recentAuthDefaultTitle;

  /// No description provided for @recentAuthDefaultMessage.
  ///
  /// In vi, this message translates to:
  /// **'Để {action}, hãy xác minh đây là bạn.'**
  String recentAuthDefaultMessage(String action);

  /// No description provided for @recentAuthDefaultStatusTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào'**
  String get recentAuthDefaultStatusTitle;

  /// No description provided for @recentAuthDefaultStatusMessage.
  ///
  /// In vi, this message translates to:
  /// **'Khóa truy cập (Passkey) cho phép thiết bị xác minh bạn mà không cần nhập mật khẩu.'**
  String get recentAuthDefaultStatusMessage;

  /// No description provided for @recentAuthPasskeyAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh bằng khóa truy cập'**
  String get recentAuthPasskeyAction;

  /// No description provided for @recentAuthEmailAction.
  ///
  /// In vi, this message translates to:
  /// **'Dùng mã gửi qua email'**
  String get recentAuthEmailAction;

  /// No description provided for @recentAuthDefaultFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại; thao tác đang chờ chưa được thực hiện.'**
  String get recentAuthDefaultFootnote;

  /// No description provided for @recentAuthDefaultHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng bảo vệ bước xác minh lại'**
  String get recentAuthDefaultHeroLabel;

  /// No description provided for @recentAuthLoadingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG XÁC MINH'**
  String get recentAuthLoadingOverline;

  /// No description provided for @recentAuthLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra an toàn'**
  String get recentAuthLoadingTitle;

  /// No description provided for @recentAuthLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng làm theo hướng dẫn trên thiết bị hoặc chờ yêu cầu hoàn tất.'**
  String get recentAuthLoadingMessage;

  /// No description provided for @recentAuthLoadingStatusTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác vẫn đang chờ'**
  String get recentAuthLoadingStatusTitle;

  /// No description provided for @recentAuthLoadingStatusMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng chỉ tiếp tục sau khi việc xác minh thành công.'**
  String get recentAuthLoadingStatusMessage;

  /// No description provided for @recentAuthLoadingAction.
  ///
  /// In vi, this message translates to:
  /// **'Đang xác minh…'**
  String get recentAuthLoadingAction;

  /// No description provided for @recentAuthLoadingFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Đóng hướng dẫn trên thiết bị sẽ không thực hiện thao tác đang chờ.'**
  String get recentAuthLoadingFootnote;

  /// No description provided for @recentAuthLoadingHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng bước xác minh đang được kiểm tra'**
  String get recentAuthLoadingHeroLabel;

  /// No description provided for @recentAuthSuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ XÁC MINH'**
  String get recentAuthSuccessOverline;

  /// No description provided for @recentAuthSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã xác minh xong'**
  String get recentAuthSuccessTitle;

  /// No description provided for @recentAuthSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại để {action}.'**
  String recentAuthSuccessMessage(String action);

  /// No description provided for @recentAuthSuccessStatusTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ bước xác minh đã hoàn tất'**
  String get recentAuthSuccessStatusTitle;

  /// No description provided for @recentAuthSuccessStatusMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác đang chờ chưa được thực hiện cho đến khi bạn tiếp tục ở bước tiếp theo.'**
  String get recentAuthSuccessStatusMessage;

  /// No description provided for @recentAuthContinueAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get recentAuthContinueAction;

  /// No description provided for @recentAuthSuccessFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả này chỉ dùng cho đúng thao tác vừa yêu cầu và trong thời gian giới hạn.'**
  String get recentAuthSuccessFootnote;

  /// No description provided for @recentAuthSuccessHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng xác minh lại đã hoàn tất'**
  String get recentAuthSuccessHeroLabel;

  /// No description provided for @recentAuthEmailOverline.
  ///
  /// In vi, this message translates to:
  /// **'MÃ GỬI QUA EMAIL'**
  String get recentAuthEmailOverline;

  /// No description provided for @recentAuthEmailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã xác minh'**
  String get recentAuthEmailTitle;

  /// No description provided for @recentAuthEmailMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã được gửi đến email dùng cho tài khoản này.'**
  String get recentAuthEmailMessage;

  /// No description provided for @recentAuthEmailStatusTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mã chỉ dùng một lần'**
  String get recentAuthEmailStatusTitle;

  /// No description provided for @recentAuthEmailStatusMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không chia sẻ mã với người khác. Ứng dụng không hiển thị hoặc lưu mã sau khi kiểm tra.'**
  String get recentAuthEmailStatusMessage;

  /// No description provided for @recentAuthVerifyCodeAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh mã'**
  String get recentAuthVerifyCodeAction;

  /// No description provided for @recentAuthPasskeyAlternativeAction.
  ///
  /// In vi, this message translates to:
  /// **'Dùng khóa truy cập'**
  String get recentAuthPasskeyAlternativeAction;

  /// No description provided for @recentAuthEmailFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Nếu chưa nhận được mã, bạn có thể quay lại và thử lại sau.'**
  String get recentAuthEmailFootnote;

  /// No description provided for @recentAuthEmailHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng mã xác minh gửi qua email'**
  String get recentAuthEmailHeroLabel;

  /// No description provided for @recentAuthCodeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã xác minh'**
  String get recentAuthCodeLabel;

  /// No description provided for @recentAuthCodeHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã trong email'**
  String get recentAuthCodeHint;

  /// No description provided for @recentAuthCodeHelper.
  ///
  /// In vi, this message translates to:
  /// **'Mã chỉ gồm chữ số và chỉ dùng một lần.'**
  String get recentAuthCodeHelper;

  /// No description provided for @recentAuthCodeRequired.
  ///
  /// In vi, this message translates to:
  /// **'Hãy nhập mã xác minh trong email.'**
  String get recentAuthCodeRequired;

  /// No description provided for @recentAuthCodeDigitsOnly.
  ///
  /// In vi, this message translates to:
  /// **'Mã xác minh chỉ gồm chữ số.'**
  String get recentAuthCodeDigitsOnly;

  /// No description provided for @recentAuthConfirmationOverline.
  ///
  /// In vi, this message translates to:
  /// **'KIỂM TRA TRƯỚC KHI TIẾP TỤC'**
  String get recentAuthConfirmationOverline;

  /// No description provided for @recentAuthConfirmationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn sắp xác minh lại'**
  String get recentAuthConfirmationTitle;

  /// No description provided for @recentAuthConfirmationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh để quay lại và {action}.'**
  String recentAuthConfirmationMessage(String action);

  /// No description provided for @recentAuthConfirmationStatusTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn vẫn kiểm soát bước tiếp theo'**
  String get recentAuthConfirmationStatusTitle;

  /// No description provided for @recentAuthConfirmationStatusMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh không tự thực hiện thao tác đang chờ.'**
  String get recentAuthConfirmationStatusMessage;

  /// No description provided for @recentAuthConfirmationFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể dừng hoặc quay lại bất cứ lúc nào.'**
  String get recentAuthConfirmationFootnote;

  /// No description provided for @recentAuthConfirmationHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng kiểm tra trước khi xác minh lại'**
  String get recentAuthConfirmationHeroLabel;

  /// No description provided for @recentAuthRecoverableOverline.
  ///
  /// In vi, this message translates to:
  /// **'CÓ THỂ THỬ LẠI'**
  String get recentAuthRecoverableOverline;

  /// No description provided for @recentAuthRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể xác minh'**
  String get recentAuthRecoverableTitle;

  /// No description provided for @recentAuthRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bước vừa rồi bị hủy hoặc gián đoạn. Bạn có thể thử lại.'**
  String get recentAuthRecoverableMessage;

  /// No description provided for @recentAuthRecoverableStatusTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào'**
  String get recentAuthRecoverableStatusTitle;

  /// No description provided for @recentAuthRecoverableStatusMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại bằng khóa truy cập hoặc chọn mã gửi qua email.'**
  String get recentAuthRecoverableStatusMessage;

  /// No description provided for @recentAuthRetryAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get recentAuthRetryAction;

  /// No description provided for @recentAuthRecoverableFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác đang chờ vẫn chưa được thực hiện.'**
  String get recentAuthRecoverableFootnote;

  /// No description provided for @recentAuthRecoverableHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng bước xác minh có thể thử lại'**
  String get recentAuthRecoverableHeroLabel;

  /// No description provided for @recentAuthBlockingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ DỪNG AN TOÀN'**
  String get recentAuthBlockingOverline;

  /// No description provided for @recentAuthBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạm thời chưa thể xác minh'**
  String get recentAuthBlockingTitle;

  /// No description provided for @recentAuthBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bước xác minh hiện chưa dùng được. Bạn có thể quay lại hoặc chọn Trợ giúp.'**
  String get recentAuthBlockingMessage;

  /// No description provided for @recentAuthBlockingStatusTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có thay đổi nào được thực hiện'**
  String get recentAuthBlockingStatusTitle;

  /// No description provided for @recentAuthBlockingStatusMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng đã dừng trước khi thao tác đang chờ bắt đầu.'**
  String get recentAuthBlockingStatusMessage;

  /// No description provided for @recentAuthBlockingFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại khi sẵn sàng.'**
  String get recentAuthBlockingFootnote;

  /// No description provided for @recentAuthBlockingHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng bước xác minh đã dừng an toàn'**
  String get recentAuthBlockingHeroLabel;

  /// No description provided for @recentAuthOfflineOverline.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG CÓ KẾT NỐI MẠNG'**
  String get recentAuthOfflineOverline;

  /// No description provided for @recentAuthOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần kết nối mạng để xác minh'**
  String get recentAuthOfflineTitle;

  /// No description provided for @recentAuthOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hãy kết nối lại rồi thử tiếp. Thao tác đang chờ chưa được thực hiện.'**
  String get recentAuthOfflineMessage;

  /// No description provided for @recentAuthOfflineStatusTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi yêu cầu mới'**
  String get recentAuthOfflineStatusTitle;

  /// No description provided for @recentAuthOfflineStatusMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng sẽ không coi việc xác minh là hoàn tất khi chưa có kết nối.'**
  String get recentAuthOfflineStatusMessage;

  /// No description provided for @recentAuthReconnectAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử kết nối lại'**
  String get recentAuthReconnectAction;

  /// No description provided for @recentAuthOfflineFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại và tiếp tục sau khi thiết bị có mạng.'**
  String get recentAuthOfflineFootnote;

  /// No description provided for @recentAuthOfflineHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng bước xác minh đang chờ kết nối mạng'**
  String get recentAuthOfflineHeroLabel;

  /// No description provided for @recentAuthPermissionOverline.
  ///
  /// In vi, this message translates to:
  /// **'TRƯỚC KHI MỞ HƯỚNG DẪN'**
  String get recentAuthPermissionOverline;

  /// No description provided for @recentAuthPermissionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị cần bạn xác nhận'**
  String get recentAuthPermissionTitle;

  /// No description provided for @recentAuthPermissionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị sẽ cho bạn chọn cách xác minh hoặc hủy.'**
  String get recentAuthPermissionMessage;

  /// No description provided for @recentAuthPermissionStatusTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ bắt đầu khi bạn đồng ý'**
  String get recentAuthPermissionStatusTitle;

  /// No description provided for @recentAuthPermissionStatusMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể dùng mã gửi qua email nếu không muốn mở hướng dẫn của thiết bị.'**
  String get recentAuthPermissionStatusMessage;

  /// No description provided for @recentAuthPermissionFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Hủy sẽ không thực hiện thao tác đang chờ.'**
  String get recentAuthPermissionFootnote;

  /// No description provided for @recentAuthPermissionHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng thiết bị đang chờ bạn xác nhận'**
  String get recentAuthPermissionHeroLabel;

  /// No description provided for @recentAuthDeniedOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ DỪNG AN TOÀN'**
  String get recentAuthDeniedOverline;

  /// No description provided for @recentAuthDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị chưa cho phép tiếp tục'**
  String get recentAuthDeniedTitle;

  /// No description provided for @recentAuthDeniedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn xác minh đã bị từ chối hoặc đóng trước khi hoàn tất.'**
  String get recentAuthDeniedMessage;

  /// No description provided for @recentAuthDeniedStatusTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào'**
  String get recentAuthDeniedStatusTitle;

  /// No description provided for @recentAuthDeniedStatusMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể thử lại hoặc dùng mã gửi qua email.'**
  String get recentAuthDeniedStatusMessage;

  /// No description provided for @recentAuthDeniedFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác đang chờ vẫn chưa được thực hiện.'**
  String get recentAuthDeniedFootnote;

  /// No description provided for @recentAuthDeniedHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng thiết bị chưa cho phép xác minh'**
  String get recentAuthDeniedHeroLabel;

  /// No description provided for @recentAuthExpiredOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN ĐĂNG NHẬP LẠI'**
  String get recentAuthExpiredOverline;

  /// No description provided for @recentAuthExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lần đăng nhập đã hết hiệu lực'**
  String get recentAuthExpiredTitle;

  /// No description provided for @recentAuthExpiredMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại để bắt đầu một lần xác minh mới.'**
  String get recentAuthExpiredMessage;

  /// No description provided for @recentAuthExpiredStatusTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bước cũ sẽ không tiếp tục'**
  String get recentAuthExpiredStatusTitle;

  /// No description provided for @recentAuthExpiredStatusMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác đang chờ chưa được thực hiện.'**
  String get recentAuthExpiredStatusMessage;

  /// No description provided for @recentAuthSignInAgainAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại'**
  String get recentAuthSignInAgainAction;

  /// No description provided for @recentAuthExpiredFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Sau khi đăng nhập, hãy mở lại thao tác bạn muốn thực hiện.'**
  String get recentAuthExpiredFootnote;

  /// No description provided for @recentAuthExpiredHeroLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng yêu cầu đăng nhập lại'**
  String get recentAuthExpiredHeroLabel;

  /// No description provided for @recentAuthReducedMotionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Để {action}, hãy xác minh đây là bạn; các chuyển động không cần thiết đã được giảm.'**
  String recentAuthReducedMotionMessage(String action);

  /// No description provided for @recentAuthLargeTextMessage.
  ///
  /// In vi, this message translates to:
  /// **'Để {action}, hãy xác minh đây là bạn. Nội dung có thể cuộn và không bị cắt.'**
  String recentAuthLargeTextMessage(String action);

  /// No description provided for @recentAuthActionRecovery.
  ///
  /// In vi, this message translates to:
  /// **'hoàn tất việc lấy lại quyền truy cập'**
  String get recentAuthActionRecovery;

  /// No description provided for @recentAuthActionFactorChange.
  ///
  /// In vi, this message translates to:
  /// **'thay đổi cách đăng nhập'**
  String get recentAuthActionFactorChange;

  /// No description provided for @recentAuthActionOwnerTransfer.
  ///
  /// In vi, this message translates to:
  /// **'chuyển quyền quản lý chính'**
  String get recentAuthActionOwnerTransfer;

  /// No description provided for @recentAuthActionRevokeAll.
  ///
  /// In vi, this message translates to:
  /// **'đăng xuất khỏi tất cả thiết bị'**
  String get recentAuthActionRevokeAll;

  /// No description provided for @recentAuthActionMemberChange.
  ///
  /// In vi, this message translates to:
  /// **'thay đổi quyền của thành viên'**
  String get recentAuthActionMemberChange;

  /// No description provided for @recentAuthActionChildArchive.
  ///
  /// In vi, this message translates to:
  /// **'lưu trữ hồ sơ trẻ'**
  String get recentAuthActionChildArchive;

  /// No description provided for @recentAuthActionDeviceRevoke.
  ///
  /// In vi, this message translates to:
  /// **'gỡ một thiết bị khỏi tài khoản'**
  String get recentAuthActionDeviceRevoke;

  /// No description provided for @recentAuthActionSessionRevoke.
  ///
  /// In vi, this message translates to:
  /// **'đăng xuất một lần truy cập khác'**
  String get recentAuthActionSessionRevoke;

  /// No description provided for @recentAuthActionGeneric.
  ///
  /// In vi, this message translates to:
  /// **'tiếp tục thao tác này'**
  String get recentAuthActionGeneric;

  /// No description provided for @recentAuthDevelopmentAction.
  ///
  /// In vi, this message translates to:
  /// **'Mở bước xác minh lại'**
  String get recentAuthDevelopmentAction;

  /// No description provided for @recentAuthDevelopmentCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã xác minh xong. Chưa có thay đổi bảo mật nào được thực hiện.'**
  String get recentAuthDevelopmentCompleted;

  /// No description provided for @dataTransparencyDevelopmentAction.
  ///
  /// In vi, this message translates to:
  /// **'Mở phần giải thích dữ liệu'**
  String get dataTransparencyDevelopmentAction;

  /// No description provided for @dataTransparencyHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get dataTransparencyHelpAction;

  /// No description provided for @dataTransparencyHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể xem lại cách ứng dụng dùng thông tin và quay lại mà không lưu thay đổi.'**
  String get dataTransparencyHelpMessage;

  /// No description provided for @dataTransparencyMapLabel.
  ///
  /// In vi, this message translates to:
  /// **'Sơ đồ giúp bạn kiểm soát thông tin'**
  String get dataTransparencyMapLabel;

  /// No description provided for @dataTransparencyPrinciplesLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin cần biết trước khi tiếp tục'**
  String get dataTransparencyPrinciplesLabel;

  /// No description provided for @dataTransparencyCoreTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get dataTransparencyCoreTitle;

  /// No description provided for @dataTransparencyCoreMessage.
  ///
  /// In vi, this message translates to:
  /// **'quyết định'**
  String get dataTransparencyCoreMessage;

  /// No description provided for @dataTransparencyNodePurpose.
  ///
  /// In vi, this message translates to:
  /// **'Mục đích rõ'**
  String get dataTransparencyNodePurpose;

  /// No description provided for @dataTransparencyNodeMinimum.
  ///
  /// In vi, this message translates to:
  /// **'Vừa đủ'**
  String get dataTransparencyNodeMinimum;

  /// No description provided for @dataTransparencyNodeReview.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại'**
  String get dataTransparencyNodeReview;

  /// No description provided for @dataTransparencyDefaultOverline.
  ///
  /// In vi, this message translates to:
  /// **'MINH BẠCH NGAY TỪ ĐẦU'**
  String get dataTransparencyDefaultOverline;

  /// No description provided for @dataTransparencyDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn luôn biết điều gì được dùng'**
  String get dataTransparencyDefaultTitle;

  /// No description provided for @dataTransparencyDefaultMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi thông tin đều có mục đích rõ ràng. Bạn được xem trước khi đưa ra lựa chọn.'**
  String get dataTransparencyDefaultMessage;

  /// No description provided for @dataTransparencyDefaultStatus.
  ///
  /// In vi, this message translates to:
  /// **'Màn này chưa lưu thay đổi'**
  String get dataTransparencyDefaultStatus;

  /// No description provided for @dataTransparencyDefaultAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem các lựa chọn'**
  String get dataTransparencyDefaultAction;

  /// No description provided for @dataTransparencyDefaultFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn sẽ được xem mục đích trước khi quyết định.'**
  String get dataTransparencyDefaultFootnote;

  /// No description provided for @dataTransparencyPrincipleOneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ điều cần thiết'**
  String get dataTransparencyPrincipleOneTitle;

  /// No description provided for @dataTransparencyPrincipleOneMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tên gọi là tùy chọn; nhóm tuổi và ngôn ngữ giúp điều chỉnh nội dung.'**
  String get dataTransparencyPrincipleOneMessage;

  /// No description provided for @dataTransparencyPrincipleTwoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không dữ liệu nhạy cảm'**
  String get dataTransparencyPrincipleTwoTitle;

  /// No description provided for @dataTransparencyPrincipleTwoMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không yêu cầu ngày sinh chính xác, ảnh hoặc giọng nói.'**
  String get dataTransparencyPrincipleTwoMessage;

  /// No description provided for @dataTransparencyPrincipleThreeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không quảng cáo hành vi'**
  String get dataTransparencyPrincipleThreeTitle;

  /// No description provided for @dataTransparencyPrincipleThreeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin trong hồ sơ trẻ không được dùng để nhắm quảng cáo.'**
  String get dataTransparencyPrincipleThreeMessage;

  /// No description provided for @dataTransparencyLoadingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG CHUẨN BỊ'**
  String get dataTransparencyLoadingOverline;

  /// No description provided for @dataTransparencyLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở phần giải thích'**
  String get dataTransparencyLoadingTitle;

  /// No description provided for @dataTransparencyLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng đang kiểm tra để bạn luôn xem đúng nội dung mới nhất.'**
  String get dataTransparencyLoadingMessage;

  /// No description provided for @dataTransparencyLoadingStatus.
  ///
  /// In vi, this message translates to:
  /// **'Đang chuẩn bị thông tin'**
  String get dataTransparencyLoadingStatus;

  /// No description provided for @dataTransparencyLoadingAction.
  ///
  /// In vi, this message translates to:
  /// **'Đang chuẩn bị'**
  String get dataTransparencyLoadingAction;

  /// No description provided for @dataTransparencyLoadingFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Không có lựa chọn nào được ghi nhận trong lúc chờ.'**
  String get dataTransparencyLoadingFootnote;

  /// No description provided for @dataTransparencyLoadingDetailOneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang lấy nội dung'**
  String get dataTransparencyLoadingDetailOneTitle;

  /// No description provided for @dataTransparencyLoadingDetailOneMessage.
  ///
  /// In vi, this message translates to:
  /// **'Có thể mất vài giây.'**
  String get dataTransparencyLoadingDetailOneMessage;

  /// No description provided for @dataTransparencyLoadingDetailTwoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lựa chọn nào'**
  String get dataTransparencyLoadingDetailTwoTitle;

  /// No description provided for @dataTransparencyLoadingDetailTwoMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không có thay đổi nào được ghi nhận trong lúc chờ.'**
  String get dataTransparencyLoadingDetailTwoMessage;

  /// No description provided for @dataTransparencyLoadingDetailThreeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn vẫn kiểm soát'**
  String get dataTransparencyLoadingDetailThreeTitle;

  /// No description provided for @dataTransparencyLoadingDetailThreeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ tiếp tục sau khi thông tin đã sẵn sàng.'**
  String get dataTransparencyLoadingDetailThreeMessage;

  /// No description provided for @dataTransparencySuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'THÔNG TIN ĐÃ SẴN SÀNG'**
  String get dataTransparencySuccessOverline;

  /// No description provided for @dataTransparencySuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể xem từng lựa chọn'**
  String get dataTransparencySuccessTitle;

  /// No description provided for @dataTransparencySuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mục đích của từng thông tin sẽ được giải thích trước khi bạn quyết định.'**
  String get dataTransparencySuccessMessage;

  /// No description provided for @dataTransparencySuccessStatus.
  ///
  /// In vi, this message translates to:
  /// **'Phần giải thích đã tải xong'**
  String get dataTransparencySuccessStatus;

  /// No description provided for @dataTransparencySuccessFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lựa chọn nào được ghi nhận.'**
  String get dataTransparencySuccessFootnote;

  /// No description provided for @dataTransparencyRecoverableOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHƯA TẢI ĐỦ THÔNG TIN'**
  String get dataTransparencyRecoverableOverline;

  /// No description provided for @dataTransparencyRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mình thử lại nhé?'**
  String get dataTransparencyRecoverableTitle;

  /// No description provided for @dataTransparencyRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Một phần giải thích chưa tải xong. Không có lựa chọn nào được ghi nhận.'**
  String get dataTransparencyRecoverableMessage;

  /// No description provided for @dataTransparencyRecoverableStatus.
  ///
  /// In vi, this message translates to:
  /// **'Có thể thử lại an toàn'**
  String get dataTransparencyRecoverableStatus;

  /// No description provided for @dataTransparencyRecoverableAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get dataTransparencyRecoverableAction;

  /// No description provided for @dataTransparencyRecoverableFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại không làm thay đổi lựa chọn của bạn.'**
  String get dataTransparencyRecoverableFootnote;

  /// No description provided for @dataTransparencyRecoverableDetailOneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều gì xảy ra'**
  String get dataTransparencyRecoverableDetailOneTitle;

  /// No description provided for @dataTransparencyRecoverableDetailOneMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối bị gián đoạn khi đang lấy thông tin.'**
  String get dataTransparencyRecoverableDetailOneMessage;

  /// No description provided for @dataTransparencyRecoverableDetailTwoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin của bạn'**
  String get dataTransparencyRecoverableDetailTwoTitle;

  /// No description provided for @dataTransparencyRecoverableDetailTwoMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không có lựa chọn nào được gửi.'**
  String get dataTransparencyRecoverableDetailTwoMessage;

  /// No description provided for @dataTransparencyRecoverableDetailThreeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể làm gì'**
  String get dataTransparencyRecoverableDetailThreeTitle;

  /// No description provided for @dataTransparencyRecoverableDetailThreeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại hoặc quay lại một cách an toàn.'**
  String get dataTransparencyRecoverableDetailThreeMessage;

  /// No description provided for @dataTransparencyBlockingOverline.
  ///
  /// In vi, this message translates to:
  /// **'TẠM THỜI CHƯA THỂ MỞ'**
  String get dataTransparencyBlockingOverline;

  /// No description provided for @dataTransparencyBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phần này chưa sẵn sàng'**
  String get dataTransparencyBlockingTitle;

  /// No description provided for @dataTransparencyBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng đã dừng tại đây để không hiển thị thông tin thiếu hoặc cũ.'**
  String get dataTransparencyBlockingMessage;

  /// No description provided for @dataTransparencyBlockingStatus.
  ///
  /// In vi, this message translates to:
  /// **'Đã dừng an toàn'**
  String get dataTransparencyBlockingStatus;

  /// No description provided for @dataTransparencyBlockingFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại sau mà không mất lựa chọn.'**
  String get dataTransparencyBlockingFootnote;

  /// No description provided for @dataTransparencyBlockingDetailOneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có thay đổi'**
  String get dataTransparencyBlockingDetailOneTitle;

  /// No description provided for @dataTransparencyBlockingDetailOneMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không có lựa chọn nào được ghi nhận.'**
  String get dataTransparencyBlockingDetailOneMessage;

  /// No description provided for @dataTransparencyBlockingDetailTwoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại'**
  String get dataTransparencyBlockingDetailTwoTitle;

  /// No description provided for @dataTransparencyBlockingDetailTwoMessage.
  ///
  /// In vi, this message translates to:
  /// **'Các phần khác của ứng dụng vẫn giữ nguyên.'**
  String get dataTransparencyBlockingDetailTwoMessage;

  /// No description provided for @dataTransparencyBlockingDetailThreeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nếu cần hỗ trợ'**
  String get dataTransparencyBlockingDetailThreeTitle;

  /// No description provided for @dataTransparencyBlockingDetailThreeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mở Trợ giúp để xem cách liên hệ.'**
  String get dataTransparencyBlockingDetailThreeMessage;

  /// No description provided for @dataTransparencyOfflineOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN KẾT NỐI MẠNG'**
  String get dataTransparencyOfflineOverline;

  /// No description provided for @dataTransparencyOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối để xem thông tin mới nhất'**
  String get dataTransparencyOfflineTitle;

  /// No description provided for @dataTransparencyOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Phần giải thích cần được cập nhật trước khi bạn xem các lựa chọn.'**
  String get dataTransparencyOfflineMessage;

  /// No description provided for @dataTransparencyOfflineStatus.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ kết nối mạng'**
  String get dataTransparencyOfflineStatus;

  /// No description provided for @dataTransparencyOfflineAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử kết nối lại'**
  String get dataTransparencyOfflineAction;

  /// No description provided for @dataTransparencyOfflineFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Không có lựa chọn nào được lưu khi chưa kết nối.'**
  String get dataTransparencyOfflineFootnote;

  /// No description provided for @dataTransparencyOfflineDetailOneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có gì được gửi'**
  String get dataTransparencyOfflineDetailOneTitle;

  /// No description provided for @dataTransparencyOfflineDetailOneMessage.
  ///
  /// In vi, this message translates to:
  /// **'Màn này chưa ghi nhận lựa chọn.'**
  String get dataTransparencyOfflineDetailOneMessage;

  /// No description provided for @dataTransparencyOfflineDetailTwoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Vì sao cần kết nối'**
  String get dataTransparencyOfflineDetailTwoTitle;

  /// No description provided for @dataTransparencyOfflineDetailTwoMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần được xem đúng nội dung mới nhất.'**
  String get dataTransparencyOfflineDetailTwoMessage;

  /// No description provided for @dataTransparencyOfflineDetailThreeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khi mạng trở lại'**
  String get dataTransparencyOfflineDetailThreeTitle;

  /// No description provided for @dataTransparencyOfflineDetailThreeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thử kết nối lại để tiếp tục.'**
  String get dataTransparencyOfflineDetailThreeMessage;

  /// No description provided for @dataTransparencyExpiredOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐĂNG NHẬP LẠI ĐỂ TIẾP TỤC'**
  String get dataTransparencyExpiredOverline;

  /// No description provided for @dataTransparencyExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lần đăng nhập đã hết hạn'**
  String get dataTransparencyExpiredTitle;

  /// No description provided for @dataTransparencyExpiredMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại để bảo vệ thông tin và tiếp tục từ bước xem giải thích.'**
  String get dataTransparencyExpiredMessage;

  /// No description provided for @dataTransparencyExpiredStatus.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạm dừng an toàn'**
  String get dataTransparencyExpiredStatus;

  /// No description provided for @dataTransparencyExpiredAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại'**
  String get dataTransparencyExpiredAction;

  /// No description provided for @dataTransparencyExpiredFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Sau khi đăng nhập, bạn vẫn được xem lại trước khi quyết định.'**
  String get dataTransparencyExpiredFootnote;

  /// No description provided for @dataTransparencyExpiredDetailOneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lựa chọn chưa được ghi nhận'**
  String get dataTransparencyExpiredDetailOneTitle;

  /// No description provided for @dataTransparencyExpiredDetailOneMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không có thay đổi nào được gửi.'**
  String get dataTransparencyExpiredDetailOneMessage;

  /// No description provided for @dataTransparencyExpiredDetailTwoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin vẫn được bảo vệ'**
  String get dataTransparencyExpiredDetailTwoTitle;

  /// No description provided for @dataTransparencyExpiredDetailTwoMessage.
  ///
  /// In vi, this message translates to:
  /// **'Màn này đã dừng tại điểm an toàn.'**
  String get dataTransparencyExpiredDetailTwoMessage;

  /// No description provided for @dataTransparencyExpiredDetailThreeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cách tiếp tục'**
  String get dataTransparencyExpiredDetailThreeTitle;

  /// No description provided for @dataTransparencyExpiredDetailThreeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại rồi xem thông tin trước khi chọn.'**
  String get dataTransparencyExpiredDetailThreeMessage;

  /// No description provided for @dataTransparencyReadOnlyOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHỈ XEM TRONG LÚC NÀY'**
  String get dataTransparencyReadOnlyOverline;

  /// No description provided for @dataTransparencyReadOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn vẫn có thể đọc thông tin'**
  String get dataTransparencyReadOnlyTitle;

  /// No description provided for @dataTransparencyReadOnlyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Các nguyên tắc vẫn hiển thị đầy đủ, nhưng hiện chưa thể thay đổi lựa chọn.'**
  String get dataTransparencyReadOnlyMessage;

  /// No description provided for @dataTransparencyReadOnlyStatus.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể thay đổi trong lúc này'**
  String get dataTransparencyReadOnlyStatus;

  /// No description provided for @dataTransparencyReadOnlyAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục xem'**
  String get dataTransparencyReadOnlyAction;

  /// No description provided for @dataTransparencyReadOnlyFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Xem thông tin không làm thay đổi lựa chọn hiện có.'**
  String get dataTransparencyReadOnlyFootnote;

  /// No description provided for @dataTransparencyConfirmationOverline.
  ///
  /// In vi, this message translates to:
  /// **'TRƯỚC KHI MỞ LỰA CHỌN'**
  String get dataTransparencyConfirmationOverline;

  /// No description provided for @dataTransparencyConfirmationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn muốn xem từng lựa chọn?'**
  String get dataTransparencyConfirmationTitle;

  /// No description provided for @dataTransparencyConfirmationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Màn tiếp theo sẽ giải thích mục đích của từng thông tin. Chưa có gì được lưu.'**
  String get dataTransparencyConfirmationMessage;

  /// No description provided for @dataTransparencyConfirmationStatus.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ chuyển sang bước xem thông tin'**
  String get dataTransparencyConfirmationStatus;

  /// No description provided for @dataTransparencyConfirmationAction.
  ///
  /// In vi, this message translates to:
  /// **'Mở phần lựa chọn'**
  String get dataTransparencyConfirmationAction;

  /// No description provided for @dataTransparencyConfirmationStayAction.
  ///
  /// In vi, this message translates to:
  /// **'Ở lại đây'**
  String get dataTransparencyConfirmationStayAction;

  /// No description provided for @dataTransparencyConfirmationFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Mở phần tiếp theo không đồng nghĩa với chấp thuận.'**
  String get dataTransparencyConfirmationFootnote;

  /// No description provided for @dataTransparencyConfirmationDetailOneTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn sắp làm gì'**
  String get dataTransparencyConfirmationDetailOneTitle;

  /// No description provided for @dataTransparencyConfirmationDetailOneMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mở phần giải thích chi tiết.'**
  String get dataTransparencyConfirmationDetailOneMessage;

  /// No description provided for @dataTransparencyConfirmationDetailTwoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều chưa xảy ra'**
  String get dataTransparencyConfirmationDetailTwoTitle;

  /// No description provided for @dataTransparencyConfirmationDetailTwoMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lựa chọn nào được ghi nhận.'**
  String get dataTransparencyConfirmationDetailTwoMessage;

  /// No description provided for @dataTransparencyConfirmationDetailThreeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể dừng'**
  String get dataTransparencyConfirmationDetailThreeTitle;

  /// No description provided for @dataTransparencyConfirmationDetailThreeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại bất cứ lúc nào trước khi quyết định.'**
  String get dataTransparencyConfirmationDetailThreeMessage;

  /// No description provided for @dataTransparencyReducedMotionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi thông tin đều có mục đích rõ ràng; các chuyển động không cần thiết đã được giảm.'**
  String get dataTransparencyReducedMotionMessage;

  /// No description provided for @dataTransparencyLargeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn biết điều gì được dùng'**
  String get dataTransparencyLargeTitle;

  /// No description provided for @dataTransparencyLargeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xem mục đích trước khi đưa ra lựa chọn. Nội dung có thể cuộn và không bị cắt.'**
  String get dataTransparencyLargeMessage;

  /// No description provided for @dataTransparencyLargeFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn xem mục đích trước khi quyết định.'**
  String get dataTransparencyLargeFootnote;

  /// No description provided for @dataTransparencyLargePrincipleOneMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tên gọi là tùy chọn.'**
  String get dataTransparencyLargePrincipleOneMessage;

  /// No description provided for @dataTransparencyLargePrincipleTwoMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không cần ngày sinh chính xác, ảnh hoặc giọng nói.'**
  String get dataTransparencyLargePrincipleTwoMessage;

  /// No description provided for @dataTransparencyLargePrincipleThreeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ trẻ không dùng để nhắm quảng cáo.'**
  String get dataTransparencyLargePrincipleThreeMessage;

  /// No description provided for @householdCreationDevelopmentAction.
  ///
  /// In vi, this message translates to:
  /// **'Mở phần tạo không gian gia đình'**
  String get householdCreationDevelopmentAction;

  /// No description provided for @householdCreationBackLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại phần giải thích dữ liệu'**
  String get householdCreationBackLabel;

  /// No description provided for @householdCreationHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get householdCreationHelpAction;

  /// No description provided for @householdCreationHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại mà không tạo không gian gia đình hoặc xem trợ giúp trước khi tiếp tục.'**
  String get householdCreationHelpMessage;

  /// No description provided for @householdCreationIllustrationLabel.
  ///
  /// In vi, this message translates to:
  /// **'Minh họa một không gian chung cho gia đình'**
  String get householdCreationIllustrationLabel;

  /// No description provided for @householdCreationSettingsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Khu vực Việt Nam và ngôn ngữ Tiếng Việt'**
  String get householdCreationSettingsLabel;

  /// No description provided for @householdCreationNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên hiển thị'**
  String get householdCreationNameLabel;

  /// No description provided for @householdCreationOptionalLabel.
  ///
  /// In vi, this message translates to:
  /// **'Không bắt buộc'**
  String get householdCreationOptionalLabel;

  /// No description provided for @householdCreationNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Nhà Hoa Nắng'**
  String get householdCreationNameHint;

  /// No description provided for @householdCreationNameTooLong.
  ///
  /// In vi, this message translates to:
  /// **'Tên hiển thị không được dài quá 120 ký tự.'**
  String get householdCreationNameTooLong;

  /// No description provided for @householdCreationRegionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Khu vực'**
  String get householdCreationRegionLabel;

  /// No description provided for @householdCreationRegionVietnam.
  ///
  /// In vi, this message translates to:
  /// **'Việt Nam'**
  String get householdCreationRegionVietnam;

  /// No description provided for @householdCreationLanguageLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get householdCreationLanguageLabel;

  /// No description provided for @householdCreationLanguageVietnamese.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get householdCreationLanguageVietnamese;

  /// No description provided for @householdCreationCreateAction.
  ///
  /// In vi, this message translates to:
  /// **'Tạo không gian gia đình'**
  String get householdCreationCreateAction;

  /// No description provided for @householdCreationContinueAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get householdCreationContinueAction;

  /// No description provided for @householdCreationDefaultOverline.
  ///
  /// In vi, this message translates to:
  /// **'BẮT ĐẦU GỌN GÀNG'**
  String get householdCreationDefaultOverline;

  /// No description provided for @householdCreationDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo không gian cho gia đình'**
  String get householdCreationDefaultTitle;

  /// No description provided for @householdCreationDefaultMessage.
  ///
  /// In vi, this message translates to:
  /// **'Một nơi chung để người lớn quản lý thẻ và hồ sơ. Bước này chưa tạo hồ sơ cho bé.'**
  String get householdCreationDefaultMessage;

  /// No description provided for @householdCreationDefaultAssuranceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn sẽ quản lý không gian này trước tiên'**
  String get householdCreationDefaultAssuranceTitle;

  /// No description provided for @householdCreationDefaultAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hồ sơ trẻ hoặc lời mời nào được tạo ở bước này.'**
  String get householdCreationDefaultAssuranceMessage;

  /// No description provided for @householdCreationDefaultFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Không gian chỉ được tạo sau khi bạn chọn nút phía trên.'**
  String get householdCreationDefaultFootnote;

  /// No description provided for @householdCreationLoadingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG TẠO AN TOÀN'**
  String get householdCreationLoadingOverline;

  /// No description provided for @householdCreationLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo không gian gia đình'**
  String get householdCreationLoadingTitle;

  /// No description provided for @householdCreationLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng đang hoàn tất không gian và quyền quản lý đầu tiên cùng nhau.'**
  String get householdCreationLoadingMessage;

  /// No description provided for @householdCreationLoadingAssuranceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ xác nhận'**
  String get householdCreationLoadingAssuranceTitle;

  /// No description provided for @householdCreationLoadingAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nút tạo đã được khóa để tránh gửi lặp.'**
  String get householdCreationLoadingAssuranceMessage;

  /// No description provided for @householdCreationLoadingAction.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo'**
  String get householdCreationLoadingAction;

  /// No description provided for @householdCreationLoadingFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Chưa hiển thị thành công cho đến khi mọi thay đổi cùng hoàn tất.'**
  String get householdCreationLoadingFootnote;

  /// No description provided for @householdCreationSuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ HOÀN TẤT'**
  String get householdCreationSuccessOverline;

  /// No description provided for @householdCreationSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không gian gia đình đã sẵn sàng'**
  String get householdCreationSuccessTitle;

  /// No description provided for @householdCreationSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể tiếp tục từ một nơi chung được quản lý rõ ràng.'**
  String get householdCreationSuccessMessage;

  /// No description provided for @householdCreationSuccessAssuranceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo cùng quyền quản lý đầu tiên'**
  String get householdCreationSuccessAssuranceTitle;

  /// No description provided for @householdCreationSuccessAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hồ sơ trẻ hoặc lời mời nào được tạo.'**
  String get householdCreationSuccessAssuranceMessage;

  /// No description provided for @householdCreationSuccessFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục không tự tạo thêm hồ sơ hay lời mời.'**
  String get householdCreationSuccessFootnote;

  /// No description provided for @householdCreationRecoverableOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHƯA CÓ XÁC NHẬN'**
  String get householdCreationRecoverableOverline;

  /// No description provided for @householdCreationRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể xác nhận kết quả'**
  String get householdCreationRecoverableTitle;

  /// No description provided for @householdCreationRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng chưa nhận được phản hồi cuối cùng. Bạn có thể thử lại đúng lần tạo này.'**
  String get householdCreationRecoverableMessage;

  /// No description provided for @householdCreationRecoverableAssuranceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không gửi thành một lần tạo mới'**
  String get householdCreationRecoverableAssuranceTitle;

  /// No description provided for @householdCreationRecoverableAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại tiếp tục cùng yêu cầu trước đó để tránh tạo trùng.'**
  String get householdCreationRecoverableAssuranceMessage;

  /// No description provided for @householdCreationRecoverableFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Tên hiển thị không được ghi vào nhật ký hoạt động của ứng dụng.'**
  String get householdCreationRecoverableFootnote;

  /// No description provided for @householdCreationConflictTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin gửi lại không còn khớp'**
  String get householdCreationConflictTitle;

  /// No description provided for @householdCreationConflictMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng không gửi tiếp để tránh tạo sai. Hãy quay lại và mở lại thông tin mới nhất.'**
  String get householdCreationConflictMessage;

  /// No description provided for @householdCreationConflictAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không có thay đổi mới nào được ghi nhận từ lần gửi lại này.'**
  String get householdCreationConflictAssuranceMessage;

  /// No description provided for @householdCreationBlockingOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHƯA THỂ HOÀN TẤT'**
  String get householdCreationBlockingOverline;

  /// No description provided for @householdCreationBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không gian chưa được tạo'**
  String get householdCreationBlockingTitle;

  /// No description provided for @householdCreationBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Một phần bắt buộc chưa thể hoàn tất an toàn. Vui lòng quay lại hoặc mở trợ giúp.'**
  String get householdCreationBlockingMessage;

  /// No description provided for @householdCreationLimitTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa thể tạo thêm không gian'**
  String get householdCreationLimitTitle;

  /// No description provided for @householdCreationLimitMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã đạt số không gian gia đình có thể tham gia.'**
  String get householdCreationLimitMessage;

  /// No description provided for @householdCreationBlockingAssuranceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào hoàn tất'**
  String get householdCreationBlockingAssuranceTitle;

  /// No description provided for @householdCreationBlockingAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không có không gian hoặc quyền quản lý một phần được giữ lại.'**
  String get householdCreationBlockingAssuranceMessage;

  /// No description provided for @householdCreationBlockingFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Màn này không đưa ra giá, nâng gói hoặc đường mua thêm.'**
  String get householdCreationBlockingFootnote;

  /// No description provided for @householdCreationOfflineOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHƯA CÓ KẾT NỐI'**
  String get householdCreationOfflineOverline;

  /// No description provided for @householdCreationOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối để tạo không gian'**
  String get householdCreationOfflineTitle;

  /// No description provided for @householdCreationOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin trên màn hình chưa được gửi. Hãy kết nối lại rồi thử tiếp.'**
  String get householdCreationOfflineMessage;

  /// No description provided for @householdCreationOfflineAssuranceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không gian chưa được xác nhận'**
  String get householdCreationOfflineAssuranceTitle;

  /// No description provided for @householdCreationOfflineAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng không báo hoàn tất khi chưa nhận được phản hồi.'**
  String get householdCreationOfflineAssuranceMessage;

  /// No description provided for @householdCreationOfflineFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại sẽ tiếp tục đúng lần tạo này.'**
  String get householdCreationOfflineFootnote;

  /// No description provided for @householdCreationDeniedOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHƯA THỂ TẠO'**
  String get householdCreationDeniedOverline;

  /// No description provided for @householdCreationDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa thể tạo không gian này'**
  String get householdCreationDeniedTitle;

  /// No description provided for @householdCreationDeniedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Quyền hiện tại chưa cho phép thực hiện bước này.'**
  String get householdCreationDeniedMessage;

  /// No description provided for @householdCreationDeniedAssuranceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin gia đình vẫn không đổi'**
  String get householdCreationDeniedAssuranceTitle;

  /// No description provided for @householdCreationDeniedAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không có không gian, hồ sơ trẻ hoặc lời mời nào được tạo.'**
  String get householdCreationDeniedAssuranceMessage;

  /// No description provided for @householdCreationDeniedFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại hoặc mở trợ giúp.'**
  String get householdCreationDeniedFootnote;

  /// No description provided for @householdCreationExpiredOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN ĐĂNG NHẬP LẠI'**
  String get householdCreationExpiredOverline;

  /// No description provided for @householdCreationExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lần đăng nhập đã hết hạn'**
  String get householdCreationExpiredTitle;

  /// No description provided for @householdCreationExpiredMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại trước khi tạo không gian gia đình.'**
  String get householdCreationExpiredMessage;

  /// No description provided for @householdCreationExpiredAssuranceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác nhận kết quả tạo'**
  String get householdCreationExpiredAssuranceTitle;

  /// No description provided for @householdCreationExpiredAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng không coi không gian đã được tạo trong lần đăng nhập này.'**
  String get householdCreationExpiredAssuranceMessage;

  /// No description provided for @householdCreationExpiredFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin trên màn hình không được gửi lại tự động.'**
  String get householdCreationExpiredFootnote;

  /// No description provided for @householdCreationReducedMotionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Một nơi chung để người lớn quản lý thẻ và hồ sơ; chuyển động trang trí đã được giảm.'**
  String get householdCreationReducedMotionMessage;

  /// No description provided for @householdCreationLargeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo không gian gia đình'**
  String get householdCreationLargeTitle;

  /// No description provided for @householdCreationLargeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tên hiển thị là tùy chọn. Nội dung có thể cuộn và mọi hành động vẫn dễ mở.'**
  String get householdCreationLargeMessage;

  /// No description provided for @householdCreationLargeFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể cuộn để kiểm tra trước khi tạo.'**
  String get householdCreationLargeFootnote;

  /// No description provided for @familyInvitationDevelopmentAction.
  ///
  /// In vi, this message translates to:
  /// **'Mở màn mời thành viên'**
  String get familyInvitationDevelopmentAction;

  /// No description provided for @familyInvitationBackLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại danh sách thành viên'**
  String get familyInvitationBackLabel;

  /// No description provided for @familyInvitationHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get familyInvitationHelpAction;

  /// No description provided for @familyInvitationHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại mà không tạo lời mời hoặc kiểm tra lại từng quyền trước khi tiếp tục.'**
  String get familyInvitationHelpMessage;

  /// No description provided for @familyInvitationProgressLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tiến trình tạo lời mời'**
  String get familyInvitationProgressLabel;

  /// No description provided for @familyInvitationProgressInformation.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin'**
  String get familyInvitationProgressInformation;

  /// No description provided for @familyInvitationProgressReview.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại'**
  String get familyInvitationProgressReview;

  /// No description provided for @familyInvitationProgressNext.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp theo: xem lại'**
  String get familyInvitationProgressNext;

  /// No description provided for @familyInvitationProgressFinal.
  ///
  /// In vi, this message translates to:
  /// **'Bước cuối trước khi tạo'**
  String get familyInvitationProgressFinal;

  /// No description provided for @familyInvitationDefaultOverline.
  ///
  /// In vi, this message translates to:
  /// **'MỜI VỚI QUYỀN RÕ RÀNG'**
  String get familyInvitationDefaultOverline;

  /// No description provided for @familyInvitationDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mời một người lớn'**
  String get familyInvitationDefaultTitle;

  /// No description provided for @familyInvitationDefaultMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chọn rõ những gì họ được xem trước khi tạo lời mời.'**
  String get familyInvitationDefaultMessage;

  /// No description provided for @familyInvitationConfirmationOverline.
  ///
  /// In vi, this message translates to:
  /// **'KIỂM TRA TRƯỚC KHI TẠO'**
  String get familyInvitationConfirmationOverline;

  /// No description provided for @familyInvitationConfirmationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mọi thông tin đã đúng chưa?'**
  String get familyInvitationConfirmationTitle;

  /// No description provided for @familyInvitationConfirmationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận sẽ thấy cách họ tham gia và những hồ sơ được chia sẻ.'**
  String get familyInvitationConfirmationMessage;

  /// No description provided for @familyInvitationLoadingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG TẠO LỜI MỜI'**
  String get familyInvitationLoadingOverline;

  /// No description provided for @familyInvitationLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chờ một chút'**
  String get familyInvitationLoadingTitle;

  /// No description provided for @familyInvitationLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng đang xác nhận thông tin. Không cần gửi thêm lần nữa.'**
  String get familyInvitationLoadingMessage;

  /// No description provided for @familyInvitationSuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'LỜI MỜI ĐÃ ĐƯỢC TẠO'**
  String get familyInvitationSuccessOverline;

  /// No description provided for @familyInvitationSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ người nhận trả lời'**
  String get familyInvitationSuccessTitle;

  /// No description provided for @familyInvitationSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời đã được ghi nhận và đang chờ người nhận đồng ý.'**
  String get familyInvitationSuccessMessage;

  /// No description provided for @familyInvitationRecoverableOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHƯA XÁC NHẬN LỜI MỜI'**
  String get familyInvitationRecoverableOverline;

  /// No description provided for @familyInvitationRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể xác nhận kết quả'**
  String get familyInvitationRecoverableTitle;

  /// No description provided for @familyInvitationRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin vẫn đang hiển thị để bạn kiểm tra và thử lại.'**
  String get familyInvitationRecoverableMessage;

  /// No description provided for @familyInvitationBlockingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ DỪNG AN TOÀN'**
  String get familyInvitationBlockingOverline;

  /// No description provided for @familyInvitationBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạm thời chưa thể tạo lời mời'**
  String get familyInvitationBlockingTitle;

  /// No description provided for @familyInvitationBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng chưa thể hoàn tất thay đổi này. Bạn có thể quay lại hoặc nhận trợ giúp.'**
  String get familyInvitationBlockingMessage;

  /// No description provided for @familyInvitationLimitTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gia đình đã có đủ người chăm sóc'**
  String get familyInvitationLimitTitle;

  /// No description provided for @familyInvitationLimitMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hãy kiểm tra danh sách hiện tại trước khi mời thêm người.'**
  String get familyInvitationLimitMessage;

  /// No description provided for @familyInvitationOfflineOverline.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG CÓ KẾT NỐI MẠNG'**
  String get familyInvitationOfflineOverline;

  /// No description provided for @familyInvitationOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tạo lời mời'**
  String get familyInvitationOfflineTitle;

  /// No description provided for @familyInvitationOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hãy kết nối lại rồi thử. Thông tin trên màn hình chưa được gửi.'**
  String get familyInvitationOfflineMessage;

  /// No description provided for @familyInvitationDeniedOverline.
  ///
  /// In vi, this message translates to:
  /// **'THÔNG TIN GIA ĐÌNH ĐƯỢC BẢO VỆ'**
  String get familyInvitationDeniedOverline;

  /// No description provided for @familyInvitationDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa thể mời thêm người'**
  String get familyInvitationDeniedTitle;

  /// No description provided for @familyInvitationDeniedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Quyền hiện tại chưa cho phép thay đổi thành viên của gia đình này.'**
  String get familyInvitationDeniedMessage;

  /// No description provided for @familyInvitationExpiredOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN ĐĂNG NHẬP LẠI'**
  String get familyInvitationExpiredOverline;

  /// No description provided for @familyInvitationExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần xác minh lại trước khi tiếp tục'**
  String get familyInvitationExpiredTitle;

  /// No description provided for @familyInvitationExpiredMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại để bảo vệ thông tin trước khi tạo lời mời.'**
  String get familyInvitationExpiredMessage;

  /// No description provided for @familyInvitationEmailLabel.
  ///
  /// In vi, this message translates to:
  /// **'Email người nhận'**
  String get familyInvitationEmailLabel;

  /// No description provided for @familyInvitationEmailHelper.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi người lớn sử dụng tài khoản riêng.'**
  String get familyInvitationEmailHelper;

  /// No description provided for @familyInvitationEmailRequired.
  ///
  /// In vi, this message translates to:
  /// **'Nhập email người nhận.'**
  String get familyInvitationEmailRequired;

  /// No description provided for @familyInvitationEmailInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra lại địa chỉ email.'**
  String get familyInvitationEmailInvalid;

  /// No description provided for @familyInvitationEmailTooLong.
  ///
  /// In vi, this message translates to:
  /// **'Email không được vượt quá 320 ký tự.'**
  String get familyInvitationEmailTooLong;

  /// No description provided for @familyInvitationParticipationLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cách họ tham gia'**
  String get familyInvitationParticipationLabel;

  /// No description provided for @familyInvitationCaregiverRole.
  ///
  /// In vi, this message translates to:
  /// **'Người chăm sóc'**
  String get familyInvitationCaregiverRole;

  /// No description provided for @familyInvitationCaregiverHelp.
  ///
  /// In vi, this message translates to:
  /// **'Có thể cùng chơi và xem những hồ sơ bạn chọn.'**
  String get familyInvitationCaregiverHelp;

  /// No description provided for @familyInvitationAdminRole.
  ///
  /// In vi, this message translates to:
  /// **'Người cùng quản lý'**
  String get familyInvitationAdminRole;

  /// No description provided for @familyInvitationAdminHelp.
  ///
  /// In vi, this message translates to:
  /// **'Có thể quản lý thành viên và hồ sơ trong giới hạn được phép.'**
  String get familyInvitationAdminHelp;

  /// No description provided for @familyInvitationAccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Những gì họ được xem'**
  String get familyInvitationAccessTitle;

  /// No description provided for @familyInvitationAccessHelper.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể thay đổi trước khi tạo lời mời'**
  String get familyInvitationAccessHelper;

  /// No description provided for @familyInvitationNoChildAccess.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chia sẻ hồ sơ nào'**
  String get familyInvitationNoChildAccess;

  /// No description provided for @familyInvitationContentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung có thể dùng'**
  String get familyInvitationContentTitle;

  /// No description provided for @familyInvitationContentValue.
  ///
  /// In vi, this message translates to:
  /// **'Theo những hồ sơ được chia sẻ'**
  String get familyInvitationContentValue;

  /// No description provided for @familyInvitationExpiryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Có thể trả lời đến'**
  String get familyInvitationExpiryLabel;

  /// No description provided for @familyInvitationExpiryHelper.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời chỉ được dùng một lần.'**
  String get familyInvitationExpiryHelper;

  /// No description provided for @familyInvitationRecipientNotAuthorizedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Người được mời chưa có quyền truy cập.'**
  String get familyInvitationRecipientNotAuthorizedTitle;

  /// No description provided for @familyInvitationRecipientNotAuthorizedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Quyền chỉ có hiệu lực sau khi họ đồng ý.'**
  String get familyInvitationRecipientNotAuthorizedMessage;

  /// No description provided for @familyInvitationNotChangedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có lời mời hoặc quyền mới nào được tạo.'**
  String get familyInvitationNotChangedTitle;

  /// No description provided for @familyInvitationNotChangedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin gia đình hiện tại vẫn giữ nguyên.'**
  String get familyInvitationNotChangedMessage;

  /// No description provided for @familyInvitationDeliveryBoundary.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng chỉ xác nhận lời mời đã được tạo; việc chuyển lời mời tới người nhận chưa được xác nhận ở bước này.'**
  String get familyInvitationDeliveryBoundary;

  /// No description provided for @familyInvitationReviewAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại lời mời'**
  String get familyInvitationReviewAction;

  /// No description provided for @familyInvitationConfirmAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận và tạo'**
  String get familyInvitationConfirmAction;

  /// No description provided for @familyInvitationCreatingAction.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo'**
  String get familyInvitationCreatingAction;

  /// No description provided for @familyInvitationRetryAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get familyInvitationRetryAction;

  /// No description provided for @familyInvitationBackAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get familyInvitationBackAction;

  /// No description provided for @familyInvitationCancelAction.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get familyInvitationCancelAction;

  /// No description provided for @familyInvitationEditAction.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa'**
  String get familyInvitationEditAction;

  /// No description provided for @familyInvitationMemberListAction.
  ///
  /// In vi, this message translates to:
  /// **'Về danh sách thành viên'**
  String get familyInvitationMemberListAction;

  /// No description provided for @familyInvitationInviteAnotherAction.
  ///
  /// In vi, this message translates to:
  /// **'Mời người khác'**
  String get familyInvitationInviteAnotherAction;

  /// No description provided for @familyInvitationSignInAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại'**
  String get familyInvitationSignInAction;

  /// No description provided for @familyInvitationStageLabel.
  ///
  /// In vi, this message translates to:
  /// **'Minh họa lời mời kết nối một người lớn với gia đình'**
  String get familyInvitationStageLabel;

  /// No description provided for @familyInvitationFieldSummaryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin lời mời sẽ được tạo'**
  String get familyInvitationFieldSummaryLabel;

  /// No description provided for @familyMembersDevelopmentAction.
  ///
  /// In vi, this message translates to:
  /// **'Mở danh sách thành viên'**
  String get familyMembersDevelopmentAction;

  /// No description provided for @familyMembersBackLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại khu vực gia đình'**
  String get familyMembersBackLabel;

  /// No description provided for @familyMembersHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get familyMembersHelpAction;

  /// No description provided for @familyMembersHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách này chỉ giúp bạn xem thông tin. Mọi thay đổi về quyền đều có bước riêng để kiểm tra trước.'**
  String get familyMembersHelpMessage;

  /// No description provided for @familyMembersDetailsUnavailableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin chi tiết sẽ được mở ở bước quản lý thành viên tiếp theo.'**
  String get familyMembersDetailsUnavailableMessage;

  /// No description provided for @familyMembersStageLabel.
  ///
  /// In vi, this message translates to:
  /// **'Minh họa những người lớn cùng tham gia một gia đình'**
  String get familyMembersStageLabel;

  /// No description provided for @familyMembersDefaultOverline.
  ///
  /// In vi, this message translates to:
  /// **'VÒNG CHĂM SÓC RÕ RÀNG'**
  String get familyMembersDefaultOverline;

  /// No description provided for @familyMembersDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ai đang ở trong gia đình?'**
  String get familyMembersDefaultTitle;

  /// No description provided for @familyMembersDefaultMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi người lớn dùng tài khoản riêng. Bạn có thể xem ai đang tham gia và lời mời nào còn chờ.'**
  String get familyMembersDefaultMessage;

  /// No description provided for @familyMembersLoadingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG CẬP NHẬT'**
  String get familyMembersLoadingOverline;

  /// No description provided for @familyMembersLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang lấy danh sách mới nhất'**
  String get familyMembersLoadingTitle;

  /// No description provided for @familyMembersLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin gia đình sẽ xuất hiện sau khi được xác nhận.'**
  String get familyMembersLoadingMessage;

  /// No description provided for @familyMembersEmptyOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHƯA CÓ LỜI MỜI ĐANG CHỜ'**
  String get familyMembersEmptyOverline;

  /// No description provided for @familyMembersEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Những người đang tham gia vẫn giữ nguyên. Bạn có thể mời thêm một người lớn khi cần.'**
  String get familyMembersEmptyMessage;

  /// No description provided for @familyMembersSuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'LỜI MỜI ĐÃ ĐƯỢC THÊM'**
  String get familyMembersSuccessOverline;

  /// No description provided for @familyMembersSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời đang chờ trả lời'**
  String get familyMembersSuccessTitle;

  /// No description provided for @familyMembersSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời mới đã được ghi nhận. Người nhận chưa có quyền trước khi đồng ý.'**
  String get familyMembersSuccessMessage;

  /// No description provided for @familyMembersRecoverableOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHƯA CẬP NHẬT ĐƯỢC'**
  String get familyMembersRecoverableOverline;

  /// No description provided for @familyMembersRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang hiển thị thông tin đã lưu'**
  String get familyMembersRecoverableTitle;

  /// No description provided for @familyMembersRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách mới nhất chưa tải được. Bạn có thể xem bản đã lưu và thử lại.'**
  String get familyMembersRecoverableMessage;

  /// No description provided for @familyMembersBlockingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ DỪNG AN TOÀN'**
  String get familyMembersBlockingOverline;

  /// No description provided for @familyMembersBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể hiển thị danh sách'**
  String get familyMembersBlockingTitle;

  /// No description provided for @familyMembersBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin cần thiết chưa thể được xác nhận đầy đủ. Không có dữ liệu gia đình nào được hiển thị.'**
  String get familyMembersBlockingMessage;

  /// No description provided for @familyMembersOfflineOverline.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG CÓ KẾT NỐI MẠNG'**
  String get familyMembersOfflineOverline;

  /// No description provided for @familyMembersOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối lại để quản lý thành viên'**
  String get familyMembersOfflineTitle;

  /// No description provided for @familyMembersOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể xem bản đã lưu gần nhất, nhưng chưa thể mở các bước thay đổi.'**
  String get familyMembersOfflineMessage;

  /// No description provided for @familyMembersDeniedOverline.
  ///
  /// In vi, this message translates to:
  /// **'THÔNG TIN GIA ĐÌNH ĐƯỢC BẢO VỆ'**
  String get familyMembersDeniedOverline;

  /// No description provided for @familyMembersDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa thể xem danh sách này'**
  String get familyMembersDeniedTitle;

  /// No description provided for @familyMembersDeniedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Quyền hiện tại chưa cho phép xem thành viên hoặc lời mời của gia đình này.'**
  String get familyMembersDeniedMessage;

  /// No description provided for @familyMembersExpiredOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN ĐĂNG NHẬP LẠI'**
  String get familyMembersExpiredOverline;

  /// No description provided for @familyMembersExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lần đăng nhập đã hết hạn'**
  String get familyMembersExpiredTitle;

  /// No description provided for @familyMembersExpiredMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại để bảo vệ thông tin thành viên. Không có thay đổi nào được thực hiện.'**
  String get familyMembersExpiredMessage;

  /// No description provided for @familyMembersReadOnlyOverline.
  ///
  /// In vi, this message translates to:
  /// **'THÔNG TIN CỦA BẠN'**
  String get familyMembersReadOnlyOverline;

  /// No description provided for @familyMembersReadOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền của bạn trong gia đình'**
  String get familyMembersReadOnlyTitle;

  /// No description provided for @familyMembersReadOnlyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có thể xem thông tin của chính mình. Danh sách người khác và lời mời được ẩn.'**
  String get familyMembersReadOnlyMessage;

  /// No description provided for @familyMembersReadOnlyAssuranceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang ở chế độ chỉ xem'**
  String get familyMembersReadOnlyAssuranceTitle;

  /// No description provided for @familyMembersReadOnlyAssuranceMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không có hành động quản lý thành viên nào trên màn hình này.'**
  String get familyMembersReadOnlyAssuranceMessage;

  /// No description provided for @familyMembersActiveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang tham gia'**
  String get familyMembersActiveTitle;

  /// No description provided for @familyMembersAdultsLabel.
  ///
  /// In vi, this message translates to:
  /// **'người lớn'**
  String get familyMembersAdultsLabel;

  /// No description provided for @familyMembersPendingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời đang chờ'**
  String get familyMembersPendingTitle;

  /// No description provided for @familyMembersInvitationsLabel.
  ///
  /// In vi, this message translates to:
  /// **'lời mời'**
  String get familyMembersInvitationsLabel;

  /// No description provided for @familyMembersPendingEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lời mời đang chờ'**
  String get familyMembersPendingEmptyTitle;

  /// No description provided for @familyMembersPendingEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không có ai đang chờ đồng ý tham gia.'**
  String get familyMembersPendingEmptyMessage;

  /// No description provided for @familyMembersActiveStatus.
  ///
  /// In vi, this message translates to:
  /// **'Đang tham gia'**
  String get familyMembersActiveStatus;

  /// No description provided for @familyMembersPendingStatus.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ'**
  String get familyMembersPendingStatus;

  /// No description provided for @familyMembersViewAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem'**
  String get familyMembersViewAction;

  /// No description provided for @familyMembersCurrentAccountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get familyMembersCurrentAccountLabel;

  /// No description provided for @familyMembersRespondByLabel.
  ///
  /// In vi, this message translates to:
  /// **'Có thể trả lời trước'**
  String get familyMembersRespondByLabel;

  /// No description provided for @familyMembersOwnerRole.
  ///
  /// In vi, this message translates to:
  /// **'Chủ gia đình'**
  String get familyMembersOwnerRole;

  /// No description provided for @familyMembersAdminRole.
  ///
  /// In vi, this message translates to:
  /// **'Đồng quản lý'**
  String get familyMembersAdminRole;

  /// No description provided for @familyMembersCaregiverRole.
  ///
  /// In vi, this message translates to:
  /// **'Người chăm sóc'**
  String get familyMembersCaregiverRole;

  /// No description provided for @familyMembersOwnerDescription.
  ///
  /// In vi, this message translates to:
  /// **'Chủ gia đình · Quản lý không gian và thành viên'**
  String get familyMembersOwnerDescription;

  /// No description provided for @familyMembersAdminDescription.
  ///
  /// In vi, this message translates to:
  /// **'Đồng quản lý · Quản lý thành viên và hồ sơ'**
  String get familyMembersAdminDescription;

  /// No description provided for @familyMembersCaregiverDescription.
  ///
  /// In vi, this message translates to:
  /// **'Người chăm sóc · Dùng những hồ sơ được chia sẻ'**
  String get familyMembersCaregiverDescription;

  /// No description provided for @familyMembersUpdatedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách đã được cập nhật'**
  String get familyMembersUpdatedTitle;

  /// No description provided for @familyMembersUpdatedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mọi thay đổi đều cần được ghi nhận trước khi quyền có hiệu lực. Cập nhật lúc'**
  String get familyMembersUpdatedMessage;

  /// No description provided for @familyMembersPendingAccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Người được mời chưa có quyền truy cập'**
  String get familyMembersPendingAccessTitle;

  /// No description provided for @familyMembersPendingAccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Quyền chỉ có hiệu lực sau khi người nhận đồng ý. Cập nhật lúc'**
  String get familyMembersPendingAccessMessage;

  /// No description provided for @familyMembersSavedCopyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đây là bản đã lưu gần nhất'**
  String get familyMembersSavedCopyTitle;

  /// No description provided for @familyMembersSavedCopyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không thể dùng bản này để thay đổi quyền. Cập nhật lúc'**
  String get familyMembersSavedCopyMessage;

  /// No description provided for @familyMembersNoChangeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có quyền hoặc lời mời nào được thay đổi'**
  String get familyMembersNoChangeTitle;

  /// No description provided for @familyMembersNoChangeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại hoặc thử tiếp khi thông tin đã được xác nhận.'**
  String get familyMembersNoChangeMessage;

  /// No description provided for @familyMembersInviteAction.
  ///
  /// In vi, this message translates to:
  /// **'Mời người lớn'**
  String get familyMembersInviteAction;

  /// No description provided for @familyMembersInviteAnotherAction.
  ///
  /// In vi, this message translates to:
  /// **'Mời người khác'**
  String get familyMembersInviteAnotherAction;

  /// No description provided for @familyMembersLoadingAction.
  ///
  /// In vi, this message translates to:
  /// **'Đang cập nhật'**
  String get familyMembersLoadingAction;

  /// No description provided for @familyMembersRetryAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get familyMembersRetryAction;

  /// No description provided for @familyMembersReconnectAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử kết nối lại'**
  String get familyMembersReconnectAction;

  /// No description provided for @familyMembersSignInAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại'**
  String get familyMembersSignInAction;

  /// No description provided for @familyMembersBackAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get familyMembersBackAction;

  /// No description provided for @familyMembersAccountSeparationNote.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi người lớn sử dụng tài khoản riêng.'**
  String get familyMembersAccountSeparationNote;

  /// No description provided for @caregiverChildAccessDevelopmentAction.
  ///
  /// In vi, this message translates to:
  /// **'Mở quyền xem hồ sơ trẻ'**
  String get caregiverChildAccessDevelopmentAction;

  /// No description provided for @caregiverChildAccessBackLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại khu vực gia đình'**
  String get caregiverChildAccessBackLabel;

  /// No description provided for @caregiverChildAccessHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get caregiverChildAccessHelpAction;

  /// No description provided for @caregiverChildAccessHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chọn riêng từng hồ sơ trẻ mà người chăm sóc được xem. Quyền hiện tại chỉ đổi sau khi bạn xác nhận và lưu.'**
  String get caregiverChildAccessHelpMessage;

  /// No description provided for @caregiverChildAccessStageLabel.
  ///
  /// In vi, this message translates to:
  /// **'Minh họa một người chăm sóc kết nối với những hồ sơ trẻ được chia sẻ'**
  String get caregiverChildAccessStageLabel;

  /// No description provided for @caregiverChildAccessDefaultOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHIA SẺ CÓ CHỦ ĐÍCH'**
  String get caregiverChildAccessDefaultOverline;

  /// No description provided for @caregiverChildAccessDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'{caregiverName} được xem hồ sơ nào?'**
  String caregiverChildAccessDefaultTitle(String caregiverName);

  /// No description provided for @caregiverChildAccessDefaultMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chọn từng hồ sơ trẻ phù hợp. Những hồ sơ không được chọn vẫn giữ riêng tư.'**
  String get caregiverChildAccessDefaultMessage;

  /// No description provided for @caregiverChildAccessLoadingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG CẬP NHẬT'**
  String get caregiverChildAccessLoadingOverline;

  /// No description provided for @caregiverChildAccessLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang lấy danh sách mới nhất'**
  String get caregiverChildAccessLoadingTitle;

  /// No description provided for @caregiverChildAccessLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có thể chọn sau khi hồ sơ và quyền hiện tại được xác nhận.'**
  String get caregiverChildAccessLoadingMessage;

  /// No description provided for @caregiverChildAccessEmptyOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHƯA CÓ HỒ SƠ TRẺ'**
  String get caregiverChildAccessEmptyOverline;

  /// No description provided for @caregiverChildAccessEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo hồ sơ trước khi chia sẻ'**
  String get caregiverChildAccessEmptyTitle;

  /// No description provided for @caregiverChildAccessEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hồ sơ trẻ nào để chọn. Quyền của người chăm sóc chưa thay đổi.'**
  String get caregiverChildAccessEmptyMessage;

  /// No description provided for @caregiverChildAccessSuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'THAY ĐỔI ĐÃ ĐƯỢC LƯU'**
  String get caregiverChildAccessSuccessOverline;

  /// No description provided for @caregiverChildAccessSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ được xem đã được cập nhật'**
  String get caregiverChildAccessSuccessTitle;

  /// No description provided for @caregiverChildAccessSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'{caregiverName} hiện được xem {selectedCount} hồ sơ.'**
  String caregiverChildAccessSuccessMessage(
    String caregiverName,
    int selectedCount,
  );

  /// No description provided for @caregiverChildAccessRecoverableOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHƯA LƯU ĐƯỢC'**
  String get caregiverChildAccessRecoverableOverline;

  /// No description provided for @caregiverChildAccessRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách cần được tải lại'**
  String get caregiverChildAccessRecoverableTitle;

  /// No description provided for @caregiverChildAccessRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách vừa thay đổi hoặc chưa tải được. Lựa chọn vừa rồi chưa được lưu và quyền hiện tại giữ nguyên.'**
  String get caregiverChildAccessRecoverableMessage;

  /// No description provided for @caregiverChildAccessBlockingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ DỪNG AN TOÀN'**
  String get caregiverChildAccessBlockingOverline;

  /// No description provided for @caregiverChildAccessBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể quản lý danh sách này'**
  String get caregiverChildAccessBlockingTitle;

  /// No description provided for @caregiverChildAccessBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin cần thiết chưa thể được xác nhận đầy đủ. Không có thay đổi nào được thực hiện.'**
  String get caregiverChildAccessBlockingMessage;

  /// No description provided for @caregiverChildAccessOfflineOverline.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG CÓ KẾT NỐI MẠNG'**
  String get caregiverChildAccessOfflineOverline;

  /// No description provided for @caregiverChildAccessOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối lại để lưu thay đổi'**
  String get caregiverChildAccessOfflineTitle;

  /// No description provided for @caregiverChildAccessOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể xem bản đã lưu gần nhất nhưng không thể đổi quyền. Quyền hiện tại giữ nguyên.'**
  String get caregiverChildAccessOfflineMessage;

  /// No description provided for @caregiverChildAccessDeniedOverline.
  ///
  /// In vi, this message translates to:
  /// **'HỒ SƠ TRẺ ĐƯỢC BẢO VỆ'**
  String get caregiverChildAccessDeniedOverline;

  /// No description provided for @caregiverChildAccessDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa thể quản lý danh sách này'**
  String get caregiverChildAccessDeniedTitle;

  /// No description provided for @caregiverChildAccessDeniedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Quyền hiện tại chưa cho phép xem hoặc thay đổi những hồ sơ này.'**
  String get caregiverChildAccessDeniedMessage;

  /// No description provided for @caregiverChildAccessExpiredOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN ĐĂNG NHẬP LẠI'**
  String get caregiverChildAccessExpiredOverline;

  /// No description provided for @caregiverChildAccessExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lần đăng nhập đã hết hạn'**
  String get caregiverChildAccessExpiredTitle;

  /// No description provided for @caregiverChildAccessExpiredMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại để bảo vệ thông tin trẻ. Lựa chọn chưa lưu đã được bỏ và quyền hiện tại giữ nguyên.'**
  String get caregiverChildAccessExpiredMessage;

  /// No description provided for @caregiverChildAccessReadOnlyOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHỈ XEM'**
  String get caregiverChildAccessReadOnlyOverline;

  /// No description provided for @caregiverChildAccessReadOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Những hồ sơ đang được chia sẻ'**
  String get caregiverChildAccessReadOnlyTitle;

  /// No description provided for @caregiverChildAccessReadOnlyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể xem lựa chọn hiện tại nhưng chưa thể thay đổi quyền trên màn hình này.'**
  String get caregiverChildAccessReadOnlyMessage;

  /// No description provided for @caregiverChildAccessConfirmationOverline.
  ///
  /// In vi, this message translates to:
  /// **'KIỂM TRA TRƯỚC KHI LƯU'**
  String get caregiverChildAccessConfirmationOverline;

  /// No description provided for @caregiverChildAccessConfirmationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra thay đổi cho {caregiverName}'**
  String caregiverChildAccessConfirmationTitle(String caregiverName);

  /// No description provided for @caregiverChildAccessConfirmationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại để chắc chắn người chăm sóc chỉ thấy những hồ sơ bạn đã chọn.'**
  String get caregiverChildAccessConfirmationMessage;

  /// No description provided for @caregiverChildAccessCaregiverLabel.
  ///
  /// In vi, this message translates to:
  /// **'Người chăm sóc'**
  String get caregiverChildAccessCaregiverLabel;

  /// No description provided for @caregiverChildAccessActiveStatus.
  ///
  /// In vi, this message translates to:
  /// **'Đang tham gia'**
  String get caregiverChildAccessActiveStatus;

  /// No description provided for @caregiverChildAccessProfilesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ trẻ'**
  String get caregiverChildAccessProfilesTitle;

  /// No description provided for @caregiverChildAccessUnnamedProfileLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ trẻ chưa đặt tên'**
  String get caregiverChildAccessUnnamedProfileLabel;

  /// No description provided for @caregiverChildAccessSelectionSummary.
  ///
  /// In vi, this message translates to:
  /// **'Đang chọn {selectedCount} trong {totalCount} hồ sơ'**
  String caregiverChildAccessSelectionSummary(
    int selectedCount,
    int totalCount,
  );

  /// No description provided for @caregiverChildAccessSelectionAssurance.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ những lựa chọn bạn lưu mới có hiệu lực.'**
  String get caregiverChildAccessSelectionAssurance;

  /// No description provided for @caregiverChildAccessSavedAssurance.
  ///
  /// In vi, this message translates to:
  /// **'Quyền mới đã có hiệu lực. Những hồ sơ không được chọn vẫn giữ riêng tư.'**
  String get caregiverChildAccessSavedAssurance;

  /// No description provided for @caregiverChildAccessOfflineAssurance.
  ///
  /// In vi, this message translates to:
  /// **'Đây là bản đã lưu gần nhất và không thể dùng để thay đổi quyền.'**
  String get caregiverChildAccessOfflineAssurance;

  /// No description provided for @caregiverChildAccessReadOnlyAssurance.
  ///
  /// In vi, this message translates to:
  /// **'Không có hành động thay đổi quyền trên màn hình này.'**
  String get caregiverChildAccessReadOnlyAssurance;

  /// No description provided for @caregiverChildAccessAddedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sẽ được chia sẻ'**
  String get caregiverChildAccessAddedTitle;

  /// No description provided for @caregiverChildAccessRemovedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sẽ giữ riêng tư'**
  String get caregiverChildAccessRemovedTitle;

  /// No description provided for @caregiverChildAccessUnchangedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Vẫn được chia sẻ'**
  String get caregiverChildAccessUnchangedTitle;

  /// No description provided for @caregiverChildAccessNoProfilesLabel.
  ///
  /// In vi, this message translates to:
  /// **'Không có hồ sơ'**
  String get caregiverChildAccessNoProfilesLabel;

  /// No description provided for @caregiverChildAccessProfileDescription.
  ///
  /// In vi, this message translates to:
  /// **'{ageBand} · {language}'**
  String caregiverChildAccessProfileDescription(
    String ageBand,
    String language,
  );

  /// No description provided for @caregiverChildAccessAgeZeroToFiveMonths.
  ///
  /// In vi, this message translates to:
  /// **'0–5 tháng'**
  String get caregiverChildAccessAgeZeroToFiveMonths;

  /// No description provided for @caregiverChildAccessAgeSixToElevenMonths.
  ///
  /// In vi, this message translates to:
  /// **'6–11 tháng'**
  String get caregiverChildAccessAgeSixToElevenMonths;

  /// No description provided for @caregiverChildAccessAgeTwelveToSeventeenMonths.
  ///
  /// In vi, this message translates to:
  /// **'12–17 tháng'**
  String get caregiverChildAccessAgeTwelveToSeventeenMonths;

  /// No description provided for @caregiverChildAccessAgeEighteenToTwentyThreeMonths.
  ///
  /// In vi, this message translates to:
  /// **'18–23 tháng'**
  String get caregiverChildAccessAgeEighteenToTwentyThreeMonths;

  /// No description provided for @caregiverChildAccessAgeTwentyFourToThirtyFiveMonths.
  ///
  /// In vi, this message translates to:
  /// **'24–35 tháng'**
  String get caregiverChildAccessAgeTwentyFourToThirtyFiveMonths;

  /// No description provided for @caregiverChildAccessAgeThirtySixToFortySevenMonths.
  ///
  /// In vi, this message translates to:
  /// **'36–47 tháng'**
  String get caregiverChildAccessAgeThirtySixToFortySevenMonths;

  /// No description provided for @caregiverChildAccessAgeFortyEightToFiftyNineMonths.
  ///
  /// In vi, this message translates to:
  /// **'48–59 tháng'**
  String get caregiverChildAccessAgeFortyEightToFiftyNineMonths;

  /// No description provided for @caregiverChildAccessLanguageVietnamese.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get caregiverChildAccessLanguageVietnamese;

  /// No description provided for @caregiverChildAccessLanguageBridge.
  ///
  /// In vi, this message translates to:
  /// **'Việt–Anh'**
  String get caregiverChildAccessLanguageBridge;

  /// No description provided for @caregiverChildAccessLanguageEnglish.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Anh'**
  String get caregiverChildAccessLanguageEnglish;

  /// No description provided for @caregiverChildAccessReviewAction.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thay đổi'**
  String get caregiverChildAccessReviewAction;

  /// No description provided for @caregiverChildAccessConfirmAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận và lưu'**
  String get caregiverChildAccessConfirmAction;

  /// No description provided for @caregiverChildAccessSavingAction.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu'**
  String get caregiverChildAccessSavingAction;

  /// No description provided for @caregiverChildAccessLoadingAction.
  ///
  /// In vi, this message translates to:
  /// **'Đang cập nhật'**
  String get caregiverChildAccessLoadingAction;

  /// No description provided for @caregiverChildAccessCreateProfileAction.
  ///
  /// In vi, this message translates to:
  /// **'Tạo hồ sơ cho bé'**
  String get caregiverChildAccessCreateProfileAction;

  /// No description provided for @caregiverChildAccessCreateProfileUnavailableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bước tạo hồ sơ trẻ sẽ được mở khi màn quản lý hồ sơ được nối vào luồng này.'**
  String get caregiverChildAccessCreateProfileUnavailableMessage;

  /// No description provided for @caregiverChildAccessReloadAction.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại danh sách'**
  String get caregiverChildAccessReloadAction;

  /// No description provided for @caregiverChildAccessReconnectAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử kết nối lại'**
  String get caregiverChildAccessReconnectAction;

  /// No description provided for @caregiverChildAccessBackAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get caregiverChildAccessBackAction;

  /// No description provided for @caregiverChildAccessCancelAction.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get caregiverChildAccessCancelAction;

  /// No description provided for @caregiverChildAccessEditAction.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh lại'**
  String get caregiverChildAccessEditAction;

  /// No description provided for @caregiverChildAccessDoneAction.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get caregiverChildAccessDoneAction;

  /// No description provided for @caregiverChildAccessReviewAgainAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại'**
  String get caregiverChildAccessReviewAgainAction;

  /// No description provided for @caregiverChildAccessSignInAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại'**
  String get caregiverChildAccessSignInAction;

  /// No description provided for @caregiverChildAccessAuthenticateAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh để tiếp tục'**
  String get caregiverChildAccessAuthenticateAction;

  /// No description provided for @childProfileCreationDevelopmentAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử tạo hồ sơ cho bé'**
  String get childProfileCreationDevelopmentAction;

  /// No description provided for @childProfileCreationBackLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại không gian gia đình'**
  String get childProfileCreationBackLabel;

  /// No description provided for @childProfileCreationHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get childProfileCreationHelpAction;

  /// No description provided for @childProfileCreationHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chọn nhóm tuổi và ngôn ngữ. Tên gọi ở nhà không bắt buộc và bé không có tài khoản đăng nhập riêng.'**
  String get childProfileCreationHelpMessage;

  /// No description provided for @childProfileCreationStageLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin tối thiểu cho bé'**
  String get childProfileCreationStageLabel;

  /// No description provided for @childProfileCreationIllustrationLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng hồ sơ trẻ'**
  String get childProfileCreationIllustrationLabel;

  /// No description provided for @childProfileCreationDefaultOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHỈ ĐIỀU CẦN THIẾT'**
  String get childProfileCreationDefaultOverline;

  /// No description provided for @childProfileCreationDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo hồ sơ cho bé'**
  String get childProfileCreationDefaultTitle;

  /// No description provided for @childProfileCreationDefaultMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chọn nhóm tuổi và ngôn ngữ để nội dung được trình bày phù hợp. Tên gọi ở nhà là tùy chọn.'**
  String get childProfileCreationDefaultMessage;

  /// No description provided for @childProfileCreationLoadingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG TẠO HỒ SƠ'**
  String get childProfileCreationLoadingOverline;

  /// No description provided for @childProfileCreationLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu thông tin cho bé'**
  String get childProfileCreationLoadingTitle;

  /// No description provided for @childProfileCreationLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin đang được gửi. Bạn có thể chờ trong giây lát.'**
  String get childProfileCreationLoadingMessage;

  /// No description provided for @childProfileCreationSuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'HỒ SƠ ĐÃ SẴN SÀNG'**
  String get childProfileCreationSuccessOverline;

  /// No description provided for @childProfileCreationSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo hồ sơ cho {nickname}'**
  String childProfileCreationSuccessTitle(String nickname);

  /// No description provided for @childProfileCreationSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm tuổi và ngôn ngữ đã được lưu để trình bày nội dung phù hợp.'**
  String get childProfileCreationSuccessMessage;

  /// No description provided for @childProfileCreationRecoverableOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN KIỂM TRA LẠI'**
  String get childProfileCreationRecoverableOverline;

  /// No description provided for @childProfileCreationRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể xác nhận kết quả'**
  String get childProfileCreationRecoverableTitle;

  /// No description provided for @childProfileCreationRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra các lựa chọn rồi thử lại. Hồ sơ chưa được xác nhận là đã tạo.'**
  String get childProfileCreationRecoverableMessage;

  /// No description provided for @childProfileCreationMinimumOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN THÊM THÔNG TIN'**
  String get childProfileCreationMinimumOverline;

  /// No description provided for @childProfileCreationMinimumTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chọn nhóm tuổi và ngôn ngữ'**
  String get childProfileCreationMinimumTitle;

  /// No description provided for @childProfileCreationMinimumMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hai lựa chọn này giúp trình bày nội dung phù hợp. Tên gọi ở nhà vẫn không bắt buộc.'**
  String get childProfileCreationMinimumMessage;

  /// No description provided for @childProfileCreationBlockingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ DỪNG AN TOÀN'**
  String get childProfileCreationBlockingOverline;

  /// No description provided for @childProfileCreationBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tạo hồ sơ lúc này'**
  String get childProfileCreationBlockingTitle;

  /// No description provided for @childProfileCreationBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi đã dừng trước khi lưu, nên chưa có hồ sơ nào được tạo.'**
  String get childProfileCreationBlockingMessage;

  /// No description provided for @childProfileCreationOfflineOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHƯA CÓ KẾT NỐI MẠNG'**
  String get childProfileCreationOfflineOverline;

  /// No description provided for @childProfileCreationOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối lại để tạo hồ sơ'**
  String get childProfileCreationOfflineTitle;

  /// No description provided for @childProfileCreationOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin bạn vừa chọn chưa được gửi. Kết nối lại rồi thử tiếp.'**
  String get childProfileCreationOfflineMessage;

  /// No description provided for @childProfileCreationDeniedOverline.
  ///
  /// In vi, this message translates to:
  /// **'QUYỀN CỦA BẠN CHƯA PHÙ HỢP'**
  String get childProfileCreationDeniedOverline;

  /// No description provided for @childProfileCreationDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa thể tạo hồ sơ'**
  String get childProfileCreationDeniedTitle;

  /// No description provided for @childProfileCreationDeniedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Quyền của bạn trong gia đình này không cho phép thêm hoặc thay đổi hồ sơ trẻ.'**
  String get childProfileCreationDeniedMessage;

  /// No description provided for @childProfileCreationExpiredOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐĂNG NHẬP LẠI ĐỂ TIẾP TỤC'**
  String get childProfileCreationExpiredOverline;

  /// No description provided for @childProfileCreationExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lần đăng nhập đã hết hạn'**
  String get childProfileCreationExpiredTitle;

  /// No description provided for @childProfileCreationExpiredMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại để bảo vệ thông tin gia đình rồi tạo hồ sơ từ đầu.'**
  String get childProfileCreationExpiredMessage;

  /// No description provided for @childProfileCreationConfirmationOverline.
  ///
  /// In vi, this message translates to:
  /// **'KIỂM TRA TRƯỚC KHI TẠO'**
  String get childProfileCreationConfirmationOverline;

  /// No description provided for @childProfileCreationConfirmationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin này đã đúng chưa?'**
  String get childProfileCreationConfirmationTitle;

  /// No description provided for @childProfileCreationConfirmationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ sẽ dùng ba thông tin dưới đây. Bé vẫn không có tài khoản đăng nhập riêng.'**
  String get childProfileCreationConfirmationMessage;

  /// No description provided for @childProfileCreationNicknameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên gọi ở nhà'**
  String get childProfileCreationNicknameLabel;

  /// No description provided for @childProfileCreationOptionalLabel.
  ///
  /// In vi, this message translates to:
  /// **'Không bắt buộc'**
  String get childProfileCreationOptionalLabel;

  /// No description provided for @childProfileCreationNicknameHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Mây'**
  String get childProfileCreationNicknameHint;

  /// No description provided for @childProfileCreationNicknameHelper.
  ///
  /// In vi, this message translates to:
  /// **'Dùng để người lớn dễ nhận ra hồ sơ.'**
  String get childProfileCreationNicknameHelper;

  /// No description provided for @childProfileCreationNicknameTooLong.
  ///
  /// In vi, this message translates to:
  /// **'Tên gọi ở nhà không được dài quá 80 ký tự.'**
  String get childProfileCreationNicknameTooLong;

  /// No description provided for @childProfileCreationAgeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm tuổi'**
  String get childProfileCreationAgeLabel;

  /// No description provided for @childProfileCreationAgeHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn nhóm tuổi'**
  String get childProfileCreationAgeHint;

  /// No description provided for @childProfileCreationAgeHelper.
  ///
  /// In vi, this message translates to:
  /// **'Không cần ngày sinh chính xác.'**
  String get childProfileCreationAgeHelper;

  /// No description provided for @childProfileCreationAgeRequired.
  ///
  /// In vi, this message translates to:
  /// **'Hãy chọn nhóm tuổi để tiếp tục.'**
  String get childProfileCreationAgeRequired;

  /// No description provided for @childProfileCreationAgeZeroToFiveMonths.
  ///
  /// In vi, this message translates to:
  /// **'0–5 tháng'**
  String get childProfileCreationAgeZeroToFiveMonths;

  /// No description provided for @childProfileCreationAgeSixToElevenMonths.
  ///
  /// In vi, this message translates to:
  /// **'6–11 tháng'**
  String get childProfileCreationAgeSixToElevenMonths;

  /// No description provided for @childProfileCreationAgeTwelveToSeventeenMonths.
  ///
  /// In vi, this message translates to:
  /// **'12–17 tháng'**
  String get childProfileCreationAgeTwelveToSeventeenMonths;

  /// No description provided for @childProfileCreationAgeEighteenToTwentyThreeMonths.
  ///
  /// In vi, this message translates to:
  /// **'18–23 tháng'**
  String get childProfileCreationAgeEighteenToTwentyThreeMonths;

  /// No description provided for @childProfileCreationAgeTwentyFourToThirtyFiveMonths.
  ///
  /// In vi, this message translates to:
  /// **'24–35 tháng'**
  String get childProfileCreationAgeTwentyFourToThirtyFiveMonths;

  /// No description provided for @childProfileCreationAgeThirtySixToFortySevenMonths.
  ///
  /// In vi, this message translates to:
  /// **'36–47 tháng'**
  String get childProfileCreationAgeThirtySixToFortySevenMonths;

  /// No description provided for @childProfileCreationAgeFortyEightToFiftyNineMonths.
  ///
  /// In vi, this message translates to:
  /// **'48–59 tháng'**
  String get childProfileCreationAgeFortyEightToFiftyNineMonths;

  /// No description provided for @childProfileCreationLanguageLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get childProfileCreationLanguageLabel;

  /// No description provided for @childProfileCreationLanguageVietnamese.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get childProfileCreationLanguageVietnamese;

  /// No description provided for @childProfileCreationLanguageVietnameseDescription.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung bằng tiếng Việt'**
  String get childProfileCreationLanguageVietnameseDescription;

  /// No description provided for @childProfileCreationLanguageBridge.
  ///
  /// In vi, this message translates to:
  /// **'Việt + Anh'**
  String get childProfileCreationLanguageBridge;

  /// No description provided for @childProfileCreationLanguageBridgeDescription.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt dẫn dắt, thêm tiếng Anh'**
  String get childProfileCreationLanguageBridgeDescription;

  /// No description provided for @childProfileCreationLanguageEnglish.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Anh'**
  String get childProfileCreationLanguageEnglish;

  /// No description provided for @childProfileCreationLanguageEnglishDescription.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung bằng tiếng Anh'**
  String get childProfileCreationLanguageEnglishDescription;

  /// No description provided for @childProfileCreationLanguageRequired.
  ///
  /// In vi, this message translates to:
  /// **'Hãy chọn ngôn ngữ để tiếp tục.'**
  String get childProfileCreationLanguageRequired;

  /// No description provided for @childProfileCreationSummaryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin hồ sơ cho bé'**
  String get childProfileCreationSummaryLabel;

  /// No description provided for @childProfileCreationNoNickname.
  ///
  /// In vi, this message translates to:
  /// **'Không dùng tên gọi'**
  String get childProfileCreationNoNickname;

  /// No description provided for @childProfileCreationGenericChildName.
  ///
  /// In vi, this message translates to:
  /// **'bé'**
  String get childProfileCreationGenericChildName;

  /// No description provided for @childProfileCreationPrivacyLine.
  ///
  /// In vi, this message translates to:
  /// **'Không yêu cầu ngày sinh chính xác, ảnh hoặc giọng nói.'**
  String get childProfileCreationPrivacyLine;

  /// No description provided for @childProfileCreationDefaultNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông tin nào được lưu'**
  String get childProfileCreationDefaultNoticeTitle;

  /// No description provided for @childProfileCreationDefaultNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể để sau và quay lại khi thuận tiện.'**
  String get childProfileCreationDefaultNoticeMessage;

  /// No description provided for @childProfileCreationLoadingNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo hồ sơ'**
  String get childProfileCreationLoadingNoticeTitle;

  /// No description provided for @childProfileCreationLoadingNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ chỉ xuất hiện sau khi việc lưu hoàn tất.'**
  String get childProfileCreationLoadingNoticeMessage;

  /// No description provided for @childProfileCreationSuccessNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ đã được tạo'**
  String get childProfileCreationSuccessNoticeTitle;

  /// No description provided for @childProfileCreationSuccessNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không có tài khoản đăng nhập riêng nào được tạo cho bé.'**
  String get childProfileCreationSuccessNoticeMessage;

  /// No description provided for @childProfileCreationRecoverableNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ chưa được xác nhận'**
  String get childProfileCreationRecoverableNoticeTitle;

  /// No description provided for @childProfileCreationRecoverableNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại với cùng thông tin để kiểm tra kết quả, không tạo yêu cầu mới.'**
  String get childProfileCreationRecoverableNoticeMessage;

  /// No description provided for @childProfileCreationBlockingNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin chưa được lưu'**
  String get childProfileCreationBlockingNoticeTitle;

  /// No description provided for @childProfileCreationBlockingNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Các hồ sơ hiện có của gia đình vẫn giữ nguyên.'**
  String get childProfileCreationBlockingNoticeMessage;

  /// No description provided for @childProfileCreationOfflineNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ chưa được tạo'**
  String get childProfileCreationOfflineNoticeTitle;

  /// No description provided for @childProfileCreationOfflineNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tên gọi, nhóm tuổi và ngôn ngữ mới chỉ hiển thị trên màn này.'**
  String get childProfileCreationOfflineNoticeMessage;

  /// No description provided for @childProfileCreationDeniedNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có hồ sơ nào được tạo'**
  String get childProfileCreationDeniedNoticeTitle;

  /// No description provided for @childProfileCreationDeniedNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại hoặc nhờ người quản lý gia đình hỗ trợ.'**
  String get childProfileCreationDeniedNoticeMessage;

  /// No description provided for @childProfileCreationExpiredNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ chưa được tạo'**
  String get childProfileCreationExpiredNoticeTitle;

  /// No description provided for @childProfileCreationExpiredNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin vừa nhập chưa được gửi hoặc lưu.'**
  String get childProfileCreationExpiredNoticeMessage;

  /// No description provided for @childProfileCreationConfirmationNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có gì được lưu'**
  String get childProfileCreationConfirmationNoticeTitle;

  /// No description provided for @childProfileCreationConfirmationNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ khi bạn chọn Tạo hồ sơ, thông tin mới được gửi.'**
  String get childProfileCreationConfirmationNoticeMessage;

  /// No description provided for @childProfileCreationReducedMotionNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã giảm chuyển động không cần thiết'**
  String get childProfileCreationReducedMotionNoticeTitle;

  /// No description provided for @childProfileCreationReducedMotionNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung và các lựa chọn vẫn giữ nguyên.'**
  String get childProfileCreationReducedMotionNoticeMessage;

  /// No description provided for @childProfileCreationLargeTextNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu thông tin'**
  String get childProfileCreationLargeTextNoticeTitle;

  /// No description provided for @childProfileCreationLargeTextNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể cuộn để xem đầy đủ.'**
  String get childProfileCreationLargeTextNoticeMessage;

  /// No description provided for @childProfileCreationCreateAction.
  ///
  /// In vi, this message translates to:
  /// **'Tạo hồ sơ'**
  String get childProfileCreationCreateAction;

  /// No description provided for @childProfileCreationCreatingAction.
  ///
  /// In vi, this message translates to:
  /// **'Đang tạo hồ sơ'**
  String get childProfileCreationCreatingAction;

  /// No description provided for @childProfileCreationContinueAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get childProfileCreationContinueAction;

  /// No description provided for @childProfileCreationHouseholdAction.
  ///
  /// In vi, this message translates to:
  /// **'Về không gian gia đình'**
  String get childProfileCreationHouseholdAction;

  /// No description provided for @childProfileCreationLaterAction.
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get childProfileCreationLaterAction;

  /// No description provided for @childProfileCreationEditAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại chỉnh sửa'**
  String get childProfileCreationEditAction;

  /// No description provided for @childProfileCreationRetryAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get childProfileCreationRetryAction;

  /// No description provided for @childProfileCreationReconnectAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử kết nối lại'**
  String get childProfileCreationReconnectAction;

  /// No description provided for @childProfileCreationSignInAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại'**
  String get childProfileCreationSignInAction;

  /// No description provided for @childProfileCreationBackAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get childProfileCreationBackAction;

  /// No description provided for @childProfileCreationNoAccountFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bé không có tài khoản đăng nhập riêng.'**
  String get childProfileCreationNoAccountFootnote;

  /// No description provided for @childProfileCreationSuccessFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể xem lại hồ sơ trong phần gia đình.'**
  String get childProfileCreationSuccessFootnote;

  /// No description provided for @childProfileCreationSafeFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại tạo hồ sơ sau.'**
  String get childProfileCreationSafeFootnote;

  /// No description provided for @childProfileManagementDevelopmentAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử quản lý hồ sơ của bé'**
  String get childProfileManagementDevelopmentAction;

  /// No description provided for @childProfileManagementBackLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại không gian gia đình'**
  String get childProfileManagementBackLabel;

  /// No description provided for @childProfileManagementHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get childProfileManagementHelpAction;

  /// No description provided for @childProfileManagementHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể sửa thông tin tối thiểu hoặc lưu trữ hồ sơ. Lưu trữ không phải là xóa vĩnh viễn.'**
  String get childProfileManagementHelpMessage;

  /// No description provided for @childProfileManagementStageLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý hồ sơ của bé'**
  String get childProfileManagementStageLabel;

  /// No description provided for @childProfileManagementIllustrationLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng quản lý hồ sơ trẻ'**
  String get childProfileManagementIllustrationLabel;

  /// No description provided for @childProfileManagementDefaultOverline.
  ///
  /// In vi, this message translates to:
  /// **'THÔNG TIN ĐANG SỬ DỤNG'**
  String get childProfileManagementDefaultOverline;

  /// No description provided for @childProfileManagementDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem và sửa hồ sơ của bé'**
  String get childProfileManagementDefaultTitle;

  /// No description provided for @childProfileManagementDefaultMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ tên gọi ở nhà, nhóm tuổi và ngôn ngữ được lưu trong hồ sơ này.'**
  String get childProfileManagementDefaultMessage;

  /// No description provided for @childProfileManagementLoadingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG KIỂM TRA HỒ SƠ'**
  String get childProfileManagementLoadingOverline;

  /// No description provided for @childProfileManagementLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải thông tin mới nhất'**
  String get childProfileManagementLoadingTitle;

  /// No description provided for @childProfileManagementLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chờ trong giây lát trước khi thay đổi.'**
  String get childProfileManagementLoadingMessage;

  /// No description provided for @childProfileManagementUpdateConfirmationOverline.
  ///
  /// In vi, this message translates to:
  /// **'KIỂM TRA TRƯỚC KHI LƯU'**
  String get childProfileManagementUpdateConfirmationOverline;

  /// No description provided for @childProfileManagementUpdateConfirmationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Những thay đổi này đã đúng chưa?'**
  String get childProfileManagementUpdateConfirmationTitle;

  /// No description provided for @childProfileManagementUpdateConfirmationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin hiện tại chỉ thay đổi sau khi việc lưu hoàn tất.'**
  String get childProfileManagementUpdateConfirmationMessage;

  /// No description provided for @childProfileManagementUpdateSuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ LƯU THAY ĐỔI'**
  String get childProfileManagementUpdateSuccessOverline;

  /// No description provided for @childProfileManagementUpdateSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ đã được cập nhật'**
  String get childProfileManagementUpdateSuccessTitle;

  /// No description provided for @childProfileManagementUpdateSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tên gọi, nhóm tuổi và ngôn ngữ mới đã sẵn sàng.'**
  String get childProfileManagementUpdateSuccessMessage;

  /// No description provided for @childProfileManagementArchiveConfirmationOverline.
  ///
  /// In vi, this message translates to:
  /// **'XÁC NHẬN LƯU TRỮ'**
  String get childProfileManagementArchiveConfirmationOverline;

  /// No description provided for @childProfileManagementArchiveConfirmationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu trữ hồ sơ này?'**
  String get childProfileManagementArchiveConfirmationTitle;

  /// No description provided for @childProfileManagementArchiveConfirmationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ sẽ ngừng được dùng và người chăm sóc sẽ không còn xem được. Đây không phải là xóa vĩnh viễn.'**
  String get childProfileManagementArchiveConfirmationMessage;

  /// No description provided for @childProfileManagementArchiveSuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ LƯU TRỮ HỒ SƠ'**
  String get childProfileManagementArchiveSuccessOverline;

  /// No description provided for @childProfileManagementArchiveSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ đã ngừng được sử dụng'**
  String get childProfileManagementArchiveSuccessTitle;

  /// No description provided for @childProfileManagementArchiveSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Người chăm sóc không còn xem được hồ sơ này. Lịch sử kiểm tra hệ thống vẫn được giữ.'**
  String get childProfileManagementArchiveSuccessMessage;

  /// No description provided for @childProfileManagementRecoverableOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN KIỂM TRA LẠI'**
  String get childProfileManagementRecoverableOverline;

  /// No description provided for @childProfileManagementRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể xác nhận thay đổi'**
  String get childProfileManagementRecoverableTitle;

  /// No description provided for @childProfileManagementRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại để kiểm tra kết quả. Không tạo một yêu cầu thay đổi khác.'**
  String get childProfileManagementRecoverableMessage;

  /// No description provided for @childProfileManagementStaleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ vừa được thay đổi ở nơi khác'**
  String get childProfileManagementStaleTitle;

  /// No description provided for @childProfileManagementStaleMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại thông tin mới nhất trước khi tiếp tục.'**
  String get childProfileManagementStaleMessage;

  /// No description provided for @childProfileManagementMinimumTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra thông tin cần thiết'**
  String get childProfileManagementMinimumTitle;

  /// No description provided for @childProfileManagementMinimumMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm tuổi và ngôn ngữ cần được chọn. Tên gọi ở nhà vẫn không bắt buộc.'**
  String get childProfileManagementMinimumMessage;

  /// No description provided for @childProfileManagementBlockingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ DỪNG AN TOÀN'**
  String get childProfileManagementBlockingOverline;

  /// No description provided for @childProfileManagementBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể mở hồ sơ lúc này'**
  String get childProfileManagementBlockingTitle;

  /// No description provided for @childProfileManagementBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không có thay đổi mới nào được lưu.'**
  String get childProfileManagementBlockingMessage;

  /// No description provided for @childProfileManagementOfflineOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHƯA CÓ KẾT NỐI MẠNG'**
  String get childProfileManagementOfflineOverline;

  /// No description provided for @childProfileManagementOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối lại để tiếp tục'**
  String get childProfileManagementOfflineTitle;

  /// No description provided for @childProfileManagementOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Các thay đổi trên màn hình chưa được xác nhận là đã lưu.'**
  String get childProfileManagementOfflineMessage;

  /// No description provided for @childProfileManagementDeniedOverline.
  ///
  /// In vi, this message translates to:
  /// **'QUYỀN CỦA BẠN CHƯA PHÙ HỢP'**
  String get childProfileManagementDeniedOverline;

  /// No description provided for @childProfileManagementDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa thể quản lý hồ sơ này'**
  String get childProfileManagementDeniedTitle;

  /// No description provided for @childProfileManagementDeniedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ người quản lý gia đình phù hợp mới có thể sửa hoặc lưu trữ hồ sơ.'**
  String get childProfileManagementDeniedMessage;

  /// No description provided for @childProfileManagementExpiredOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐĂNG NHẬP LẠI ĐỂ TIẾP TỤC'**
  String get childProfileManagementExpiredOverline;

  /// No description provided for @childProfileManagementExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lần đăng nhập đã hết hạn'**
  String get childProfileManagementExpiredTitle;

  /// No description provided for @childProfileManagementExpiredMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại để bảo vệ thông tin gia đình.'**
  String get childProfileManagementExpiredMessage;

  /// No description provided for @childProfileManagementRecentAuthTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lại trước khi lưu trữ'**
  String get childProfileManagementRecentAuthTitle;

  /// No description provided for @childProfileManagementRecentAuthMessage.
  ///
  /// In vi, this message translates to:
  /// **'Lưu trữ ảnh hưởng đến quyền xem của người chăm sóc nên cần xác nhận lại danh tính.'**
  String get childProfileManagementRecentAuthMessage;

  /// No description provided for @childProfileManagementReadOnlyOverline.
  ///
  /// In vi, this message translates to:
  /// **'HỒ SƠ ĐÃ ĐƯỢC LƯU TRỮ'**
  String get childProfileManagementReadOnlyOverline;

  /// No description provided for @childProfileManagementReadOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ này chỉ có thể xem'**
  String get childProfileManagementReadOnlyTitle;

  /// No description provided for @childProfileManagementReadOnlyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ không còn được dùng và không thể chỉnh sửa. Chức năng khôi phục chưa có trong phiên bản này.'**
  String get childProfileManagementReadOnlyMessage;

  /// No description provided for @childProfileManagementSummaryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin hồ sơ trẻ'**
  String get childProfileManagementSummaryLabel;

  /// No description provided for @childProfileManagementDefaultNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ lưu dữ liệu tối thiểu'**
  String get childProfileManagementDefaultNoticeTitle;

  /// No description provided for @childProfileManagementDefaultNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không cần ngày sinh chính xác, ảnh, giọng nói hay tài khoản đăng nhập cho bé.'**
  String get childProfileManagementDefaultNoticeMessage;

  /// No description provided for @childProfileManagementLoadingNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể chỉnh sửa'**
  String get childProfileManagementLoadingNoticeTitle;

  /// No description provided for @childProfileManagementLoadingNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Các nút thay đổi được khóa cho đến khi tải xong.'**
  String get childProfileManagementLoadingNoticeMessage;

  /// No description provided for @childProfileManagementUpdateConfirmationNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có gì thay đổi'**
  String get childProfileManagementUpdateConfirmationNoticeTitle;

  /// No description provided for @childProfileManagementUpdateConfirmationNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chọn Lưu thay đổi để gửi thông tin đã kiểm tra.'**
  String get childProfileManagementUpdateConfirmationNoticeMessage;

  /// No description provided for @childProfileManagementUpdateSuccessNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ các trường đã chọn được cập nhật'**
  String get childProfileManagementUpdateSuccessNoticeTitle;

  /// No description provided for @childProfileManagementUpdateSuccessNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Các quyền gia đình và dữ liệu khác không bị thay đổi.'**
  String get childProfileManagementUpdateSuccessNoticeMessage;

  /// No description provided for @childProfileManagementArchiveConfirmationNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều sẽ xảy ra'**
  String get childProfileManagementArchiveConfirmationNoticeTitle;

  /// No description provided for @childProfileManagementArchiveConfirmationNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ ngừng được dùng; quyền xem của người chăm sóc bị chặn; lịch sử kiểm tra hệ thống không bị xóa.'**
  String get childProfileManagementArchiveConfirmationNoticeMessage;

  /// No description provided for @childProfileManagementArchiveSuccessNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đây không phải là xóa vĩnh viễn'**
  String get childProfileManagementArchiveSuccessNoticeTitle;

  /// No description provided for @childProfileManagementArchiveSuccessNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thời hạn lưu dữ liệu và khả năng khôi phục chưa được cung cấp trong phiên bản này.'**
  String get childProfileManagementArchiveSuccessNoticeMessage;

  /// No description provided for @childProfileManagementRecoverableNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giữ nguyên yêu cầu hiện tại'**
  String get childProfileManagementRecoverableNoticeTitle;

  /// No description provided for @childProfileManagementRecoverableNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại dùng cùng mã an toàn để không lặp thay đổi.'**
  String get childProfileManagementRecoverableNoticeMessage;

  /// No description provided for @childProfileManagementBlockingNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ hiện có chưa bị thay đổi'**
  String get childProfileManagementBlockingNoticeTitle;

  /// No description provided for @childProfileManagementBlockingNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại hoặc nhờ hỗ trợ.'**
  String get childProfileManagementBlockingNoticeMessage;

  /// No description provided for @childProfileManagementOfflineNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu thay đổi khi ngoại tuyến'**
  String get childProfileManagementOfflineNoticeTitle;

  /// No description provided for @childProfileManagementOfflineNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối lại rồi thử tiếp; ứng dụng không xếp hàng thay đổi nhạy cảm.'**
  String get childProfileManagementOfflineNoticeMessage;

  /// No description provided for @childProfileManagementDeniedNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin gia đình được bảo vệ'**
  String get childProfileManagementDeniedNoticeTitle;

  /// No description provided for @childProfileManagementDeniedNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Màn hình không tiết lộ thêm dữ liệu khi quyền truy cập không phù hợp.'**
  String get childProfileManagementDeniedNoticeMessage;

  /// No description provided for @childProfileManagementExpiredNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi chưa được gửi'**
  String get childProfileManagementExpiredNoticeTitle;

  /// No description provided for @childProfileManagementExpiredNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Sau khi đăng nhập lại, hãy mở hồ sơ và kiểm tra thông tin mới nhất.'**
  String get childProfileManagementExpiredNoticeMessage;

  /// No description provided for @childProfileManagementReadOnlyNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có thao tác khôi phục ở đây'**
  String get childProfileManagementReadOnlyNoticeTitle;

  /// No description provided for @childProfileManagementReadOnlyNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng không tự suy đoán thời hạn lưu dữ liệu hoặc điều kiện khôi phục.'**
  String get childProfileManagementReadOnlyNoticeMessage;

  /// No description provided for @childProfileManagementReducedMotionNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã giảm chuyển động không cần thiết'**
  String get childProfileManagementReducedMotionNoticeTitle;

  /// No description provided for @childProfileManagementReducedMotionNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung, quyền và các bước xác nhận vẫn giữ nguyên.'**
  String get childProfileManagementReducedMotionNoticeMessage;

  /// No description provided for @childProfileManagementLargeTextNoticeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mọi nội dung vẫn đầy đủ'**
  String get childProfileManagementLargeTextNoticeTitle;

  /// No description provided for @childProfileManagementLargeTextNoticeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể cuộn để xem và thao tác với cỡ chữ lớn.'**
  String get childProfileManagementLargeTextNoticeMessage;

  /// No description provided for @childProfileManagementReviewAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại thay đổi'**
  String get childProfileManagementReviewAction;

  /// No description provided for @childProfileManagementSaveAction.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thay đổi'**
  String get childProfileManagementSaveAction;

  /// No description provided for @childProfileManagementSavingAction.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu thay đổi'**
  String get childProfileManagementSavingAction;

  /// No description provided for @childProfileManagementArchiveAction.
  ///
  /// In vi, this message translates to:
  /// **'Lưu trữ hồ sơ'**
  String get childProfileManagementArchiveAction;

  /// No description provided for @childProfileManagementConfirmArchiveAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lưu trữ'**
  String get childProfileManagementConfirmArchiveAction;

  /// No description provided for @childProfileManagementArchivingAction.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu trữ'**
  String get childProfileManagementArchivingAction;

  /// No description provided for @childProfileManagementEditAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại chỉnh sửa'**
  String get childProfileManagementEditAction;

  /// No description provided for @childProfileManagementManageMoreAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục quản lý'**
  String get childProfileManagementManageMoreAction;

  /// No description provided for @childProfileManagementDoneAction.
  ///
  /// In vi, this message translates to:
  /// **'Về không gian gia đình'**
  String get childProfileManagementDoneAction;

  /// No description provided for @childProfileManagementRetryAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get childProfileManagementRetryAction;

  /// No description provided for @childProfileManagementReloadAction.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại hồ sơ'**
  String get childProfileManagementReloadAction;

  /// No description provided for @childProfileManagementReconnectAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử kết nối lại'**
  String get childProfileManagementReconnectAction;

  /// No description provided for @childProfileManagementSignInAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại'**
  String get childProfileManagementSignInAction;

  /// No description provided for @childProfileManagementVerifyAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận danh tính'**
  String get childProfileManagementVerifyAction;

  /// No description provided for @childProfileManagementBackAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get childProfileManagementBackAction;

  /// No description provided for @childProfileManagementSafeFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Không có dữ liệu mới nào được thêm ngoài ba trường tối thiểu.'**
  String get childProfileManagementSafeFootnote;

  /// No description provided for @childProfileManagementArchiveFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Không có nút xóa vĩnh viễn hoặc khôi phục trong phiên bản này.'**
  String get childProfileManagementArchiveFootnote;

  /// No description provided for @deviceListDevelopmentAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử danh sách thiết bị'**
  String get deviceListDevelopmentAction;

  /// No description provided for @deviceListBackLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại phần cài đặt'**
  String get deviceListBackLabel;

  /// No description provided for @deviceListHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get deviceListHelpAction;

  /// No description provided for @deviceListHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra tên, nền tảng và lần hoạt động gần đây. Ứng dụng không hiển thị địa chỉ mạng hoặc vị trí chính xác.'**
  String get deviceListHelpMessage;

  /// No description provided for @deviceListIllustrationLabel.
  ///
  /// In vi, this message translates to:
  /// **'Minh họa những thiết bị đang dùng tài khoản'**
  String get deviceListIllustrationLabel;

  /// No description provided for @deviceListDefaultOverline.
  ///
  /// In vi, this message translates to:
  /// **'THIẾT BỊ ĐANG DÙNG TÀI KHOẢN'**
  String get deviceListDefaultOverline;

  /// No description provided for @deviceListDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn nhận ra các thiết bị này chứ?'**
  String get deviceListDefaultTitle;

  /// No description provided for @deviceListDefaultMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xem tên, nền tảng và lần hoạt động gần đây. Vị trí chính xác không được hiển thị.'**
  String get deviceListDefaultMessage;

  /// No description provided for @deviceListLoadingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG LẤY THÔNG TIN MỚI NHẤT'**
  String get deviceListLoadingOverline;

  /// No description provided for @deviceListLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra các thiết bị'**
  String get deviceListLoadingTitle;

  /// No description provided for @deviceListLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chờ trong khi danh sách được cập nhật.'**
  String get deviceListLoadingMessage;

  /// No description provided for @deviceListEmptyOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHƯA CÓ THIẾT BỊ TRONG DANH SÁCH'**
  String get deviceListEmptyOverline;

  /// No description provided for @deviceListEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa tìm thấy thiết bị nào'**
  String get deviceListEmptyTitle;

  /// No description provided for @deviceListEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hãy thử tải lại. Không có thông tin nào được suy đoán hoặc thêm vào.'**
  String get deviceListEmptyMessage;

  /// No description provided for @deviceListSuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ CẬP NHẬT'**
  String get deviceListSuccessOverline;

  /// No description provided for @deviceListSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách thiết bị đã được làm mới'**
  String get deviceListSuccessTitle;

  /// No description provided for @deviceListSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể tiếp tục kiểm tra thiết bị đang dùng tài khoản.'**
  String get deviceListSuccessMessage;

  /// No description provided for @deviceListRecoverableOverline.
  ///
  /// In vi, this message translates to:
  /// **'THÔNG TIN CÓ THỂ CHƯA MỚI'**
  String get deviceListRecoverableOverline;

  /// No description provided for @deviceListRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể cập nhật danh sách'**
  String get deviceListRecoverableTitle;

  /// No description provided for @deviceListRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối vừa bị gián đoạn. Hãy thử lại để xem thông tin mới nhất.'**
  String get deviceListRecoverableMessage;

  /// No description provided for @deviceListBlockingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ DỪNG AN TOÀN'**
  String get deviceListBlockingOverline;

  /// No description provided for @deviceListBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạm thời chưa thể mở danh sách'**
  String get deviceListBlockingTitle;

  /// No description provided for @deviceListBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi chưa thể xác nhận thông tin nên không hiển thị các thiết bị.'**
  String get deviceListBlockingMessage;

  /// No description provided for @deviceListOfflineOverline.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG CÓ KẾT NỐI MẠNG'**
  String get deviceListOfflineOverline;

  /// No description provided for @deviceListOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang xem thông tin đã lưu gần nhất'**
  String get deviceListOfflineTitle;

  /// No description provided for @deviceListOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin có thể đã cũ. Kết nối lại trước khi thực hiện thay đổi.'**
  String get deviceListOfflineMessage;

  /// No description provided for @deviceListDeniedOverline.
  ///
  /// In vi, this message translates to:
  /// **'THÔNG TIN ĐƯỢC BẢO VỆ'**
  String get deviceListDeniedOverline;

  /// No description provided for @deviceListDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa thể xem các thiết bị'**
  String get deviceListDeniedTitle;

  /// No description provided for @deviceListDeniedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản đang dùng chưa được phép xem thông tin này.'**
  String get deviceListDeniedMessage;

  /// No description provided for @deviceListExpiredOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN ĐĂNG NHẬP LẠI'**
  String get deviceListExpiredOverline;

  /// No description provided for @deviceListExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lần đăng nhập đã hết hạn'**
  String get deviceListExpiredTitle;

  /// No description provided for @deviceListExpiredMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại để bảo vệ tài khoản và tiếp tục xem các thiết bị.'**
  String get deviceListExpiredMessage;

  /// No description provided for @deviceListReadOnlyOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHỈ XEM THÔNG TIN'**
  String get deviceListReadOnlyOverline;

  /// No description provided for @deviceListReadOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể xem nhưng chưa thể thay đổi'**
  String get deviceListReadOnlyTitle;

  /// No description provided for @deviceListReadOnlyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tên thiết bị, nền tảng và lần hoạt động gần đây vẫn được hiển thị.'**
  String get deviceListReadOnlyMessage;

  /// No description provided for @deviceListConfirmationOverline.
  ///
  /// In vi, this message translates to:
  /// **'KIỂM TRA THIẾT BỊ CHƯA NHẬN RA'**
  String get deviceListConfirmationOverline;

  /// No description provided for @deviceListConfirmationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không nhận ra thiết bị này?'**
  String get deviceListConfirmationTitle;

  /// No description provided for @deviceListConfirmationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại tên, nền tảng và lần hoạt động trước khi quyết định bước tiếp theo.'**
  String get deviceListConfirmationMessage;

  /// No description provided for @deviceListDestructiveOverline.
  ///
  /// In vi, this message translates to:
  /// **'KIỂM TRA TRƯỚC KHI ĐĂNG XUẤT'**
  String get deviceListDestructiveOverline;

  /// No description provided for @deviceListDestructiveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất khỏi các thiết bị khác?'**
  String get deviceListDestructiveTitle;

  /// No description provided for @deviceListDestructiveMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị này vẫn hoạt động. Các thiết bị còn lại sẽ cần đăng nhập lại.'**
  String get deviceListDestructiveMessage;

  /// No description provided for @deviceListReducedMotionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Các chuyển động không cần thiết đã được giảm; thông tin và hành động vẫn giữ nguyên.'**
  String get deviceListReducedMotionMessage;

  /// No description provided for @deviceListLargeTextMessage.
  ///
  /// In vi, this message translates to:
  /// **'Cuộn để xem đầy đủ tên, nền tảng và lần hoạt động của từng thiết bị.'**
  String get deviceListLargeTextMessage;

  /// No description provided for @deviceListRecentDevicesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị gần đây'**
  String get deviceListRecentDevicesTitle;

  /// No description provided for @deviceListCurrentDeviceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị hiện tại'**
  String get deviceListCurrentDeviceTitle;

  /// No description provided for @deviceListDeviceCount.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =0{Không có thiết bị} =1{1 thiết bị} other{{count} thiết bị}}'**
  String deviceListDeviceCount(int count);

  /// No description provided for @deviceListCurrentLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị này'**
  String get deviceListCurrentLabel;

  /// No description provided for @deviceListUntrustedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cần kiểm tra'**
  String get deviceListUntrustedLabel;

  /// No description provided for @deviceListPendingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ xác nhận'**
  String get deviceListPendingLabel;

  /// No description provided for @deviceListTrustedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận'**
  String get deviceListTrustedLabel;

  /// No description provided for @deviceListRevokedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng xuất'**
  String get deviceListRevokedLabel;

  /// No description provided for @deviceListAndroidPlatform.
  ///
  /// In vi, this message translates to:
  /// **'Android'**
  String get deviceListAndroidPlatform;

  /// No description provided for @deviceListIosPlatform.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị Apple'**
  String get deviceListIosPlatform;

  /// No description provided for @deviceListWebPlatform.
  ///
  /// In vi, this message translates to:
  /// **'Trình duyệt web'**
  String get deviceListWebPlatform;

  /// No description provided for @deviceListUnnamedAndroid.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị Android'**
  String get deviceListUnnamedAndroid;

  /// No description provided for @deviceListUnnamedIos.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị Apple'**
  String get deviceListUnnamedIos;

  /// No description provided for @deviceListUnnamedWeb.
  ///
  /// In vi, this message translates to:
  /// **'Trình duyệt chưa đặt tên'**
  String get deviceListUnnamedWeb;

  /// No description provided for @deviceListLastActive.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động {time}'**
  String deviceListLastActive(String time);

  /// No description provided for @deviceListNeverActive.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hoạt động gần đây'**
  String get deviceListNeverActive;

  /// No description provided for @deviceListUpdatedAt.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách được cập nhật {time}'**
  String deviceListUpdatedAt(String time);

  /// No description provided for @deviceListNoChangeNotice.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thiết bị nào bị thay đổi trên màn hình này.'**
  String get deviceListNoChangeNotice;

  /// No description provided for @deviceListOfflineNotice.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể gửi thay đổi. Danh sách bên dưới có thể đã cũ.'**
  String get deviceListOfflineNotice;

  /// No description provided for @deviceListLoadingNotice.
  ///
  /// In vi, this message translates to:
  /// **'Không có thay đổi nào được thực hiện khi đang chờ.'**
  String get deviceListLoadingNotice;

  /// No description provided for @deviceListProtectedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Không có thông tin thiết bị nào được hiển thị hoặc thay đổi.'**
  String get deviceListProtectedNotice;

  /// No description provided for @deviceListConfirmationNotice.
  ///
  /// In vi, this message translates to:
  /// **'Mở chi tiết không tự đăng xuất thiết bị.'**
  String get deviceListConfirmationNotice;

  /// No description provided for @deviceListDestructiveNotice.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác chỉ hoàn tất sau khi hệ thống xác nhận thành công.'**
  String get deviceListDestructiveNotice;

  /// No description provided for @deviceListReadOnlyNotice.
  ///
  /// In vi, this message translates to:
  /// **'Các thao tác thay đổi đang được ẩn.'**
  String get deviceListReadOnlyNotice;

  /// No description provided for @deviceListReviewAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem thiết bị cần kiểm tra'**
  String get deviceListReviewAction;

  /// No description provided for @deviceListViewCurrentAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem thiết bị này'**
  String get deviceListViewCurrentAction;

  /// No description provided for @deviceListCheckAction.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra thiết bị này'**
  String get deviceListCheckAction;

  /// No description provided for @deviceListSignOutOthersAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất khỏi các thiết bị khác'**
  String get deviceListSignOutOthersAction;

  /// No description provided for @deviceListConfirmSignOutAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất thiết bị khác'**
  String get deviceListConfirmSignOutAction;

  /// No description provided for @deviceListRetryAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get deviceListRetryAction;

  /// No description provided for @deviceListReconnectAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử kết nối lại'**
  String get deviceListReconnectAction;

  /// No description provided for @deviceListSignInAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại'**
  String get deviceListSignInAction;

  /// No description provided for @deviceListBackAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get deviceListBackAction;

  /// No description provided for @deviceListCancelAction.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get deviceListCancelAction;

  /// No description provided for @deviceListDetailsAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem'**
  String get deviceListDetailsAction;

  /// No description provided for @deviceListFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ mạng và vị trí chính xác không được hiển thị.'**
  String get deviceListFootnote;

  /// No description provided for @deviceAccessDetailBackLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại danh sách thiết bị'**
  String get deviceAccessDetailBackLabel;

  /// No description provided for @deviceAccessDetailHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get deviceAccessDetailHelpAction;

  /// No description provided for @deviceAccessDetailHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể xem lại thông tin trước khi thay đổi quyền truy cập.'**
  String get deviceAccessDetailHelpMessage;

  /// No description provided for @deviceAccessDetailIllustrationLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng bảo vệ quyền truy cập trên thiết bị'**
  String get deviceAccessDetailIllustrationLabel;

  /// No description provided for @deviceAccessDetailOverline.
  ///
  /// In vi, this message translates to:
  /// **'THIẾT BỊ CỦA BẠN'**
  String get deviceAccessDetailOverline;

  /// No description provided for @deviceAccessDetailLoginOverline.
  ///
  /// In vi, this message translates to:
  /// **'LẦN ĐĂNG NHẬP CỦA BẠN'**
  String get deviceAccessDetailLoginOverline;

  /// No description provided for @deviceAccessDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết thiết bị'**
  String get deviceAccessDetailTitle;

  /// No description provided for @deviceAccessDetailLoginTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết lần đăng nhập'**
  String get deviceAccessDetailLoginTitle;

  /// No description provided for @deviceAccessDetailMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xem thông tin cần thiết trước khi thay đổi quyền truy cập.'**
  String get deviceAccessDetailMessage;

  /// No description provided for @deviceAccessDetailLoadingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG KIỂM TRA AN TOÀN'**
  String get deviceAccessDetailLoadingOverline;

  /// No description provided for @deviceAccessDetailLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở thông tin'**
  String get deviceAccessDetailLoadingTitle;

  /// No description provided for @deviceAccessDetailLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào được thực hiện trong lúc chờ.'**
  String get deviceAccessDetailLoadingMessage;

  /// No description provided for @deviceAccessDetailSuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ CẬP NHẬT AN TOÀN'**
  String get deviceAccessDetailSuccessOverline;

  /// No description provided for @deviceAccessDetailSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền truy cập đã ngừng'**
  String get deviceAccessDetailSuccessTitle;

  /// No description provided for @deviceAccessDetailAlreadyRevokedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền truy cập đã ngừng trước đó'**
  String get deviceAccessDetailAlreadyRevokedTitle;

  /// No description provided for @deviceAccessDetailSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị sẽ cần đăng nhập lại. Dữ liệu trong tài khoản không bị xóa.'**
  String get deviceAccessDetailSuccessMessage;

  /// No description provided for @deviceAccessDetailRecoverableOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHƯA THỂ HOÀN TẤT'**
  String get deviceAccessDetailRecoverableOverline;

  /// No description provided for @deviceAccessDetailRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi chưa được gửi'**
  String get deviceAccessDetailRecoverableTitle;

  /// No description provided for @deviceAccessDetailRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hãy thử lại. Quyền truy cập hiện tại chưa bị thay đổi.'**
  String get deviceAccessDetailRecoverableMessage;

  /// No description provided for @deviceAccessDetailRecentAuthTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lại để tiếp tục'**
  String get deviceAccessDetailRecentAuthTitle;

  /// No description provided for @deviceAccessDetailRecentAuthMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hãy xác nhận danh tính trước khi ngừng quyền truy cập.'**
  String get deviceAccessDetailRecentAuthMessage;

  /// No description provided for @deviceAccessDetailStaleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin vừa thay đổi'**
  String get deviceAccessDetailStaleTitle;

  /// No description provided for @deviceAccessDetailStaleMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại thông tin mới nhất trước khi tiếp tục.'**
  String get deviceAccessDetailStaleMessage;

  /// No description provided for @deviceAccessDetailBlockingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ DỪNG AN TOÀN'**
  String get deviceAccessDetailBlockingOverline;

  /// No description provided for @deviceAccessDetailBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạm thời chưa thể mở thông tin'**
  String get deviceAccessDetailBlockingTitle;

  /// No description provided for @deviceAccessDetailBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi chưa thể xác nhận thông tin nên không hiển thị chi tiết.'**
  String get deviceAccessDetailBlockingMessage;

  /// No description provided for @deviceAccessDetailOfflineOverline.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG CÓ KẾT NỐI MẠNG'**
  String get deviceAccessDetailOfflineOverline;

  /// No description provided for @deviceAccessDetailOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang xem thông tin đã lưu gần nhất'**
  String get deviceAccessDetailOfflineTitle;

  /// No description provided for @deviceAccessDetailOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối lại trước khi thực hiện thay đổi.'**
  String get deviceAccessDetailOfflineMessage;

  /// No description provided for @deviceAccessDetailDeniedOverline.
  ///
  /// In vi, this message translates to:
  /// **'THÔNG TIN ĐƯỢC BẢO VỆ'**
  String get deviceAccessDetailDeniedOverline;

  /// No description provided for @deviceAccessDetailDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa thể xem thông tin này'**
  String get deviceAccessDetailDeniedTitle;

  /// No description provided for @deviceAccessDetailDeniedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản đang dùng chưa được phép xem hoặc thay đổi quyền truy cập.'**
  String get deviceAccessDetailDeniedMessage;

  /// No description provided for @deviceAccessDetailExpiredOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN ĐĂNG NHẬP LẠI'**
  String get deviceAccessDetailExpiredOverline;

  /// No description provided for @deviceAccessDetailExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lần đăng nhập đã hết hạn'**
  String get deviceAccessDetailExpiredTitle;

  /// No description provided for @deviceAccessDetailExpiredMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại để bảo vệ tài khoản và tiếp tục.'**
  String get deviceAccessDetailExpiredMessage;

  /// No description provided for @deviceAccessDetailReadOnlyOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHỈ XEM THÔNG TIN'**
  String get deviceAccessDetailReadOnlyOverline;

  /// No description provided for @deviceAccessDetailReadOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể xem nhưng chưa thể thay đổi'**
  String get deviceAccessDetailReadOnlyTitle;

  /// No description provided for @deviceAccessDetailReadOnlyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin cần thiết vẫn được hiển thị; thao tác thay đổi đã được ẩn.'**
  String get deviceAccessDetailReadOnlyMessage;

  /// No description provided for @deviceAccessDetailConfirmationOverline.
  ///
  /// In vi, this message translates to:
  /// **'KIỂM TRA TÁC ĐỘNG'**
  String get deviceAccessDetailConfirmationOverline;

  /// No description provided for @deviceAccessDetailConfirmationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn muốn ngừng quyền truy cập?'**
  String get deviceAccessDetailConfirmationTitle;

  /// No description provided for @deviceAccessDetailConfirmationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị này sẽ cần đăng nhập lại. Dữ liệu trong tài khoản không bị xóa.'**
  String get deviceAccessDetailConfirmationMessage;

  /// No description provided for @deviceAccessDetailDestructiveOverline.
  ///
  /// In vi, this message translates to:
  /// **'XÁC NHẬN LẦN CUỐI'**
  String get deviceAccessDetailDestructiveOverline;

  /// No description provided for @deviceAccessDetailDestructiveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngừng quyền truy cập ngay?'**
  String get deviceAccessDetailDestructiveTitle;

  /// No description provided for @deviceAccessDetailDestructiveMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi chỉ hoàn tất sau khi nhận được xác nhận thành công.'**
  String get deviceAccessDetailDestructiveMessage;

  /// No description provided for @deviceAccessDetailReducedMotionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Các chuyển động không cần thiết đã được giảm; thông tin và hành động vẫn giữ nguyên.'**
  String get deviceAccessDetailReducedMotionMessage;

  /// No description provided for @deviceAccessDetailLargeTextMessage.
  ///
  /// In vi, this message translates to:
  /// **'Cuộn để xem đầy đủ thông tin và các lựa chọn.'**
  String get deviceAccessDetailLargeTextMessage;

  /// No description provided for @deviceAccessDetailCurrentDeviceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hiện tại'**
  String get deviceAccessDetailCurrentDeviceLabel;

  /// No description provided for @deviceAccessDetailCurrentLoginLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hiện tại'**
  String get deviceAccessDetailCurrentLoginLabel;

  /// No description provided for @deviceAccessDetailDeviceSectionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị này'**
  String get deviceAccessDetailDeviceSectionLabel;

  /// No description provided for @deviceAccessDetailLoginSectionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lần đăng nhập này'**
  String get deviceAccessDetailLoginSectionLabel;

  /// No description provided for @deviceAccessDetailActiveStatus.
  ///
  /// In vi, this message translates to:
  /// **'Đang được phép truy cập'**
  String get deviceAccessDetailActiveStatus;

  /// No description provided for @deviceAccessDetailPlatformLabel.
  ///
  /// In vi, this message translates to:
  /// **'Loại thiết bị'**
  String get deviceAccessDetailPlatformLabel;

  /// No description provided for @deviceAccessDetailAppVersionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng'**
  String get deviceAccessDetailAppVersionLabel;

  /// No description provided for @deviceAccessDetailAppVersionValue.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản {version}'**
  String deviceAccessDetailAppVersionValue(String version);

  /// No description provided for @deviceAccessDetailLastActiveLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động gần đây'**
  String get deviceAccessDetailLastActiveLabel;

  /// No description provided for @deviceAccessDetailTodayValue.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay, {time}'**
  String deviceAccessDetailTodayValue(String time);

  /// No description provided for @deviceAccessDetailLocationLabel.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí'**
  String get deviceAccessDetailLocationLabel;

  /// No description provided for @deviceAccessDetailLocationValue.
  ///
  /// In vi, this message translates to:
  /// **'Không thu thập vị trí chính xác'**
  String get deviceAccessDetailLocationValue;

  /// No description provided for @deviceAccessDetailActiveLoginCount.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =0{Không có lần đăng nhập đang hoạt động} =1{1 lần đăng nhập đang hoạt động} other{{count} lần đăng nhập đang hoạt động}}'**
  String deviceAccessDetailActiveLoginCount(int count);

  /// No description provided for @deviceAccessDetailUnknownValue.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông tin'**
  String get deviceAccessDetailUnknownValue;

  /// No description provided for @deviceAccessDetailPrivacyNotice.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ mạng và vị trí chính xác không được hiển thị.'**
  String get deviceAccessDetailPrivacyNotice;

  /// No description provided for @deviceAccessDetailNoChangeNotice.
  ///
  /// In vi, this message translates to:
  /// **'Mở màn hình này không tự ngừng quyền truy cập.'**
  String get deviceAccessDetailNoChangeNotice;

  /// No description provided for @deviceAccessDetailOfflineNotice.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể gửi thay đổi khi không có kết nối.'**
  String get deviceAccessDetailOfflineNotice;

  /// No description provided for @deviceAccessDetailProtectedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Không có thông tin được hiển thị hoặc thay đổi.'**
  String get deviceAccessDetailProtectedNotice;

  /// No description provided for @deviceAccessDetailConfirmationNotice.
  ///
  /// In vi, this message translates to:
  /// **'Bạn vẫn có thể quay lại; chưa có thay đổi nào được gửi.'**
  String get deviceAccessDetailConfirmationNotice;

  /// No description provided for @deviceAccessDetailSuccessNotice.
  ///
  /// In vi, this message translates to:
  /// **'Nếu thiết bị đang ngoại tuyến, thay đổi sẽ có hiệu lực khi thiết bị kết nối lại.'**
  String get deviceAccessDetailSuccessNotice;

  /// No description provided for @deviceAccessDetailRevokeAction.
  ///
  /// In vi, this message translates to:
  /// **'Ngừng quyền truy cập'**
  String get deviceAccessDetailRevokeAction;

  /// No description provided for @deviceAccessDetailContinueAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get deviceAccessDetailContinueAction;

  /// No description provided for @deviceAccessDetailConfirmAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận ngừng quyền truy cập'**
  String get deviceAccessDetailConfirmAction;

  /// No description provided for @deviceAccessDetailRetryAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get deviceAccessDetailRetryAction;

  /// No description provided for @deviceAccessDetailReloadAction.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại thông tin'**
  String get deviceAccessDetailReloadAction;

  /// No description provided for @deviceAccessDetailVerifyAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lại'**
  String get deviceAccessDetailVerifyAction;

  /// No description provided for @deviceAccessDetailViewDevicesAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem danh sách thiết bị'**
  String get deviceAccessDetailViewDevicesAction;

  /// No description provided for @deviceAccessDetailSignInAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại'**
  String get deviceAccessDetailSignInAction;

  /// No description provided for @deviceAccessDetailBackAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get deviceAccessDetailBackAction;

  /// No description provided for @deviceAccessDetailCancelAction.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get deviceAccessDetailCancelAction;

  /// No description provided for @deviceAccessDetailWorkingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi thay đổi'**
  String get deviceAccessDetailWorkingLabel;

  /// No description provided for @authenticationMethodsDevelopmentAction.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra cách đăng nhập'**
  String get authenticationMethodsDevelopmentAction;

  /// No description provided for @authenticationMethodsBackLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại phần bảo vệ tài khoản'**
  String get authenticationMethodsBackLabel;

  /// No description provided for @authenticationMethodsHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get authenticationMethodsHelpAction;

  /// No description provided for @authenticationMethodsHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể tìm hiểu về khóa truy cập hoặc quay lại mà không thay đổi cách đăng nhập.'**
  String get authenticationMethodsHelpMessage;

  /// No description provided for @authenticationMethodsIllustrationLabel.
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng khóa truy cập bảo vệ tài khoản'**
  String get authenticationMethodsIllustrationLabel;

  /// No description provided for @authenticationMethodsOverline.
  ///
  /// In vi, this message translates to:
  /// **'BẢO VỆ TÀI KHOẢN'**
  String get authenticationMethodsOverline;

  /// No description provided for @authenticationMethodsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cách đăng nhập của bạn'**
  String get authenticationMethodsTitle;

  /// No description provided for @authenticationMethodsMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xem các cách được hỗ trợ mà không hiển thị thông tin bí mật.'**
  String get authenticationMethodsMessage;

  /// No description provided for @authenticationMethodsLoadingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG KIỂM TRA AN TOÀN'**
  String get authenticationMethodsLoadingOverline;

  /// No description provided for @authenticationMethodsLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải cách đăng nhập'**
  String get authenticationMethodsLoadingTitle;

  /// No description provided for @authenticationMethodsLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào được thực hiện trong lúc chờ.'**
  String get authenticationMethodsLoadingMessage;

  /// No description provided for @authenticationMethodsEmptyOverline.
  ///
  /// In vi, this message translates to:
  /// **'BẮT ĐẦU KHI BẠN SẴN SÀNG'**
  String get authenticationMethodsEmptyOverline;

  /// No description provided for @authenticationMethodsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có khóa truy cập'**
  String get authenticationMethodsEmptyTitle;

  /// No description provided for @authenticationMethodsEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Khóa truy cập (Passkey) cho phép thiết bị xác minh bạn mà không cần nhập mật khẩu.'**
  String get authenticationMethodsEmptyMessage;

  /// No description provided for @authenticationMethodsSuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ CẬP NHẬT AN TOÀN'**
  String get authenticationMethodsSuccessOverline;

  /// No description provided for @authenticationMethodsSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm khóa truy cập'**
  String get authenticationMethodsSuccessTitle;

  /// No description provided for @authenticationMethodsSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể dùng khóa truy cập mới từ lần xác minh tiếp theo.'**
  String get authenticationMethodsSuccessMessage;

  /// No description provided for @authenticationMethodsRecoverableOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHƯA THỂ HOÀN TẤT'**
  String get authenticationMethodsRecoverableOverline;

  /// No description provided for @authenticationMethodsRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khóa truy cập chưa được thêm'**
  String get authenticationMethodsRecoverableTitle;

  /// No description provided for @authenticationMethodsRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bước vừa rồi bị gián đoạn. Các cách đăng nhập hiện tại vẫn giữ nguyên.'**
  String get authenticationMethodsRecoverableMessage;

  /// No description provided for @authenticationMethodsRecentAuthTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lại để tiếp tục'**
  String get authenticationMethodsRecentAuthTitle;

  /// No description provided for @authenticationMethodsRecentAuthMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hãy xác nhận đây là bạn trước khi thêm một cách đăng nhập.'**
  String get authenticationMethodsRecentAuthMessage;

  /// No description provided for @authenticationMethodsStaleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin vừa thay đổi'**
  String get authenticationMethodsStaleTitle;

  /// No description provided for @authenticationMethodsStaleMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại thông tin mới nhất trước khi tiếp tục.'**
  String get authenticationMethodsStaleMessage;

  /// No description provided for @authenticationMethodsBlockingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ DỪNG AN TOÀN'**
  String get authenticationMethodsBlockingOverline;

  /// No description provided for @authenticationMethodsBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạm thời chưa thể quản lý cách đăng nhập'**
  String get authenticationMethodsBlockingTitle;

  /// No description provided for @authenticationMethodsBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chúng tôi chưa thể xác nhận thông tin cần thiết nên không gửi thay đổi.'**
  String get authenticationMethodsBlockingMessage;

  /// No description provided for @authenticationMethodsOfflineOverline.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG CÓ KẾT NỐI MẠNG'**
  String get authenticationMethodsOfflineOverline;

  /// No description provided for @authenticationMethodsOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể thêm khóa truy cập'**
  String get authenticationMethodsOfflineTitle;

  /// No description provided for @authenticationMethodsOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối lại trước khi gửi thay đổi. Các cách hiện tại vẫn dùng được.'**
  String get authenticationMethodsOfflineMessage;

  /// No description provided for @authenticationMethodsPermissionOverline.
  ///
  /// In vi, this message translates to:
  /// **'TIẾP TỤC TRÊN THIẾT BỊ'**
  String get authenticationMethodsPermissionOverline;

  /// No description provided for @authenticationMethodsPermissionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị cần bạn xác nhận'**
  String get authenticationMethodsPermissionTitle;

  /// No description provided for @authenticationMethodsPermissionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục khi bạn sẵn sàng. Bạn có thể hủy trước khi thay đổi hoàn tất.'**
  String get authenticationMethodsPermissionMessage;

  /// No description provided for @authenticationMethodsDeniedOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ DỪNG AN TOÀN'**
  String get authenticationMethodsDeniedOverline;

  /// No description provided for @authenticationMethodsDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa thể thay đổi cách đăng nhập'**
  String get authenticationMethodsDeniedTitle;

  /// No description provided for @authenticationMethodsDeniedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản đang dùng chưa được phép thực hiện thay đổi này.'**
  String get authenticationMethodsDeniedMessage;

  /// No description provided for @authenticationMethodsExpiredOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN ĐĂNG NHẬP LẠI'**
  String get authenticationMethodsExpiredOverline;

  /// No description provided for @authenticationMethodsExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lần đăng nhập đã hết hạn'**
  String get authenticationMethodsExpiredTitle;

  /// No description provided for @authenticationMethodsExpiredMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại trước khi thay đổi cách đăng nhập.'**
  String get authenticationMethodsExpiredMessage;

  /// No description provided for @authenticationMethodsReadOnlyOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHỈ XEM THÔNG TIN'**
  String get authenticationMethodsReadOnlyOverline;

  /// No description provided for @authenticationMethodsReadOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể xem nhưng chưa thể thay đổi'**
  String get authenticationMethodsReadOnlyTitle;

  /// No description provided for @authenticationMethodsReadOnlyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Các cách được hỗ trợ vẫn hiển thị; thao tác thêm đã được ẩn.'**
  String get authenticationMethodsReadOnlyMessage;

  /// No description provided for @authenticationMethodsConfirmationOverline.
  ///
  /// In vi, this message translates to:
  /// **'KIỂM TRA TRƯỚC KHI THÊM'**
  String get authenticationMethodsConfirmationOverline;

  /// No description provided for @authenticationMethodsConfirmationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm khóa truy cập trên thiết bị này?'**
  String get authenticationMethodsConfirmationTitle;

  /// No description provided for @authenticationMethodsConfirmationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hãy chắc chắn đây là thiết bị bạn muốn dùng để xác minh.'**
  String get authenticationMethodsConfirmationMessage;

  /// No description provided for @authenticationMethodsDestructiveOverline.
  ///
  /// In vi, this message translates to:
  /// **'KIỂM TRA TRƯỚC KHI GỠ'**
  String get authenticationMethodsDestructiveOverline;

  /// No description provided for @authenticationMethodsDestructiveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giữ nguyên khóa truy cập hiện tại'**
  String get authenticationMethodsDestructiveTitle;

  /// No description provided for @authenticationMethodsDestructiveMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa thể gỡ khóa truy cập tại đây. Không có cách đăng nhập nào bị thay đổi.'**
  String get authenticationMethodsDestructiveMessage;

  /// No description provided for @authenticationMethodsReducedMotionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Các chuyển động không cần thiết đã được giảm; thông tin và hành động vẫn giữ nguyên.'**
  String get authenticationMethodsReducedMotionMessage;

  /// No description provided for @authenticationMethodsLargeTextMessage.
  ///
  /// In vi, this message translates to:
  /// **'Cuộn để xem đầy đủ các cách được hỗ trợ và lựa chọn của bạn.'**
  String get authenticationMethodsLargeTextMessage;

  /// No description provided for @authenticationMethodsSupportedSectionLabel.
  ///
  /// In vi, this message translates to:
  /// **'CÁC CÁCH ĐƯỢC HỖ TRỢ'**
  String get authenticationMethodsSupportedSectionLabel;

  /// No description provided for @authenticationMethodsSupportedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có 2 cách để tiếp tục'**
  String get authenticationMethodsSupportedTitle;

  /// No description provided for @authenticationMethodsPasskeyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khóa truy cập'**
  String get authenticationMethodsPasskeyTitle;

  /// No description provided for @authenticationMethodsPasskeyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị xác minh bạn mà không cần nhập mật khẩu.'**
  String get authenticationMethodsPasskeyMessage;

  /// No description provided for @authenticationMethodsPasskeyStatus.
  ///
  /// In vi, this message translates to:
  /// **'Có thể thêm'**
  String get authenticationMethodsPasskeyStatus;

  /// No description provided for @authenticationMethodsEmailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mã gửi qua email'**
  String get authenticationMethodsEmailTitle;

  /// No description provided for @authenticationMethodsEmailMessage.
  ///
  /// In vi, this message translates to:
  /// **'Dùng khi bạn cần một cách khác để tiếp tục.'**
  String get authenticationMethodsEmailMessage;

  /// No description provided for @authenticationMethodsEmailStatus.
  ///
  /// In vi, this message translates to:
  /// **'Dự phòng'**
  String get authenticationMethodsEmailStatus;

  /// No description provided for @authenticationMethodsRecoveryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lấy lại quyền truy cập'**
  String get authenticationMethodsRecoveryTitle;

  /// No description provided for @authenticationMethodsRecoveryMessage.
  ///
  /// In vi, this message translates to:
  /// **'Dùng phần trợ giúp nếu bạn không thể đăng nhập bằng các cách hiện có.'**
  String get authenticationMethodsRecoveryMessage;

  /// No description provided for @authenticationMethodsRecoveryStatus.
  ///
  /// In vi, this message translates to:
  /// **'Có hướng dẫn'**
  String get authenticationMethodsRecoveryStatus;

  /// No description provided for @authenticationMethodsEmptyCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thêm khóa truy cập khi bạn sẵn sàng'**
  String get authenticationMethodsEmptyCardTitle;

  /// No description provided for @authenticationMethodsEmptyCardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Cách dùng email vẫn được giữ nguyên cho đến khi hệ thống xác nhận thay đổi.'**
  String get authenticationMethodsEmptyCardMessage;

  /// No description provided for @authenticationMethodsConfirmationCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào'**
  String get authenticationMethodsConfirmationCardTitle;

  /// No description provided for @authenticationMethodsConfirmationCardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Khóa truy cập chỉ được thêm sau khi bạn xác nhận lại và hệ thống báo hoàn tất.'**
  String get authenticationMethodsConfirmationCardMessage;

  /// No description provided for @authenticationMethodsPermissionCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng thêm khóa truy cập'**
  String get authenticationMethodsPermissionCardTitle;

  /// No description provided for @authenticationMethodsPermissionCardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bước xác nhận lại đã hoàn tất. Tiếp tục để gửi yêu cầu thêm khóa truy cập.'**
  String get authenticationMethodsPermissionCardMessage;

  /// No description provided for @authenticationMethodsSuccessCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khóa truy cập đã sẵn sàng'**
  String get authenticationMethodsSuccessCardTitle;

  /// No description provided for @authenticationMethodsSuccessCardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mã gửi qua email và quyền truy cập tài khoản không bị xóa.'**
  String get authenticationMethodsSuccessCardMessage;

  /// No description provided for @authenticationMethodsProtectedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Không có thông tin bí mật nào được hiển thị hoặc thay đổi.'**
  String get authenticationMethodsProtectedNotice;

  /// No description provided for @authenticationMethodsNoChangeNotice.
  ///
  /// In vi, this message translates to:
  /// **'Mở màn hình này không tự thêm hoặc gỡ cách đăng nhập.'**
  String get authenticationMethodsNoChangeNotice;

  /// No description provided for @authenticationMethodsConfirmationNotice.
  ///
  /// In vi, this message translates to:
  /// **'Bạn vẫn có thể quay lại; chưa có thay đổi nào được gửi.'**
  String get authenticationMethodsConfirmationNotice;

  /// No description provided for @authenticationMethodsPermissionNotice.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu chỉ được gửi khi bạn chọn tiếp tục.'**
  String get authenticationMethodsPermissionNotice;

  /// No description provided for @authenticationMethodsSuccessNotice.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi chỉ được hiển thị là hoàn tất sau khi hệ thống xác nhận.'**
  String get authenticationMethodsSuccessNotice;

  /// No description provided for @authenticationMethodsOfflineNotice.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể gửi thay đổi khi không có kết nối.'**
  String get authenticationMethodsOfflineNotice;

  /// No description provided for @authenticationMethodsRemovalUnavailableNotice.
  ///
  /// In vi, this message translates to:
  /// **'Các cách đăng nhập hiện tại vẫn được giữ nguyên.'**
  String get authenticationMethodsRemovalUnavailableNotice;

  /// No description provided for @authenticationMethodsAddAction.
  ///
  /// In vi, this message translates to:
  /// **'Thêm khóa truy cập'**
  String get authenticationMethodsAddAction;

  /// No description provided for @authenticationMethodsLearnAction.
  ///
  /// In vi, this message translates to:
  /// **'Tìm hiểu về khóa truy cập'**
  String get authenticationMethodsLearnAction;

  /// No description provided for @authenticationMethodsVerifyAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lại'**
  String get authenticationMethodsVerifyAction;

  /// No description provided for @authenticationMethodsContinueAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận và tiếp tục'**
  String get authenticationMethodsContinueAction;

  /// No description provided for @authenticationMethodsDeviceContinueAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục thêm khóa truy cập'**
  String get authenticationMethodsDeviceContinueAction;

  /// No description provided for @authenticationMethodsRetryAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get authenticationMethodsRetryAction;

  /// No description provided for @authenticationMethodsReloadAction.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại thông tin'**
  String get authenticationMethodsReloadAction;

  /// No description provided for @authenticationMethodsReconnectAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử kết nối lại'**
  String get authenticationMethodsReconnectAction;

  /// No description provided for @authenticationMethodsSignInAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại'**
  String get authenticationMethodsSignInAction;

  /// No description provided for @authenticationMethodsDoneAction.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get authenticationMethodsDoneAction;

  /// No description provided for @authenticationMethodsBackAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get authenticationMethodsBackAction;

  /// No description provided for @authenticationMethodsCancelAction.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get authenticationMethodsCancelAction;

  /// No description provided for @authenticationMethodsWorkingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đang thêm khóa truy cập'**
  String get authenticationMethodsWorkingLabel;

  /// No description provided for @authenticationMethodsFooter.
  ///
  /// In vi, this message translates to:
  /// **'Không chia sẻ mã xác minh hoặc thông tin dùng để xác minh.'**
  String get authenticationMethodsFooter;

  /// No description provided for @securityAlertDevelopmentAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử cảnh báo bảo mật'**
  String get securityAlertDevelopmentAction;

  /// No description provided for @securityAlertBackLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại phần bảo mật'**
  String get securityAlertBackLabel;

  /// No description provided for @securityAlertHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get securityAlertHelpAction;

  /// No description provided for @securityAlertHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra thiết bị và thời gian trước khi thay đổi quyền truy cập. Màn hình này không hiển thị vị trí chính xác hoặc thông tin bí mật.'**
  String get securityAlertHelpMessage;

  /// No description provided for @securityAlertIllustrationLabel.
  ///
  /// In vi, this message translates to:
  /// **'Minh họa thông báo về hoạt động của thiết bị'**
  String get securityAlertIllustrationLabel;

  /// No description provided for @securityAlertDefaultOverline.
  ///
  /// In vi, this message translates to:
  /// **'HOẠT ĐỘNG CẦN XEM'**
  String get securityAlertDefaultOverline;

  /// No description provided for @securityAlertDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động cần bạn xem'**
  String get securityAlertDefaultTitle;

  /// No description provided for @securityAlertDefaultMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra từng thông báo theo nhịp của bạn, không có áp lực phải xử lý ngay.'**
  String get securityAlertDefaultMessage;

  /// No description provided for @securityAlertLoadingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG KIỂM TRA THÔNG TIN'**
  String get securityAlertLoadingOverline;

  /// No description provided for @securityAlertLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải hoạt động mới nhất'**
  String get securityAlertLoadingTitle;

  /// No description provided for @securityAlertLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chờ trong khi chúng tôi kiểm tra thông tin.'**
  String get securityAlertLoadingMessage;

  /// No description provided for @securityAlertEmptyOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHƯA CÓ HOẠT ĐỘNG CẦN XEM'**
  String get securityAlertEmptyOverline;

  /// No description provided for @securityAlertEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hoạt động cần xem'**
  String get securityAlertEmptyTitle;

  /// No description provided for @securityAlertEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Khi có thông tin phù hợp, bạn sẽ thấy tại đây.'**
  String get securityAlertEmptyMessage;

  /// No description provided for @securityAlertSuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ CẬP NHẬT'**
  String get securityAlertSuccessOverline;

  /// No description provided for @securityAlertSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã đánh dấu là đã xem'**
  String get securityAlertSuccessTitle;

  /// No description provided for @securityAlertSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo vẫn được giữ để bạn có thể xem lại.'**
  String get securityAlertSuccessMessage;

  /// No description provided for @securityAlertRecoverableOverline.
  ///
  /// In vi, this message translates to:
  /// **'CÓ THỂ THỬ LẠI'**
  String get securityAlertRecoverableOverline;

  /// No description provided for @securityAlertRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể cập nhật thông báo'**
  String get securityAlertRecoverableTitle;

  /// No description provided for @securityAlertRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối vừa bị gián đoạn. Thông báo vẫn chưa được đánh dấu.'**
  String get securityAlertRecoverableMessage;

  /// No description provided for @securityAlertBlockingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ DỪNG AN TOÀN'**
  String get securityAlertBlockingOverline;

  /// No description provided for @securityAlertBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể mở thông báo này'**
  String get securityAlertBlockingTitle;

  /// No description provided for @securityAlertBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin hiện tại không đủ để tiếp tục an toàn.'**
  String get securityAlertBlockingMessage;

  /// No description provided for @securityAlertOfflineOverline.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG CÓ KẾT NỐI MẠNG'**
  String get securityAlertOfflineOverline;

  /// No description provided for @securityAlertOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang xem thông tin đã lưu'**
  String get securityAlertOfflineTitle;

  /// No description provided for @securityAlertOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin có thể chưa phải mới nhất. Kết nối lại trước khi cập nhật.'**
  String get securityAlertOfflineMessage;

  /// No description provided for @securityAlertDeniedOverline.
  ///
  /// In vi, this message translates to:
  /// **'THÔNG TIN ĐƯỢC BẢO VỆ'**
  String get securityAlertDeniedOverline;

  /// No description provided for @securityAlertDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa thể xem thông báo này'**
  String get securityAlertDeniedTitle;

  /// No description provided for @securityAlertDeniedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản đang dùng chưa được phép mở thông tin này.'**
  String get securityAlertDeniedMessage;

  /// No description provided for @securityAlertExpiredOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN ĐĂNG NHẬP LẠI'**
  String get securityAlertExpiredOverline;

  /// No description provided for @securityAlertExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lần đăng nhập đã hết hạn'**
  String get securityAlertExpiredTitle;

  /// No description provided for @securityAlertExpiredMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại để xem hoạt động trong tài khoản.'**
  String get securityAlertExpiredMessage;

  /// No description provided for @securityAlertReadOnlyOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHỈ XEM THÔNG TIN'**
  String get securityAlertReadOnlyOverline;

  /// No description provided for @securityAlertReadOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động cần bạn xem'**
  String get securityAlertReadOnlyTitle;

  /// No description provided for @securityAlertReadOnlyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể đọc thông báo nhưng chưa thể đánh dấu hoặc mở thiết bị.'**
  String get securityAlertReadOnlyMessage;

  /// No description provided for @securityAlertConfirmationOverline.
  ///
  /// In vi, this message translates to:
  /// **'KIỂM TRA TRƯỚC KHI ĐÁNH DẤU'**
  String get securityAlertConfirmationOverline;

  /// No description provided for @securityAlertConfirmationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra trước khi đánh dấu'**
  String get securityAlertConfirmationTitle;

  /// No description provided for @securityAlertConfirmationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn vẫn có thể mở lại thông báo này sau khi đánh dấu đã xem.'**
  String get securityAlertConfirmationMessage;

  /// No description provided for @securityAlertReducedMotionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin được giữ nguyên; các chuyển động không cần thiết đã được giảm.'**
  String get securityAlertReducedMotionMessage;

  /// No description provided for @securityAlertLargeTextMessage.
  ///
  /// In vi, this message translates to:
  /// **'Cuộn để xem đầy đủ thông tin và các lựa chọn của bạn.'**
  String get securityAlertLargeTextMessage;

  /// No description provided for @securityAlertEmptyCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mọi thứ đang yên ổn'**
  String get securityAlertEmptyCardTitle;

  /// No description provided for @securityAlertEmptyCardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông tin nào cần bạn kiểm tra.'**
  String get securityAlertEmptyCardMessage;

  /// No description provided for @securityAlertConfirmationCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu thông báo này là đã xem?'**
  String get securityAlertConfirmationCardTitle;

  /// No description provided for @securityAlertConfirmationCardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác này chỉ đổi trạng thái hiển thị. Quyền truy cập của thiết bị không thay đổi.'**
  String get securityAlertConfirmationCardMessage;

  /// No description provided for @securityAlertProtectedCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại an toàn'**
  String get securityAlertProtectedCardTitle;

  /// No description provided for @securityAlertProtectedCardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không có thông tin hoặc quyền nào được thay đổi.'**
  String get securityAlertProtectedCardMessage;

  /// No description provided for @securityAlertNeedsReviewLabel.
  ///
  /// In vi, this message translates to:
  /// **'CẦN BẠN XEM'**
  String get securityAlertNeedsReviewLabel;

  /// No description provided for @securityAlertSeenLabel.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ XEM'**
  String get securityAlertSeenLabel;

  /// No description provided for @securityAlertCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Một thiết bị vừa hoạt động'**
  String get securityAlertCardTitle;

  /// No description provided for @securityAlertDeviceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị'**
  String get securityAlertDeviceLabel;

  /// No description provided for @securityAlertTimeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian'**
  String get securityAlertTimeLabel;

  /// No description provided for @securityAlertLocationLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin vị trí'**
  String get securityAlertLocationLabel;

  /// No description provided for @securityAlertLocationValue.
  ///
  /// In vi, this message translates to:
  /// **'Không hiển thị vị trí chính xác'**
  String get securityAlertLocationValue;

  /// No description provided for @securityAlertAndroidDevice.
  ///
  /// In vi, this message translates to:
  /// **'Điện thoại Android'**
  String get securityAlertAndroidDevice;

  /// No description provided for @securityAlertAppleDevice.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị Apple'**
  String get securityAlertAppleDevice;

  /// No description provided for @securityAlertWebDevice.
  ///
  /// In vi, this message translates to:
  /// **'Trình duyệt web'**
  String get securityAlertWebDevice;

  /// No description provided for @securityAlertTimeToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay, {time}'**
  String securityAlertTimeToday(String time);

  /// No description provided for @securityAlertCardSemanticLabel.
  ///
  /// In vi, this message translates to:
  /// **'{status}. {title}. {device}. {time}. {location}'**
  String securityAlertCardSemanticLabel(
    String status,
    String title,
    String device,
    String time,
    String location,
  );

  /// No description provided for @securityAlertPrivacyNote.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo không chứa mã hoặc thông tin bí mật.'**
  String get securityAlertPrivacyNote;

  /// No description provided for @securityAlertSavedInformationNote.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin đã lưu có thể chưa phải mới nhất.'**
  String get securityAlertSavedInformationNote;

  /// No description provided for @securityAlertLoadingSemanticLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải thông tin hoạt động'**
  String get securityAlertLoadingSemanticLabel;

  /// No description provided for @securityAlertNoChangeNotice.
  ///
  /// In vi, this message translates to:
  /// **'Mở thông báo này không tự thay đổi quyền truy cập của thiết bị.'**
  String get securityAlertNoChangeNotice;

  /// No description provided for @securityAlertSuccessNotice.
  ///
  /// In vi, this message translates to:
  /// **'Quyền truy cập của thiết bị không thay đổi.'**
  String get securityAlertSuccessNotice;

  /// No description provided for @securityAlertRecoverableNotice.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo vẫn chưa được đánh dấu và quyền truy cập không thay đổi.'**
  String get securityAlertRecoverableNotice;

  /// No description provided for @securityAlertOfflineNotice.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể cập nhật khi không có kết nối mạng.'**
  String get securityAlertOfflineNotice;

  /// No description provided for @securityAlertProtectedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Không có thông tin hoặc quyền truy cập nào được thay đổi.'**
  String get securityAlertProtectedNotice;

  /// No description provided for @securityAlertReadOnlyNotice.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo và quyền truy cập vẫn giữ nguyên.'**
  String get securityAlertReadOnlyNotice;

  /// No description provided for @securityAlertConfirmationNotice.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào được gửi. Bạn có thể giữ nguyên.'**
  String get securityAlertConfirmationNotice;

  /// No description provided for @securityAlertOpenDeviceAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem thiết bị'**
  String get securityAlertOpenDeviceAction;

  /// No description provided for @securityAlertReviewAcknowledgementAction.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu đã xem'**
  String get securityAlertReviewAcknowledgementAction;

  /// No description provided for @securityAlertAcknowledgeAction.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu đã xem'**
  String get securityAlertAcknowledgeAction;

  /// No description provided for @securityAlertKeepUnseenAction.
  ///
  /// In vi, this message translates to:
  /// **'Giữ nguyên'**
  String get securityAlertKeepUnseenAction;

  /// No description provided for @securityAlertOpenDevicesAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem thiết bị của bạn'**
  String get securityAlertOpenDevicesAction;

  /// No description provided for @securityAlertBackToAccountAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại trang tài khoản'**
  String get securityAlertBackToAccountAction;

  /// No description provided for @securityAlertDoneAction.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get securityAlertDoneAction;

  /// No description provided for @securityAlertRetryAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get securityAlertRetryAction;

  /// No description provided for @securityAlertSignInAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại'**
  String get securityAlertSignInAction;

  /// No description provided for @securityAlertLoadingAction.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra…'**
  String get securityAlertLoadingAction;

  /// No description provided for @securityAlertWorkingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đang đánh dấu thông báo'**
  String get securityAlertWorkingLabel;

  /// No description provided for @securityAlertBackAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get securityAlertBackAction;

  /// No description provided for @securityAlertFooter.
  ///
  /// In vi, this message translates to:
  /// **'Nếu không nhận ra thiết bị, hãy mở chi tiết trước khi thay đổi quyền truy cập.'**
  String get securityAlertFooter;

  /// No description provided for @appSettingsDevelopmentAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem tùy chỉnh ứng dụng'**
  String get appSettingsDevelopmentAction;

  /// No description provided for @appSettingsBackLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get appSettingsBackLabel;

  /// No description provided for @appSettingsHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get appSettingsHelpAction;

  /// No description provided for @appSettingsHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể điều chỉnh từng lựa chọn và kiểm tra lại trước khi lưu.'**
  String get appSettingsHelpMessage;

  /// No description provided for @appSettingsDefaultOverline.
  ///
  /// In vi, this message translates to:
  /// **'TÙY CHỈNH TRẢI NGHIỆM'**
  String get appSettingsDefaultOverline;

  /// No description provided for @appSettingsDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng phù hợp hơn với bạn'**
  String get appSettingsDefaultTitle;

  /// No description provided for @appSettingsDefaultMessage.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh cách hiển thị, chuyển động, ngôn ngữ và lượng dữ liệu sử dụng.'**
  String get appSettingsDefaultMessage;

  /// No description provided for @appSettingsLoadingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG KIỂM TRA LỰA CHỌN'**
  String get appSettingsLoadingOverline;

  /// No description provided for @appSettingsLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở tùy chỉnh của bạn'**
  String get appSettingsLoadingTitle;

  /// No description provided for @appSettingsLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chờ trong giây lát.'**
  String get appSettingsLoadingMessage;

  /// No description provided for @appSettingsLoadingCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang chuẩn bị'**
  String get appSettingsLoadingCardTitle;

  /// No description provided for @appSettingsLoadingCardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào được thực hiện.'**
  String get appSettingsLoadingCardMessage;

  /// No description provided for @appSettingsSuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ LƯU LỰA CHỌN'**
  String get appSettingsSuccessOverline;

  /// No description provided for @appSettingsSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chỉnh đã được cập nhật'**
  String get appSettingsSuccessTitle;

  /// No description provided for @appSettingsSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng sẽ dùng các lựa chọn vừa xác nhận.'**
  String get appSettingsSuccessMessage;

  /// No description provided for @appSettingsSuccessCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu thành công'**
  String get appSettingsSuccessCardTitle;

  /// No description provided for @appSettingsSuccessCardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại thay đổi bất cứ lúc nào.'**
  String get appSettingsSuccessCardMessage;

  /// No description provided for @appSettingsRecoverableOverline.
  ///
  /// In vi, this message translates to:
  /// **'CÓ THỂ THỬ LẠI'**
  String get appSettingsRecoverableOverline;

  /// No description provided for @appSettingsRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể lưu tùy chỉnh'**
  String get appSettingsRecoverableTitle;

  /// No description provided for @appSettingsRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối vừa bị gián đoạn. Các lựa chọn trên màn hình vẫn được giữ.'**
  String get appSettingsRecoverableMessage;

  /// No description provided for @appSettingsRecoverableCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lựa chọn chưa được gửi'**
  String get appSettingsRecoverableCardTitle;

  /// No description provided for @appSettingsRecoverableCardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại khi kết nối ổn định.'**
  String get appSettingsRecoverableCardMessage;

  /// No description provided for @appSettingsBlockingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ DỪNG AN TOÀN'**
  String get appSettingsBlockingOverline;

  /// No description provided for @appSettingsBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể mở tùy chỉnh'**
  String get appSettingsBlockingTitle;

  /// No description provided for @appSettingsBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin hiện tại chưa đủ để tiếp tục an toàn.'**
  String get appSettingsBlockingMessage;

  /// No description provided for @appSettingsProtectedCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Các lựa chọn được giữ nguyên'**
  String get appSettingsProtectedCardTitle;

  /// No description provided for @appSettingsProtectedCardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không có tùy chỉnh hoặc quyền thiết bị nào bị thay đổi.'**
  String get appSettingsProtectedCardMessage;

  /// No description provided for @appSettingsOfflineOverline.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG CÓ KẾT NỐI MẠNG'**
  String get appSettingsOfflineOverline;

  /// No description provided for @appSettingsOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang xem lựa chọn đã lưu'**
  String get appSettingsOfflineTitle;

  /// No description provided for @appSettingsOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin có thể chưa phải mới nhất. Kết nối lại trước khi lưu.'**
  String get appSettingsOfflineMessage;

  /// No description provided for @appSettingsOfflineCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể cập nhật'**
  String get appSettingsOfflineCardTitle;

  /// No description provided for @appSettingsOfflineCardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Các lựa chọn đang hiển thị chưa được gửi.'**
  String get appSettingsOfflineCardMessage;

  /// No description provided for @appSettingsPermissionOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN QUYỀN TRÊN THIẾT BỊ'**
  String get appSettingsPermissionOverline;

  /// No description provided for @appSettingsPermissionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cho phép thông báo trên thiết bị?'**
  String get appSettingsPermissionTitle;

  /// No description provided for @appSettingsPermissionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Quyền này chỉ dùng để bật thông báo trên thiết bị đang dùng.'**
  String get appSettingsPermissionMessage;

  /// No description provided for @appSettingsPermissionCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ thông báo cần quyền này'**
  String get appSettingsPermissionCardTitle;

  /// No description provided for @appSettingsPermissionCardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Cỡ chữ, chuyển động, phụ đề, ngôn ngữ và tiết kiệm dữ liệu không bị ảnh hưởng.'**
  String get appSettingsPermissionCardMessage;

  /// No description provided for @appSettingsDeniedOverline.
  ///
  /// In vi, this message translates to:
  /// **'THÔNG BÁO ĐANG TẮT'**
  String get appSettingsDeniedOverline;

  /// No description provided for @appSettingsDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị chưa cho phép thông báo'**
  String get appSettingsDeniedTitle;

  /// No description provided for @appSettingsDeniedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể mở cài đặt của thiết bị hoặc giữ thông báo ở trạng thái tắt.'**
  String get appSettingsDeniedMessage;

  /// No description provided for @appSettingsDeniedCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Các lựa chọn khác vẫn được giữ'**
  String get appSettingsDeniedCardTitle;

  /// No description provided for @appSettingsDeniedCardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Việc từ chối chỉ ảnh hưởng đến thông báo trên thiết bị này.'**
  String get appSettingsDeniedCardMessage;

  /// No description provided for @appSettingsExpiredOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN ĐĂNG NHẬP LẠI'**
  String get appSettingsExpiredOverline;

  /// No description provided for @appSettingsExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lần đăng nhập đã hết hạn'**
  String get appSettingsExpiredTitle;

  /// No description provided for @appSettingsExpiredMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại để xem và lưu tùy chỉnh.'**
  String get appSettingsExpiredMessage;

  /// No description provided for @appSettingsReadOnlyOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHỈ XEM LỰA CHỌN'**
  String get appSettingsReadOnlyOverline;

  /// No description provided for @appSettingsReadOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang xem tùy chỉnh'**
  String get appSettingsReadOnlyTitle;

  /// No description provided for @appSettingsReadOnlyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản đang dùng chưa thể thay đổi các lựa chọn này.'**
  String get appSettingsReadOnlyMessage;

  /// No description provided for @appSettingsConfirmationOverline.
  ///
  /// In vi, this message translates to:
  /// **'KIỂM TRA TRƯỚC KHI LƯU'**
  String get appSettingsConfirmationOverline;

  /// No description provided for @appSettingsConfirmationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu các lựa chọn này?'**
  String get appSettingsConfirmationTitle;

  /// No description provided for @appSettingsConfirmationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ những lựa chọn bạn vừa điều chỉnh sẽ được cập nhật.'**
  String get appSettingsConfirmationMessage;

  /// No description provided for @appSettingsConfirmationCardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng lưu'**
  String get appSettingsConfirmationCardTitle;

  /// No description provided for @appSettingsConfirmationCardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể quay lại chỉnh sửa trước khi xác nhận.'**
  String get appSettingsConfirmationCardMessage;

  /// No description provided for @appSettingsReducedMotionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Các chuyển động không cần thiết đã được giảm; nội dung và thao tác vẫn giữ nguyên.'**
  String get appSettingsReducedMotionMessage;

  /// No description provided for @appSettingsLargeTextMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung tự sắp xếp lại để bạn cuộn và đọc đầy đủ ở cỡ chữ lớn.'**
  String get appSettingsLargeTextMessage;

  /// No description provided for @appSettingsDisplaySectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hiển thị và chuyển động'**
  String get appSettingsDisplaySectionTitle;

  /// No description provided for @appSettingsLanguageDataSectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ và dữ liệu'**
  String get appSettingsLanguageDataSectionTitle;

  /// No description provided for @appSettingsTextSizeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cỡ chữ'**
  String get appSettingsTextSizeLabel;

  /// No description provided for @appSettingsTextSizeHelper.
  ///
  /// In vi, this message translates to:
  /// **'Chọn cỡ chữ dễ đọc với bạn.'**
  String get appSettingsTextSizeHelper;

  /// No description provided for @appSettingsTextSizeStandard.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu chuẩn'**
  String get appSettingsTextSizeStandard;

  /// No description provided for @appSettingsTextSizeLarge.
  ///
  /// In vi, this message translates to:
  /// **'Lớn'**
  String get appSettingsTextSizeLarge;

  /// No description provided for @appSettingsReduceMotionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giảm chuyển động'**
  String get appSettingsReduceMotionLabel;

  /// No description provided for @appSettingsReduceMotionHelper.
  ///
  /// In vi, this message translates to:
  /// **'Giảm các hiệu ứng không cần thiết nhưng giữ nguyên nội dung.'**
  String get appSettingsReduceMotionHelper;

  /// No description provided for @appSettingsCaptionsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Luôn hiện phụ đề khi có'**
  String get appSettingsCaptionsLabel;

  /// No description provided for @appSettingsCaptionsHelper.
  ///
  /// In vi, this message translates to:
  /// **'Hiển thị lời nói và âm thanh quan trọng bằng chữ.'**
  String get appSettingsCaptionsHelper;

  /// No description provided for @appSettingsLanguageLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get appSettingsLanguageLabel;

  /// No description provided for @appSettingsLanguageHelper.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngôn ngữ hiển thị trong ứng dụng.'**
  String get appSettingsLanguageHelper;

  /// No description provided for @appSettingsLanguageVietnamese.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get appSettingsLanguageVietnamese;

  /// No description provided for @appSettingsLanguageEnglish.
  ///
  /// In vi, this message translates to:
  /// **'English'**
  String get appSettingsLanguageEnglish;

  /// No description provided for @appSettingsDataSaverLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tiết kiệm dữ liệu'**
  String get appSettingsDataSaverLabel;

  /// No description provided for @appSettingsDataSaverHelper.
  ///
  /// In vi, this message translates to:
  /// **'Giảm tải nội dung dung lượng lớn khi dùng mạng di động.'**
  String get appSettingsDataSaverHelper;

  /// No description provided for @appSettingsNotificationsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo trên thiết bị này'**
  String get appSettingsNotificationsLabel;

  /// No description provided for @appSettingsNotificationsHelper.
  ///
  /// In vi, this message translates to:
  /// **'Nhận thông tin cần chú ý trên thiết bị đang dùng.'**
  String get appSettingsNotificationsHelper;

  /// No description provided for @appSettingsChangedCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} lựa chọn sẽ được cập nhật'**
  String appSettingsChangedCount(int count);

  /// No description provided for @appSettingsNoChangeNotice.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi trên màn hình chỉ được gửi sau khi bạn kiểm tra và xác nhận.'**
  String get appSettingsNoChangeNotice;

  /// No description provided for @appSettingsSavedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Các lựa chọn khác và quyền truy cập tài khoản không bị thay đổi.'**
  String get appSettingsSavedNotice;

  /// No description provided for @appSettingsNotificationPermissionNotice.
  ///
  /// In vi, this message translates to:
  /// **'Quyết định này chỉ ảnh hưởng đến thông báo trên thiết bị đang dùng.'**
  String get appSettingsNotificationPermissionNotice;

  /// No description provided for @appSettingsReadOnlyNotice.
  ///
  /// In vi, this message translates to:
  /// **'Không có lựa chọn nào được thay đổi khi bạn chỉ xem.'**
  String get appSettingsReadOnlyNotice;

  /// No description provided for @appSettingsConfirmationNotice.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào được gửi. Bạn vẫn có thể quay lại chỉnh sửa.'**
  String get appSettingsConfirmationNotice;

  /// No description provided for @appSettingsRetryNotice.
  ///
  /// In vi, this message translates to:
  /// **'Các lựa chọn chưa được gửi và vẫn đang được giữ trên màn hình.'**
  String get appSettingsRetryNotice;

  /// No description provided for @appSettingsProtectedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Không có tùy chỉnh hoặc quyền thiết bị nào bị thay đổi.'**
  String get appSettingsProtectedNotice;

  /// No description provided for @appSettingsSaveAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục để lưu'**
  String get appSettingsSaveAction;

  /// No description provided for @appSettingsRestoreAction.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại lựa chọn ban đầu'**
  String get appSettingsRestoreAction;

  /// No description provided for @appSettingsConfirmAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lưu'**
  String get appSettingsConfirmAction;

  /// No description provided for @appSettingsKeepEditingAction.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục chỉnh sửa'**
  String get appSettingsKeepEditingAction;

  /// No description provided for @appSettingsAllowNotificationsAction.
  ///
  /// In vi, this message translates to:
  /// **'Cho phép thông báo'**
  String get appSettingsAllowNotificationsAction;

  /// No description provided for @appSettingsOpenDeviceSettingsAction.
  ///
  /// In vi, this message translates to:
  /// **'Mở cài đặt thiết bị'**
  String get appSettingsOpenDeviceSettingsAction;

  /// No description provided for @appSettingsKeepNotificationsOffAction.
  ///
  /// In vi, this message translates to:
  /// **'Giữ thông báo ở trạng thái tắt'**
  String get appSettingsKeepNotificationsOffAction;

  /// No description provided for @appSettingsRetryAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get appSettingsRetryAction;

  /// No description provided for @appSettingsSignInAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại'**
  String get appSettingsSignInAction;

  /// No description provided for @appSettingsDoneAction.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get appSettingsDoneAction;

  /// No description provided for @appSettingsBackAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get appSettingsBackAction;

  /// No description provided for @appSettingsLoadingAction.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra…'**
  String get appSettingsLoadingAction;

  /// No description provided for @appSettingsLoadingSemanticLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải các lựa chọn'**
  String get appSettingsLoadingSemanticLabel;

  /// No description provided for @appSettingsPermissionWorkingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra quyền thông báo'**
  String get appSettingsPermissionWorkingLabel;

  /// No description provided for @appSettingsSavingSemanticLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu các lựa chọn'**
  String get appSettingsSavingSemanticLabel;

  /// No description provided for @inviteResponseBackLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get inviteResponseBackLabel;

  /// No description provided for @inviteResponseHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get inviteResponseHelpAction;

  /// No description provided for @inviteResponseHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể đóng màn hình và hỏi người gửi lời mời nếu cần kiểm tra thêm.'**
  String get inviteResponseHelpMessage;

  /// No description provided for @inviteResponseDefaultOverline.
  ///
  /// In vi, this message translates to:
  /// **'LỜI MỜI VÀO GIA ĐÌNH'**
  String get inviteResponseDefaultOverline;

  /// No description provided for @inviteResponseDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn được mời tham gia'**
  String get inviteResponseDefaultTitle;

  /// No description provided for @inviteResponseDefaultMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xem rõ quyền được chia sẻ trước khi lựa chọn.'**
  String get inviteResponseDefaultMessage;

  /// No description provided for @inviteResponseLoadingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG KIỂM TRA LỜI MỜI'**
  String get inviteResponseLoadingOverline;

  /// No description provided for @inviteResponseLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở thông tin mới nhất'**
  String get inviteResponseLoadingTitle;

  /// No description provided for @inviteResponseLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chờ trong khi lời mời được kiểm tra.'**
  String get inviteResponseLoadingMessage;

  /// No description provided for @inviteResponseSuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ TRẢ LỜI LỜI MỜI'**
  String get inviteResponseSuccessOverline;

  /// No description provided for @inviteResponseAcceptSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã tham gia gia đình'**
  String get inviteResponseAcceptSuccessTitle;

  /// No description provided for @inviteResponseDeclineSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã từ chối lời mời'**
  String get inviteResponseDeclineSuccessTitle;

  /// No description provided for @inviteResponseAcceptSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Quyền đã xem trước được áp dụng sau khi hệ thống ghi nhận đầy đủ.'**
  String get inviteResponseAcceptSuccessMessage;

  /// No description provided for @inviteResponseDeclineSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa được thêm vào gia đình và lời mời không thể dùng lại.'**
  String get inviteResponseDeclineSuccessMessage;

  /// No description provided for @inviteResponseRecoverableOverline.
  ///
  /// In vi, this message translates to:
  /// **'CÓ THỂ THỬ LẠI'**
  String get inviteResponseRecoverableOverline;

  /// No description provided for @inviteResponseRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể trả lời lời mời'**
  String get inviteResponseRecoverableTitle;

  /// No description provided for @inviteResponseRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối vừa bị gián đoạn. Bạn có thể thử lại an toàn.'**
  String get inviteResponseRecoverableMessage;

  /// No description provided for @inviteResponseBlockingOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHƯA THỂ THAM GIA'**
  String get inviteResponseBlockingOverline;

  /// No description provided for @inviteResponseBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gia đình chưa thể thêm thành viên'**
  String get inviteResponseBlockingTitle;

  /// No description provided for @inviteResponseBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa được thêm vào gia đình và không có quyền nào được thay đổi.'**
  String get inviteResponseBlockingMessage;

  /// No description provided for @inviteResponseOfflineOverline.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG CÓ KẾT NỐI MẠNG'**
  String get inviteResponseOfflineOverline;

  /// No description provided for @inviteResponseOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối để kiểm tra lời mời'**
  String get inviteResponseOfflineTitle;

  /// No description provided for @inviteResponseOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Cần có mạng để xem thông tin mới nhất và gửi lựa chọn.'**
  String get inviteResponseOfflineMessage;

  /// No description provided for @inviteResponseDeniedOverline.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG THỂ MỞ LỜI MỜI'**
  String get inviteResponseDeniedOverline;

  /// No description provided for @inviteResponseDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản này chưa thể tiếp tục'**
  String get inviteResponseDeniedTitle;

  /// No description provided for @inviteResponseDeniedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập bằng tài khoản đã nhận lời mời hoặc quay lại.'**
  String get inviteResponseDeniedMessage;

  /// No description provided for @inviteResponseExpiredOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN ĐĂNG NHẬP LẠI'**
  String get inviteResponseExpiredOverline;

  /// No description provided for @inviteResponseExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lần đăng nhập đã hết hạn'**
  String get inviteResponseExpiredTitle;

  /// No description provided for @inviteResponseExpiredMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại để bảo vệ thông tin và tiếp tục.'**
  String get inviteResponseExpiredMessage;

  /// No description provided for @inviteResponseReadOnlyOverline.
  ///
  /// In vi, this message translates to:
  /// **'LỜI MỜI KHÔNG CÒN HIỆU LỰC'**
  String get inviteResponseReadOnlyOverline;

  /// No description provided for @inviteResponseReadOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời này không thể dùng'**
  String get inviteResponseReadOnlyTitle;

  /// No description provided for @inviteResponseReadOnlyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời đã hết hạn, bị thu hồi hoặc đã được trả lời.'**
  String get inviteResponseReadOnlyMessage;

  /// No description provided for @inviteResponseConfirmationOverline.
  ///
  /// In vi, this message translates to:
  /// **'KIỂM TRA TRƯỚC KHI THAM GIA'**
  String get inviteResponseConfirmationOverline;

  /// No description provided for @inviteResponseConfirmationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn muốn tham gia gia đình?'**
  String get inviteResponseConfirmationTitle;

  /// No description provided for @inviteResponseConfirmationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận để nhận đúng những quyền được liệt kê bên dưới.'**
  String get inviteResponseConfirmationMessage;

  /// No description provided for @inviteResponseReducedMotionNotice.
  ///
  /// In vi, this message translates to:
  /// **'Đã giảm chuyển động. Nội dung và lựa chọn vẫn được giữ nguyên.'**
  String get inviteResponseReducedMotionNotice;

  /// No description provided for @inviteResponseLargeTextNotice.
  ///
  /// In vi, this message translates to:
  /// **'Cuộn để xem đầy đủ. Chưa có lựa chọn nào được gửi.'**
  String get inviteResponseLargeTextNotice;

  /// No description provided for @inviteResponseSummaryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin quyền trong lời mời'**
  String get inviteResponseSummaryLabel;

  /// No description provided for @inviteResponseFamilyLabel.
  ///
  /// In vi, this message translates to:
  /// **'Gia đình'**
  String get inviteResponseFamilyLabel;

  /// No description provided for @inviteResponseFamilyValue.
  ///
  /// In vi, this message translates to:
  /// **'Gia đình được mời'**
  String get inviteResponseFamilyValue;

  /// No description provided for @inviteResponseRoleLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quyền trong gia đình'**
  String get inviteResponseRoleLabel;

  /// No description provided for @inviteResponseCaregiverRole.
  ///
  /// In vi, this message translates to:
  /// **'Người chăm sóc'**
  String get inviteResponseCaregiverRole;

  /// No description provided for @inviteResponseAdminRole.
  ///
  /// In vi, this message translates to:
  /// **'Đồng quản lý'**
  String get inviteResponseAdminRole;

  /// No description provided for @inviteResponseScopeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ trẻ được xem'**
  String get inviteResponseScopeLabel;

  /// No description provided for @inviteResponseScopeCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} hồ sơ được chia sẻ'**
  String inviteResponseScopeCount(int count);

  /// No description provided for @inviteResponseExpiryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời có thời hạn và chỉ dùng một lần.'**
  String get inviteResponseExpiryLabel;

  /// No description provided for @inviteResponseNoChangeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào'**
  String get inviteResponseNoChangeTitle;

  /// No description provided for @inviteResponseNoChangeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể chấp nhận, từ chối hoặc quay lại.'**
  String get inviteResponseNoChangeMessage;

  /// No description provided for @inviteResponseConfirmationNotice.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ thay đổi sau khi bạn xác nhận. Bạn vẫn có thể quay lại.'**
  String get inviteResponseConfirmationNotice;

  /// No description provided for @inviteResponseLoadingNotice.
  ///
  /// In vi, this message translates to:
  /// **'Không có lựa chọn nào được gửi khi đang kiểm tra.'**
  String get inviteResponseLoadingNotice;

  /// No description provided for @inviteResponseRetryNotice.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa được thêm vào gia đình. Lời mời vẫn chưa được sử dụng.'**
  String get inviteResponseRetryNotice;

  /// No description provided for @inviteResponseProtectedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Không có quyền nào được thay đổi.'**
  String get inviteResponseProtectedNotice;

  /// No description provided for @inviteResponseAcceptAction.
  ///
  /// In vi, this message translates to:
  /// **'Chấp nhận lời mời'**
  String get inviteResponseAcceptAction;

  /// No description provided for @inviteResponseConfirmAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận tham gia'**
  String get inviteResponseConfirmAction;

  /// No description provided for @inviteResponseDeclineAction.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối'**
  String get inviteResponseDeclineAction;

  /// No description provided for @inviteResponseReviewAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại lời mời'**
  String get inviteResponseReviewAction;

  /// No description provided for @inviteResponseRetryAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get inviteResponseRetryAction;

  /// No description provided for @inviteResponseReconnectAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử kết nối lại'**
  String get inviteResponseReconnectAction;

  /// No description provided for @inviteResponseSignInAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại'**
  String get inviteResponseSignInAction;

  /// No description provided for @inviteResponseDoneAction.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get inviteResponseDoneAction;

  /// No description provided for @inviteResponseCloseAction.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get inviteResponseCloseAction;

  /// No description provided for @inviteResponseWorkingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi lựa chọn'**
  String get inviteResponseWorkingLabel;

  /// No description provided for @inviteResponseFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Lời mời chỉ được ghi nhận sau khi thao tác hoàn tất.'**
  String get inviteResponseFootnote;

  /// No description provided for @familyMemberDetailBackLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại danh sách thành viên'**
  String get familyMemberDetailBackLabel;

  /// No description provided for @familyMemberDetailHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get familyMemberDetailHelpAction;

  /// No description provided for @familyMemberDetailHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Quyền hiện tại không thay đổi cho tới khi bạn xác nhận và thao tác hoàn tất.'**
  String get familyMemberDetailHelpMessage;

  /// No description provided for @familyMemberDetailDefaultOverline.
  ///
  /// In vi, this message translates to:
  /// **'QUYỀN RÕ RÀNG'**
  String get familyMemberDetailDefaultOverline;

  /// No description provided for @familyMemberDetailDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền của {name}'**
  String familyMemberDetailDefaultTitle(String name);

  /// No description provided for @familyMemberDetailGenericName.
  ///
  /// In vi, this message translates to:
  /// **'thành viên'**
  String get familyMemberDetailGenericName;

  /// No description provided for @familyMemberDetailDefaultMessage.
  ///
  /// In vi, this message translates to:
  /// **'Xem người này có thể làm gì và số hồ sơ trẻ được xem trước khi thay đổi.'**
  String get familyMemberDetailDefaultMessage;

  /// No description provided for @familyMemberDetailLoadingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG MỞ THÔNG TIN'**
  String get familyMemberDetailLoadingOverline;

  /// No description provided for @familyMemberDetailLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang lấy quyền mới nhất'**
  String get familyMemberDetailLoadingTitle;

  /// No description provided for @familyMemberDetailLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chờ trong khi thông tin thành viên được cập nhật.'**
  String get familyMemberDetailLoadingMessage;

  /// No description provided for @familyMemberDetailSuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'THAY ĐỔI ĐÃ ĐƯỢC LƯU'**
  String get familyMemberDetailSuccessOverline;

  /// No description provided for @familyMemberDetailUpdateSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền mới đã có hiệu lực'**
  String get familyMemberDetailUpdateSuccessTitle;

  /// No description provided for @familyMemberDetailRevokeSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền truy cập đã dừng'**
  String get familyMemberDetailRevokeSuccessTitle;

  /// No description provided for @familyMemberDetailUpdateSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên sẽ nhận quyền mới khi hệ thống kiểm tra lại.'**
  String get familyMemberDetailUpdateSuccessMessage;

  /// No description provided for @familyMemberDetailRevokeSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản của thành viên không bị xóa và dữ liệu gia đình vẫn được giữ nguyên.'**
  String get familyMemberDetailRevokeSuccessMessage;

  /// No description provided for @familyMemberDetailRecoverableOverline.
  ///
  /// In vi, this message translates to:
  /// **'THÔNG TIN VỪA THAY ĐỔI'**
  String get familyMemberDetailRecoverableOverline;

  /// No description provided for @familyMemberDetailRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hãy xem bản mới nhất trước'**
  String get familyMemberDetailRecoverableTitle;

  /// No description provided for @familyMemberDetailRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi của bạn chưa được lưu và quyền trước đó vẫn giữ nguyên.'**
  String get familyMemberDetailRecoverableMessage;

  /// No description provided for @familyMemberDetailBlockingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ DỪNG AN TOÀN'**
  String get familyMemberDetailBlockingOverline;

  /// No description provided for @familyMemberDetailBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể lưu thay đổi'**
  String get familyMemberDetailBlockingTitle;

  /// No description provided for @familyMemberDetailBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không có quyền nào được thay đổi. Bạn có thể quay lại và thử sau.'**
  String get familyMemberDetailBlockingMessage;

  /// No description provided for @familyMemberDetailOfflineOverline.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG CÓ KẾT NỐI MẠNG'**
  String get familyMemberDetailOfflineOverline;

  /// No description provided for @familyMemberDetailOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang xem thông tin gần nhất'**
  String get familyMemberDetailOfflineTitle;

  /// No description provided for @familyMemberDetailOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hãy kết nối lại trước khi thay đổi hoặc ngừng quyền truy cập.'**
  String get familyMemberDetailOfflineMessage;

  /// No description provided for @familyMemberDetailVerifyOverline.
  ///
  /// In vi, this message translates to:
  /// **'BẢO VỆ THAY ĐỔI QUAN TRỌNG'**
  String get familyMemberDetailVerifyOverline;

  /// No description provided for @familyMemberDetailVerifyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lại để tiếp tục'**
  String get familyMemberDetailVerifyTitle;

  /// No description provided for @familyMemberDetailVerifyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có quyền nào được thay đổi trước khi bạn xác nhận.'**
  String get familyMemberDetailVerifyMessage;

  /// No description provided for @familyMemberDetailDeniedOverline.
  ///
  /// In vi, this message translates to:
  /// **'THÔNG TIN ĐƯỢC BẢO VỆ'**
  String get familyMemberDetailDeniedOverline;

  /// No description provided for @familyMemberDetailDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa thể quản lý thành viên này'**
  String get familyMemberDetailDeniedTitle;

  /// No description provided for @familyMemberDetailDeniedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin thành viên được ẩn và không có quyền nào thay đổi.'**
  String get familyMemberDetailDeniedMessage;

  /// No description provided for @familyMemberDetailExpiredOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN ĐĂNG NHẬP LẠI'**
  String get familyMemberDetailExpiredOverline;

  /// No description provided for @familyMemberDetailExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lần đăng nhập đã hết hạn'**
  String get familyMemberDetailExpiredTitle;

  /// No description provided for @familyMemberDetailExpiredMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại để bảo vệ thông tin và tiếp tục.'**
  String get familyMemberDetailExpiredMessage;

  /// No description provided for @familyMemberDetailReadOnlyOverline.
  ///
  /// In vi, this message translates to:
  /// **'QUYỀN CỦA BẠN'**
  String get familyMemberDetailReadOnlyOverline;

  /// No description provided for @familyMemberDetailReadOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chỉ có thể xem thông tin này'**
  String get familyMemberDetailReadOnlyTitle;

  /// No description provided for @familyMemberDetailReadOnlyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản đang dùng chưa thể thay đổi quyền của người này.'**
  String get familyMemberDetailReadOnlyMessage;

  /// No description provided for @familyMemberDetailConfirmationOverline.
  ///
  /// In vi, this message translates to:
  /// **'XEM LẠI TRƯỚC KHI LƯU'**
  String get familyMemberDetailConfirmationOverline;

  /// No description provided for @familyMemberDetailConfirmationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận thay đổi quyền?'**
  String get familyMemberDetailConfirmationTitle;

  /// No description provided for @familyMemberDetailConfirmationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Quyền sở hữu không thay đổi. Chưa có thay đổi nào được gửi.'**
  String get familyMemberDetailConfirmationMessage;

  /// No description provided for @familyMemberDetailRevokeOverline.
  ///
  /// In vi, this message translates to:
  /// **'XÁC NHẬN NGỪNG TRUY CẬP'**
  String get familyMemberDetailRevokeOverline;

  /// No description provided for @familyMemberDetailRevokeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngừng quyền của thành viên?'**
  String get familyMemberDetailRevokeTitle;

  /// No description provided for @familyMemberDetailRevokeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Người này sẽ không thể mở nội dung gia đình hoặc xem hồ sơ trẻ được chia sẻ.'**
  String get familyMemberDetailRevokeMessage;

  /// No description provided for @familyMemberDetailCurrentRoleLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quyền hiện tại'**
  String get familyMemberDetailCurrentRoleLabel;

  /// No description provided for @familyMemberDetailChooseRoleLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chọn một mức phù hợp'**
  String get familyMemberDetailChooseRoleLabel;

  /// No description provided for @familyMemberDetailCaregiverRole.
  ///
  /// In vi, this message translates to:
  /// **'Người chăm sóc'**
  String get familyMemberDetailCaregiverRole;

  /// No description provided for @familyMemberDetailCaregiverDescription.
  ///
  /// In vi, this message translates to:
  /// **'Dùng nội dung và xem những hồ sơ được chia sẻ.'**
  String get familyMemberDetailCaregiverDescription;

  /// No description provided for @familyMemberDetailAdminRole.
  ///
  /// In vi, this message translates to:
  /// **'Đồng quản lý'**
  String get familyMemberDetailAdminRole;

  /// No description provided for @familyMemberDetailAdminDescription.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý thành viên và hồ sơ, không đổi quyền sở hữu.'**
  String get familyMemberDetailAdminDescription;

  /// No description provided for @familyMemberDetailActiveStatus.
  ///
  /// In vi, this message translates to:
  /// **'Đang tham gia'**
  String get familyMemberDetailActiveStatus;

  /// No description provided for @familyMemberDetailScopeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ trẻ được xem'**
  String get familyMemberDetailScopeTitle;

  /// No description provided for @familyMemberDetailScopeCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} hồ sơ đã được chia sẻ'**
  String familyMemberDetailScopeCount(int count);

  /// No description provided for @familyMemberDetailAdjustScopeAction.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh'**
  String get familyMemberDetailAdjustScopeAction;

  /// No description provided for @familyMemberDetailBeforeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trước'**
  String get familyMemberDetailBeforeLabel;

  /// No description provided for @familyMemberDetailAfterLabel.
  ///
  /// In vi, this message translates to:
  /// **'Sau'**
  String get familyMemberDetailAfterLabel;

  /// No description provided for @familyMemberDetailNoChangeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào'**
  String get familyMemberDetailNoChangeTitle;

  /// No description provided for @familyMemberDetailNoChangeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Quyền hiện tại vẫn được giữ nguyên.'**
  String get familyMemberDetailNoChangeMessage;

  /// No description provided for @familyMemberDetailReducedMotionNotice.
  ///
  /// In vi, this message translates to:
  /// **'Đã giảm chuyển động. Nội dung và hành động vẫn được giữ nguyên.'**
  String get familyMemberDetailReducedMotionNotice;

  /// No description provided for @familyMemberDetailLargeTextNotice.
  ///
  /// In vi, this message translates to:
  /// **'Cuộn để xem đầy đủ. Quyền hiện tại vẫn được giữ nguyên.'**
  String get familyMemberDetailLargeTextNotice;

  /// No description provided for @familyMemberDetailRevokeImpactTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dừng quyền ngay sau khi xác nhận'**
  String get familyMemberDetailRevokeImpactTitle;

  /// No description provided for @familyMemberDetailRevokeImpactMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên không thể tiếp tục mở nội dung gia đình.'**
  String get familyMemberDetailRevokeImpactMessage;

  /// No description provided for @familyMemberDetailPreservedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu gia đình vẫn được giữ nguyên'**
  String get familyMemberDetailPreservedTitle;

  /// No description provided for @familyMemberDetailPreservedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ trẻ và nội dung đã sở hữu không bị xóa.'**
  String get familyMemberDetailPreservedMessage;

  /// No description provided for @familyMemberDetailSaveAction.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thay đổi'**
  String get familyMemberDetailSaveAction;

  /// No description provided for @familyMemberDetailConfirmAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận thay đổi'**
  String get familyMemberDetailConfirmAction;

  /// No description provided for @familyMemberDetailRevokeAction.
  ///
  /// In vi, this message translates to:
  /// **'Ngừng quyền truy cập'**
  String get familyMemberDetailRevokeAction;

  /// No description provided for @familyMemberDetailKeepAccessAction.
  ///
  /// In vi, this message translates to:
  /// **'Giữ nguyên quyền'**
  String get familyMemberDetailKeepAccessAction;

  /// No description provided for @familyMemberDetailEditAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại chỉnh sửa'**
  String get familyMemberDetailEditAction;

  /// No description provided for @familyMemberDetailRetryAction.
  ///
  /// In vi, this message translates to:
  /// **'Tải thông tin mới'**
  String get familyMemberDetailRetryAction;

  /// No description provided for @familyMemberDetailReconnectAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử kết nối lại'**
  String get familyMemberDetailReconnectAction;

  /// No description provided for @familyMemberDetailVerifyAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lại'**
  String get familyMemberDetailVerifyAction;

  /// No description provided for @familyMemberDetailSignInAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại'**
  String get familyMemberDetailSignInAction;

  /// No description provided for @familyMemberDetailDoneAction.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get familyMemberDetailDoneAction;

  /// No description provided for @familyMemberDetailBackAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get familyMemberDetailBackAction;

  /// No description provided for @familyMemberDetailWorkingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đang ghi nhận thay đổi'**
  String get familyMemberDetailWorkingLabel;

  /// No description provided for @familyMemberDetailFootnote.
  ///
  /// In vi, this message translates to:
  /// **'Bạn luôn được xem lại trước khi một thay đổi được ghi nhận.'**
  String get familyMemberDetailFootnote;

  /// No description provided for @recentAuthActionSharedDeviceDisable.
  ///
  /// In vi, this message translates to:
  /// **'tắt chế độ dùng chung trên thiết bị'**
  String get recentAuthActionSharedDeviceDisable;

  /// No description provided for @sharedDeviceModeDevelopmentAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem chế độ thiết bị dùng chung'**
  String get sharedDeviceModeDevelopmentAction;

  /// No description provided for @sharedDeviceModeBackLabel.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại phần bảo mật'**
  String get sharedDeviceModeBackLabel;

  /// No description provided for @sharedDeviceModeHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get sharedDeviceModeHelpAction;

  /// No description provided for @sharedDeviceModeHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi người lớn dùng tài khoản riêng. Trẻ không cần tài khoản để sử dụng thiết bị dùng chung.'**
  String get sharedDeviceModeHelpMessage;

  /// No description provided for @sharedDeviceModeDefaultOverline.
  ///
  /// In vi, this message translates to:
  /// **'THIẾT BỊ DÙNG CHUNG'**
  String get sharedDeviceModeDefaultOverline;

  /// No description provided for @sharedDeviceModeDefaultTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giữ phần dành cho người lớn được bảo vệ'**
  String get sharedDeviceModeDefaultTitle;

  /// No description provided for @sharedDeviceModeDefaultMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi người lớn vào bằng tài khoản của mình. Phần dành cho người lớn sẽ tự khóa sau 5 phút.'**
  String get sharedDeviceModeDefaultMessage;

  /// No description provided for @sharedDeviceModeLoadingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐANG KIỂM TRA THIẾT BỊ'**
  String get sharedDeviceModeLoadingOverline;

  /// No description provided for @sharedDeviceModeLoadingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang mở trạng thái dùng chung'**
  String get sharedDeviceModeLoadingTitle;

  /// No description provided for @sharedDeviceModeLoadingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chờ trong giây lát.'**
  String get sharedDeviceModeLoadingMessage;

  /// No description provided for @sharedDeviceModeEmptyOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHƯA BẬT TRÊN THIẾT BỊ NÀY'**
  String get sharedDeviceModeEmptyOverline;

  /// No description provided for @sharedDeviceModeEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị đang dùng như bình thường'**
  String get sharedDeviceModeEmptyTitle;

  /// No description provided for @sharedDeviceModeEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể bật chế độ dùng chung sau khi xem lại cách bảo vệ phần dành cho người lớn.'**
  String get sharedDeviceModeEmptyMessage;

  /// No description provided for @sharedDeviceModeSuccessOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ CẬP NHẬT'**
  String get sharedDeviceModeSuccessOverline;

  /// No description provided for @sharedDeviceModeSuccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi đã được ghi nhận'**
  String get sharedDeviceModeSuccessTitle;

  /// No description provided for @sharedDeviceModeSuccessMessage.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái mới đã được lưu. Bạn có thể tiếp tục an toàn.'**
  String get sharedDeviceModeSuccessMessage;

  /// No description provided for @sharedDeviceModeRecoverableOverline.
  ///
  /// In vi, this message translates to:
  /// **'CÓ THỂ THỬ LẠI'**
  String get sharedDeviceModeRecoverableOverline;

  /// No description provided for @sharedDeviceModeRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể ghi nhận thay đổi'**
  String get sharedDeviceModeRecoverableTitle;

  /// No description provided for @sharedDeviceModeRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị vẫn giữ trạng thái an toàn gần nhất. Tải lại trước khi tiếp tục.'**
  String get sharedDeviceModeRecoverableMessage;

  /// No description provided for @sharedDeviceModeBlockingOverline.
  ///
  /// In vi, this message translates to:
  /// **'ĐÃ DỪNG AN TOÀN'**
  String get sharedDeviceModeBlockingOverline;

  /// No description provided for @sharedDeviceModeBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể mở chế độ dùng chung'**
  String get sharedDeviceModeBlockingTitle;

  /// No description provided for @sharedDeviceModeBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không có thay đổi nào được ghi nhận. Bạn có thể quay lại hoặc xem trợ giúp.'**
  String get sharedDeviceModeBlockingMessage;

  /// No description provided for @sharedDeviceModeOfflineOverline.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG CÓ KẾT NỐI MẠNG'**
  String get sharedDeviceModeOfflineOverline;

  /// No description provided for @sharedDeviceModeOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Các thay đổi đang tạm dừng'**
  String get sharedDeviceModeOfflineTitle;

  /// No description provided for @sharedDeviceModeOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không có yêu cầu nào được xếp hàng. Nếu vừa thoát phần dành cho người lớn, thiết bị này đã khóa cục bộ.'**
  String get sharedDeviceModeOfflineMessage;

  /// No description provided for @sharedDeviceModePermissionOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN XÁC NHẬN LẠI'**
  String get sharedDeviceModePermissionOverline;

  /// No description provided for @sharedDeviceModePermissionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận bạn trước khi tiếp tục'**
  String get sharedDeviceModePermissionTitle;

  /// No description provided for @sharedDeviceModePermissionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bước này bảo vệ cài đặt dùng chung. Chưa có thay đổi nào được thực hiện.'**
  String get sharedDeviceModePermissionMessage;

  /// No description provided for @sharedDeviceModeDeniedOverline.
  ///
  /// In vi, this message translates to:
  /// **'CÀI ĐẶT ĐƯỢC BẢO VỆ'**
  String get sharedDeviceModeDeniedOverline;

  /// No description provided for @sharedDeviceModeDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa thể thay đổi cài đặt này'**
  String get sharedDeviceModeDeniedTitle;

  /// No description provided for @sharedDeviceModeDeniedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái hiện tại vẫn được giữ nguyên. Chủ gia đình có thể thay đổi cài đặt dùng chung.'**
  String get sharedDeviceModeDeniedMessage;

  /// No description provided for @sharedDeviceModeExpiredOverline.
  ///
  /// In vi, this message translates to:
  /// **'CẦN ĐĂNG NHẬP LẠI'**
  String get sharedDeviceModeExpiredOverline;

  /// No description provided for @sharedDeviceModeExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lần đăng nhập đã hết hạn'**
  String get sharedDeviceModeExpiredTitle;

  /// No description provided for @sharedDeviceModeExpiredMessage.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại bằng tài khoản người lớn để tải trạng thái mới nhất.'**
  String get sharedDeviceModeExpiredMessage;

  /// No description provided for @sharedDeviceModeReadOnlyOverline.
  ///
  /// In vi, this message translates to:
  /// **'CHỈ XEM THÔNG TIN'**
  String get sharedDeviceModeReadOnlyOverline;

  /// No description provided for @sharedDeviceModeReadOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang xem trạng thái dùng chung'**
  String get sharedDeviceModeReadOnlyTitle;

  /// No description provided for @sharedDeviceModeReadOnlyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa thể thay đổi cài đặt này. Trạng thái hiện tại không bị ảnh hưởng.'**
  String get sharedDeviceModeReadOnlyMessage;

  /// No description provided for @sharedDeviceModeConfirmationOverline.
  ///
  /// In vi, this message translates to:
  /// **'KIỂM TRA TRƯỚC KHI THAY ĐỔI'**
  String get sharedDeviceModeConfirmationOverline;

  /// No description provided for @sharedDeviceModeEnableConfirmationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bật chế độ dùng chung trên thiết bị này?'**
  String get sharedDeviceModeEnableConfirmationTitle;

  /// No description provided for @sharedDeviceModeEnableConfirmationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi người lớn sẽ dùng tài khoản riêng. Phần dành cho người lớn tự khóa sau 5 phút.'**
  String get sharedDeviceModeEnableConfirmationMessage;

  /// No description provided for @sharedDeviceModeDisableConfirmationTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tắt chế độ dùng chung trên thiết bị này?'**
  String get sharedDeviceModeDisableConfirmationTitle;

  /// No description provided for @sharedDeviceModeDisableConfirmationMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị sẽ không còn dùng cách vào dành riêng cho từng người lớn. Dữ liệu gia đình không bị xóa.'**
  String get sharedDeviceModeDisableConfirmationMessage;

  /// No description provided for @sharedDeviceModeReducedMotionMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển động đã được giảm. Trạng thái và các bước bảo vệ không thay đổi.'**
  String get sharedDeviceModeReducedMotionMessage;

  /// No description provided for @sharedDeviceModeLargeTextMessage.
  ///
  /// In vi, this message translates to:
  /// **'Cuộn để xem đầy đủ. Các hành động bảo vệ vẫn luôn truy cập được.'**
  String get sharedDeviceModeLargeTextMessage;

  /// No description provided for @sharedDeviceModeStatusSectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái trên thiết bị này'**
  String get sharedDeviceModeStatusSectionTitle;

  /// No description provided for @sharedDeviceModeStatusLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hiện tại'**
  String get sharedDeviceModeStatusLabel;

  /// No description provided for @sharedDeviceModeStatusNotEnabled.
  ///
  /// In vi, this message translates to:
  /// **'Chưa bật'**
  String get sharedDeviceModeStatusNotEnabled;

  /// No description provided for @sharedDeviceModeStatusAdultReady.
  ///
  /// In vi, this message translates to:
  /// **'Sẵn sàng dùng chung'**
  String get sharedDeviceModeStatusAdultReady;

  /// No description provided for @sharedDeviceModeStatusParentMode.
  ///
  /// In vi, this message translates to:
  /// **'Đang ở phần dành cho người lớn'**
  String get sharedDeviceModeStatusParentMode;

  /// No description provided for @sharedDeviceModeStatusDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Đã tắt'**
  String get sharedDeviceModeStatusDisabled;

  /// No description provided for @sharedDeviceModeStatusRevoked.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị không còn được phép'**
  String get sharedDeviceModeStatusRevoked;

  /// No description provided for @sharedDeviceModeSeparateAccountsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi người lớn dùng tài khoản riêng'**
  String get sharedDeviceModeSeparateAccountsTitle;

  /// No description provided for @sharedDeviceModeSeparateAccountsMessage.
  ///
  /// In vi, this message translates to:
  /// **'Không dùng mã chung và không tạo tài khoản cho trẻ.'**
  String get sharedDeviceModeSeparateAccountsMessage;

  /// No description provided for @sharedDeviceModeAutoLockTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tự khóa sau 5 phút'**
  String get sharedDeviceModeAutoLockTitle;

  /// No description provided for @sharedDeviceModeAutoLockMessage.
  ///
  /// In vi, this message translates to:
  /// **'Phần dành cho người lớn không được để mở vô thời hạn.'**
  String get sharedDeviceModeAutoLockMessage;

  /// No description provided for @sharedDeviceModeOnlineOnlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi cần kết nối mạng'**
  String get sharedDeviceModeOnlineOnlyTitle;

  /// No description provided for @sharedDeviceModeOnlineOnlyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng không xếp hàng yêu cầu bật, tắt hoặc đổi người dùng khi mất mạng.'**
  String get sharedDeviceModeOnlineOnlyMessage;

  /// No description provided for @sharedDeviceModeNoChangeNotice.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi nào. Trạng thái hiện tại vẫn được giữ nguyên.'**
  String get sharedDeviceModeNoChangeNotice;

  /// No description provided for @sharedDeviceModeSuccessNotice.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ trạng thái dùng chung trên thiết bị này đã thay đổi.'**
  String get sharedDeviceModeSuccessNotice;

  /// No description provided for @sharedDeviceModeOfflineNotice.
  ///
  /// In vi, this message translates to:
  /// **'Không có thay đổi từ xa nào được xác nhận khi thiết bị mất kết nối.'**
  String get sharedDeviceModeOfflineNotice;

  /// No description provided for @sharedDeviceModeProtectedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu gia đình và hồ sơ trẻ không bị xóa bởi thao tác này.'**
  String get sharedDeviceModeProtectedNotice;

  /// No description provided for @sharedDeviceModeLocalExitNotice.
  ///
  /// In vi, this message translates to:
  /// **'Phần dành cho người lớn đã khóa trên thiết bị này. Hãy kết nối lại để kiểm tra trạng thái chung.'**
  String get sharedDeviceModeLocalExitNotice;

  /// No description provided for @sharedDeviceModeEnableAction.
  ///
  /// In vi, this message translates to:
  /// **'Bật trên thiết bị này'**
  String get sharedDeviceModeEnableAction;

  /// No description provided for @sharedDeviceModeEnterParentAction.
  ///
  /// In vi, this message translates to:
  /// **'Vào phần dành cho người lớn'**
  String get sharedDeviceModeEnterParentAction;

  /// No description provided for @sharedDeviceModeExitParentAction.
  ///
  /// In vi, this message translates to:
  /// **'Thoát phần dành cho người lớn'**
  String get sharedDeviceModeExitParentAction;

  /// No description provided for @sharedDeviceModeDisableAction.
  ///
  /// In vi, this message translates to:
  /// **'Tắt chế độ dùng chung'**
  String get sharedDeviceModeDisableAction;

  /// No description provided for @sharedDeviceModeConfirmEnableAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận bật'**
  String get sharedDeviceModeConfirmEnableAction;

  /// No description provided for @sharedDeviceModeConfirmDisableAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận tắt'**
  String get sharedDeviceModeConfirmDisableAction;

  /// No description provided for @sharedDeviceModeKeepAction.
  ///
  /// In vi, this message translates to:
  /// **'Giữ nguyên'**
  String get sharedDeviceModeKeepAction;

  /// No description provided for @sharedDeviceModeAuthenticateAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận lại'**
  String get sharedDeviceModeAuthenticateAction;

  /// No description provided for @sharedDeviceModeRetryAction.
  ///
  /// In vi, this message translates to:
  /// **'Tải trạng thái mới nhất'**
  String get sharedDeviceModeRetryAction;

  /// No description provided for @sharedDeviceModeSignInAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại'**
  String get sharedDeviceModeSignInAction;

  /// No description provided for @sharedDeviceModeDoneAction.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get sharedDeviceModeDoneAction;

  /// No description provided for @sharedDeviceModeBackAction.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get sharedDeviceModeBackAction;

  /// No description provided for @sharedDeviceModeLoadingAction.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra…'**
  String get sharedDeviceModeLoadingAction;

  /// No description provided for @sharedDeviceModeWorkingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đang ghi nhận thay đổi'**
  String get sharedDeviceModeWorkingLabel;

  /// No description provided for @sharedDeviceModeFooter.
  ///
  /// In vi, this message translates to:
  /// **'Trẻ không cần tài khoản, mật mã hoặc dữ liệu sinh trắc học để dùng thiết bị chung.'**
  String get sharedDeviceModeFooter;

  /// No description provided for @parentHomeLogoLabel.
  ///
  /// In vi, this message translates to:
  /// **'Active Playbook'**
  String get parentHomeLogoLabel;

  /// No description provided for @parentHomeHelpAction.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get parentHomeHelpAction;

  /// No description provided for @parentHomeHelpMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tại đây bạn có thể mở hồ sơ của bé, quản lý gia đình, kiểm tra thiết bị hoặc thay đổi cài đặt.'**
  String get parentHomeHelpMessage;

  /// No description provided for @parentHomeOverline.
  ///
  /// In vi, this message translates to:
  /// **'KHÔNG GIAN GIA ĐÌNH'**
  String get parentHomeOverline;

  /// No description provided for @parentHomeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cùng bé bắt đầu thật nhẹ nhàng.'**
  String get parentHomeTitle;

  /// No description provided for @parentHomeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ, người chăm sóc và thiết bị được sắp xếp ở một nơi.'**
  String get parentHomeMessage;

  /// No description provided for @parentHomeProfileLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ của bé'**
  String get parentHomeProfileLabel;

  /// No description provided for @parentHomeUnnamedProfile.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ của bé'**
  String get parentHomeUnnamedProfile;

  /// No description provided for @parentHomeOpenProfileAction.
  ///
  /// In vi, this message translates to:
  /// **'Xem hồ sơ của bé'**
  String get parentHomeOpenProfileAction;

  /// No description provided for @parentHomeCreateProfileAction.
  ///
  /// In vi, this message translates to:
  /// **'Tạo hồ sơ cho bé'**
  String get parentHomeCreateProfileAction;

  /// No description provided for @parentHomePortraitLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ của {childName}'**
  String parentHomePortraitLabel(String childName);

  /// No description provided for @parentHomeCareSummary.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =0{Chưa có người lớn trong gia đình} =1{1 người lớn đang chăm sóc} other{{count} người lớn cùng chăm sóc}}'**
  String parentHomeCareSummary(int count);

  /// No description provided for @parentHomePendingSummary.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =0{Không có lời mời đang chờ} =1{1 lời mời đang chờ phản hồi} other{{count} lời mời đang chờ phản hồi}}'**
  String parentHomePendingSummary(int count);

  /// No description provided for @parentHomeManageOverline.
  ///
  /// In vi, this message translates to:
  /// **'DÀNH CHO NGƯỜI LỚN'**
  String get parentHomeManageOverline;

  /// No description provided for @parentHomeManageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn muốn quản lý gì?'**
  String get parentHomeManageTitle;

  /// No description provided for @parentHomeFamilyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gia đình'**
  String get parentHomeFamilyTitle;

  /// No description provided for @parentHomeFamilyDetail.
  ///
  /// In vi, this message translates to:
  /// **'Thành viên, lời mời và hồ sơ của bé'**
  String get parentHomeFamilyDetail;

  /// No description provided for @parentHomeFamilyActionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mở phần quản lý gia đình'**
  String get parentHomeFamilyActionLabel;

  /// No description provided for @parentHomeSecurityTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị và đăng nhập'**
  String get parentHomeSecurityTitle;

  /// No description provided for @parentHomeSecurityDetail.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị đã dùng và cách bảo vệ tài khoản'**
  String get parentHomeSecurityDetail;

  /// No description provided for @parentHomeSecurityActionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mở phần thiết bị và đăng nhập'**
  String get parentHomeSecurityActionLabel;

  /// No description provided for @parentHomeSettingsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get parentHomeSettingsTitle;

  /// No description provided for @parentHomeSettingsDetail.
  ///
  /// In vi, this message translates to:
  /// **'Hiển thị, thông báo và sử dụng dữ liệu'**
  String get parentHomeSettingsDetail;

  /// No description provided for @parentHomeSettingsActionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mở phần cài đặt'**
  String get parentHomeSettingsActionLabel;

  /// No description provided for @parentHomePrivacyNote.
  ///
  /// In vi, this message translates to:
  /// **'Bé dùng hồ sơ phụ thuộc và không cần tài khoản đăng nhập riêng.'**
  String get parentHomePrivacyNote;

  /// No description provided for @parentHomeLoadingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đang chuẩn bị không gian gia đình'**
  String get parentHomeLoadingLabel;

  /// No description provided for @parentHomeEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu không gian cho gia đình'**
  String get parentHomeEmptyTitle;

  /// No description provided for @parentHomeEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có không gian gia đình. Hãy tạo một nơi chung trước khi thêm hồ sơ cho bé.'**
  String get parentHomeEmptyMessage;

  /// No description provided for @parentHomeCreateHouseholdAction.
  ///
  /// In vi, this message translates to:
  /// **'Tạo không gian gia đình'**
  String get parentHomeCreateHouseholdAction;

  /// No description provided for @parentHomeOfflineWithCache.
  ///
  /// In vi, this message translates to:
  /// **'Không có kết nối mạng. Bạn đang xem thông tin đã tải gần nhất.'**
  String get parentHomeOfflineWithCache;

  /// No description provided for @parentHomeOfflineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần kết nối để mở không gian gia đình'**
  String get parentHomeOfflineTitle;

  /// No description provided for @parentHomeOfflineMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin gia đình chưa được tải trên thiết bị này. Hãy kết nối rồi thử lại.'**
  String get parentHomeOfflineMessage;

  /// No description provided for @parentHomeRecoverableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể tải không gian gia đình'**
  String get parentHomeRecoverableTitle;

  /// No description provided for @parentHomeRecoverableMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin hiện tại chưa thay đổi. Bạn có thể thử tải lại.'**
  String get parentHomeRecoverableMessage;

  /// No description provided for @parentHomeBlockingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thể mở đúng không gian gia đình'**
  String get parentHomeBlockingTitle;

  /// No description provided for @parentHomeBlockingMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có nhiều không gian gia đình hoặc thông tin chưa đầy đủ. Hãy mở Trợ giúp để tiếp tục.'**
  String get parentHomeBlockingMessage;

  /// No description provided for @parentHomeDeniedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa thể xem không gian này'**
  String get parentHomeDeniedTitle;

  /// No description provided for @parentHomeDeniedMessage.
  ///
  /// In vi, this message translates to:
  /// **'Quyền hiện tại không cho phép mở thông tin gia đình này.'**
  String get parentHomeDeniedMessage;

  /// No description provided for @parentHomeExpiredTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần đăng nhập lại'**
  String get parentHomeExpiredTitle;

  /// No description provided for @parentHomeExpiredMessage.
  ///
  /// In vi, this message translates to:
  /// **'Lần đăng nhập đã hết hạn. Thông tin gia đình chưa được hiển thị.'**
  String get parentHomeExpiredMessage;

  /// No description provided for @parentHomeRetryAction.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get parentHomeRetryAction;

  /// No description provided for @parentHomeSignInAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập lại'**
  String get parentHomeSignInAction;

  /// No description provided for @parentHomeNoChildMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hồ sơ trẻ trong không gian này.'**
  String get parentHomeNoChildMessage;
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
