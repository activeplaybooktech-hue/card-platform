import 'package:ap_design_system/ap_design_system.dart';
import 'package:family_mobile/app.dart';
import 'package:family_mobile/app/navigation/family_router.dart';
import 'package:family_mobile/features/household/caregiver_child_access/application/caregiver_child_access_controller.dart';
import 'package:family_mobile/features/household/caregiver_child_access/data/caregiver_child_access_gateways.dart';
import 'package:family_mobile/features/household/child_profile_creation/application/child_profile_creation_controller.dart';
import 'package:family_mobile/features/household/child_profile_creation/data/child_profile_creation_gateways.dart';
import 'package:family_mobile/features/household/child_profile_management/application/child_profile_management_controller.dart';
import 'package:family_mobile/features/household/child_profile_management/data/child_profile_management_gateways.dart';
import 'package:family_mobile/features/household/family_invitation/application/family_invitation_controller.dart';
import 'package:family_mobile/features/household/family_invitation/data/family_invitation_gateways.dart';
import 'package:family_mobile/features/household/family_member_detail/application/family_member_detail_controller.dart';
import 'package:family_mobile/features/household/family_member_detail/data/family_member_detail_gateways.dart';
import 'package:family_mobile/features/household/family_member_directory/application/family_member_directory_controller.dart';
import 'package:family_mobile/features/household/family_member_directory/data/family_member_directory_gateways.dart';
import 'package:family_mobile/features/household/household_creation/application/household_creation_controller.dart';
import 'package:family_mobile/features/household/household_creation/data/household_creation_gateways.dart';
import 'package:family_mobile/features/household/invite_response/application/invite_response_controller.dart';
import 'package:family_mobile/features/household/invite_response/data/invite_response_gateways.dart';
import 'package:family_mobile/features/identity/account_recovery/application/account_recovery_controller.dart';
import 'package:family_mobile/features/identity/account_recovery/data/account_recovery_gateways.dart';
import 'package:family_mobile/features/identity/adult_entry/application/adult_auth_entry_controller.dart';
import 'package:family_mobile/features/identity/adult_entry/data/adult_auth_challenge_gateways.dart';
import 'package:family_mobile/features/identity/email_otp_verification/application/email_otp_verification_controller.dart';
import 'package:family_mobile/features/identity/email_otp_verification/data/email_otp_verification_gateways.dart';
import 'package:family_mobile/features/identity/passkey_verification/application/passkey_verification_controller.dart';
import 'package:family_mobile/features/identity/passkey_verification/data/passkey_verification_gateways.dart';
import 'package:family_mobile/features/identity/recent_authentication/application/recent_authentication_controller.dart';
import 'package:family_mobile/features/identity/recent_authentication/data/recent_authentication_gateways.dart';
import 'package:family_mobile/features/identity/recent_authentication/domain/recent_authentication.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Future<void> _openFoundationHome(
  WidgetTester tester, {
  bool includeDevelopmentRoutes = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: FamilyMobileApp(
        includeDevelopmentRoutes: includeDevelopmentRoutes,
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.text('Đã chuẩn bị xong'), findsOneWidget);
  final BuildContext context = tester.element(find.text('Đã chuẩn bị xong'));
  GoRouter.of(context).goNamed(ApRouteNames.home);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('F-001 keeps Continue and enters F-003 only after the tap', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: FamilyMobileApp()));
    await tester.pumpAndSettle();

    expect(find.text('Tiếp tục'), findsOneWidget);
    expect(find.text('Chào mừng bạn'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Tiếp tục'),
      ApSpacing.groupLarge,
    );
    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();

    expect(find.text('Chào mừng bạn'), findsOneWidget);
    expect(find.text('Tiếp tục bằng khóa truy cập'), findsOneWidget);
  });

  testWidgets(
    'F-003 Passkey action enters F-004 and waits for user completion',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            adultAuthChallengeGatewayProvider.overrideWithValue(
              const SyntheticAdultAuthChallengeGateway(latency: Duration.zero),
            ),
            passkeyCredentialGatewayProvider.overrideWithValue(
              const SyntheticPasskeyCredentialGateway(latency: Duration.zero),
            ),
            adultAuthVerificationGatewayProvider.overrideWithValue(
              const SyntheticAdultAuthVerificationGateway(
                latency: Duration.zero,
              ),
            ),
          ],
          child: const FamilyMobileApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Tiếp tục'),
        ApSpacing.groupLarge,
      );
      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'adult@example.com');
      final Finder startPasskeyAction = find
          .widgetWithText(FilledButton, 'Tiếp tục bằng khóa truy cập')
          .first;
      await tester.ensureVisible(startPasskeyAction);
      await tester.pumpAndSettle();
      await tester.tap(startPasskeyAction);
      await tester.pumpAndSettle();

      expect(find.text('XÁC MINH TRÊN THIẾT BỊ'), findsOneWidget);
      expect(find.text('Tiếp tục bằng khóa truy cập'), findsNWidgets(2));
      expect(find.text('Bạn đã xác minh xong'), findsNothing);

      final Finder verifyAction = find
          .widgetWithText(FilledButton, 'Tiếp tục bằng khóa truy cập')
          .first;
      await tester.ensureVisible(verifyAction);
      await tester.pumpAndSettle();
      await tester.tap(verifyAction);
      await tester.pumpAndSettle();

      expect(find.text('Bạn đã xác minh xong'), findsOneWidget);
      expect(find.text('Tiếp tục'), findsOneWidget);
    },
  );

  testWidgets(
    'F-003 email-code action enters F-005 and waits for explicit continuation',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            adultAuthChallengeGatewayProvider.overrideWithValue(
              const SyntheticAdultAuthChallengeGateway(latency: Duration.zero),
            ),
            emailOtpVerificationGatewayProvider.overrideWithValue(
              const SyntheticEmailOtpVerificationGateway(
                latency: Duration.zero,
              ),
            ),
          ],
          child: const FamilyMobileApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Tiếp tục'),
        ApSpacing.groupLarge,
      );
      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'adult@example.test');
      final Finder emailCodeAction = find.widgetWithText(
        OutlinedButton,
        'Dùng mã gửi qua email',
      );
      await tester.ensureVisible(emailCodeAction);
      await tester.tap(emailCodeAction);
      await tester.pumpAndSettle();

      expect(find.text('XÁC MINH EMAIL'), findsOneWidget);
      expect(find.text('Nhập mã trong email'), findsOneWidget);
      expect(find.text('Email đã được xác minh'), findsNothing);

      await tester.enterText(find.byType(TextField), '246810');
      await tester.pump();
      final Finder verifyAction = find.widgetWithText(FilledButton, 'Xác minh');
      await tester.ensureVisible(verifyAction);
      await tester.tap(verifyAction);
      await tester.pumpAndSettle();

      expect(find.text('Email đã được xác minh'), findsOneWidget);
      expect(find.text('Tiếp tục'), findsOneWidget);
      expect(find.text('Cùng bé bắt đầu thật nhẹ nhàng.'), findsNothing);

      await tester.tap(find.widgetWithText(FilledButton, 'Tiếp tục'));
      await tester.pumpAndSettle();
      expect(find.text('Cùng bé bắt đầu thật nhẹ nhàng.'), findsOneWidget);
    },
  );

  testWidgets(
    'F-003 help completes the explicit F-006 recovery path through F-004',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            adultAuthChallengeGatewayProvider.overrideWithValue(
              const SyntheticAdultAuthChallengeGateway(latency: Duration.zero),
            ),
            passkeyCredentialGatewayProvider.overrideWithValue(
              const SyntheticPasskeyCredentialGateway(latency: Duration.zero),
            ),
            adultAuthVerificationGatewayProvider.overrideWithValue(
              const SyntheticAdultAuthVerificationGateway(
                latency: Duration.zero,
              ),
            ),
            accountRecoveryCompletionGatewayProvider.overrideWithValue(
              const SyntheticAccountRecoveryCompletionGateway(
                latency: Duration.zero,
              ),
            ),
          ],
          child: const FamilyMobileApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Tiếp tục'),
        ApSpacing.groupLarge,
      );
      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'adult@example.test');
      final Finder recoveryAction = find.text('Tôi cần trợ giúp');
      await tester.ensureVisible(recoveryAction);
      await tester.tap(recoveryAction);
      await tester.pumpAndSettle();

      expect(find.text('Cùng tìm cách để bạn quay lại'), findsOneWidget);
      final Finder startRecovery = find.widgetWithText(FilledButton, 'Bắt đầu');
      await tester.ensureVisible(startRecovery);
      await tester.tap(startRecovery);
      await tester.pump();
      expect(find.text('Bạn muốn tiếp tục tìm cách quay lại?'), findsOneWidget);
      final Finder confirmRecovery = find.widgetWithText(
        FilledButton,
        'Tiếp tục',
      );
      await tester.ensureVisible(confirmRecovery);
      await tester.tap(confirmRecovery);
      await tester.pumpAndSettle();

      expect(find.text('XÁC MINH TRÊN THIẾT BỊ'), findsOneWidget);
      final Finder verifyAction = find
          .widgetWithText(FilledButton, 'Tiếp tục bằng khóa truy cập')
          .first;
      await tester.ensureVisible(verifyAction);
      await tester.tap(verifyAction);
      await tester.pumpAndSettle();

      expect(find.text('Bạn đã xác minh xong'), findsOneWidget);
      final Finder continueVerification = find.widgetWithText(
        FilledButton,
        'Tiếp tục',
      );
      await tester.ensureVisible(continueVerification);
      await tester.tap(continueVerification);
      await tester.pumpAndSettle();

      expect(find.text('Bạn đã có thể quay lại'), findsOneWidget);
      expect(find.text('Cùng bé bắt đầu thật nhẹ nhàng.'), findsNothing);
      final Finder continueRecovery = find.widgetWithText(
        FilledButton,
        'Tiếp tục',
      );
      await tester.ensureVisible(continueRecovery);
      await tester.tap(continueRecovery);
      await tester.pumpAndSettle();
      expect(find.text('Cùng bé bắt đầu thật nhẹ nhàng.'), findsOneWidget);
    },
  );

  testWidgets(
    'parent development entry completes F-053 without executing the pending action',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            recentAuthenticationIntentGatewayProvider.overrideWithValue(
              const SyntheticRecentAuthenticationIntentGateway(
                latency: Duration.zero,
              ),
            ),
            passkeyCredentialGatewayProvider.overrideWithValue(
              const SyntheticPasskeyCredentialGateway(latency: Duration.zero),
            ),
            adultAuthVerificationGatewayProvider.overrideWithValue(
              const SyntheticAdultAuthVerificationGateway(
                latency: Duration.zero,
              ),
            ),
          ],
          child: const FamilyMobileApp(),
        ),
      );
      await tester.pumpAndSettle();
      final BuildContext context = tester.element(
        find.text('Đã chuẩn bị xong'),
      );
      GoRouter.of(context).goNamed(
        ApRouteNames.recentAuthentication,
        extra: const RecentAuthenticationRouteContext(
          request: RecentAuthenticationRequest(
            purpose: RecentAuthenticationPurpose.sessionRevoke,
            returnIntent: 'parent/security/sessions',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Xác minh lại để tiếp tục'), findsOneWidget);
      expect(find.text('Chưa có thay đổi nào'), findsOneWidget);

      final Finder verifyAction = find.widgetWithText(
        FilledButton,
        'Xác minh bằng khóa truy cập',
      );
      await tester.ensureVisible(verifyAction);
      await tester.tap(verifyAction);
      await tester.pumpAndSettle();

      expect(find.text('Bạn đã xác minh xong'), findsOneWidget);
      expect(find.text('Chỉ bước xác minh đã hoàn tất'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Tiếp tục'));
      await tester.pumpAndSettle();
      expect(find.text('Cùng bé bắt đầu thật nhẹ nhàng.'), findsOneWidget);
    },
  );

  testWidgets(
    'parent development entry follows F-007 into the approved F-008 slice',
    (WidgetTester tester) async {
      await tester.pumpWidget(const ProviderScope(child: FamilyMobileApp()));
      await tester.pumpAndSettle();
      final BuildContext context = tester.element(
        find.text('Đã chuẩn bị xong'),
      );
      GoRouter.of(context).goNamed(ApRouteNames.dataTransparency);
      await tester.pumpAndSettle();

      expect(find.text('Bạn luôn biết điều gì được dùng'), findsOneWidget);
      expect(find.text('Màn này chưa lưu thay đổi'), findsOneWidget);
      final Finder reviewChoices = find.widgetWithText(
        FilledButton,
        'Xem các lựa chọn',
      );
      await tester.ensureVisible(reviewChoices);
      await tester.tap(reviewChoices);
      await tester.pumpAndSettle();

      expect(find.text('Bạn muốn xem từng lựa chọn?'), findsOneWidget);
      expect(
        find.text('Mở phần tiếp theo không đồng nghĩa với chấp thuận.'),
        findsOneWidget,
      );
      final Finder openChoices = find.widgetWithText(
        FilledButton,
        'Mở phần lựa chọn',
      );
      await tester.ensureVisible(openChoices);
      await tester.tap(openChoices);
      await tester.pumpAndSettle();

      expect(find.text('Tạo không gian cho gia đình'), findsOneWidget);
      expect(find.text('Tên hiển thị'), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Tạo không gian gia đình'),
        findsOneWidget,
      );
    },
  );

  testWidgets('foundation shell explains its synthetic boundary in Vietnamese', (
    WidgetTester tester,
  ) async {
    await _openFoundationHome(tester);

    expect(
      find.text(
        'Bản minh hoạ này không kết nối tài khoản, máy ảnh hoặc dữ liệu thật.',
      ),
      findsOneWidget,
    );
    expect(find.text('Khu vực phụ huynh'), findsOneWidget);
    expect(find.text('Khu vực vui chơi'), findsOneWidget);
  });

  testWidgets('dynamic demonstration reaches the parent handoff', (
    WidgetTester tester,
  ) async {
    await _openFoundationHome(tester);
    await tester.tap(find.text('Khu vực vui chơi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bắt đầu khoảnh khắc minh hoạ'));
    await tester.pumpAndSettle();

    expect(find.text('Đã đến điểm dừng'), findsOneWidget);
    expect(find.text('Tiếp tục cùng phụ huynh'), findsOneWidget);
  });

  testWidgets(
    'development gallery renders supplied logos only through ApLogo',
    (WidgetTester tester) async {
      await _openFoundationHome(tester);
      await tester.tap(find.text('Xem thư viện thành phần'));
      await tester.pumpAndSettle();

      expect(find.byType(ApLogo), findsNWidgets(3));
      expect(find.bySemanticsLabel('Active Playbook'), findsNWidgets(3));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('production composition omits development navigation', (
    WidgetTester tester,
  ) async {
    await _openFoundationHome(tester, includeDevelopmentRoutes: false);

    expect(find.text('Xem thư viện thành phần'), findsNothing);
    expect(find.text('Xem các cách ứng dụng phản hồi'), findsNothing);
    expect(find.text('Xem mẫu chữ tiếng Việt'), findsNothing);
    expect(find.text('Xem chuyển động minh hoạ'), findsNothing);
    final BuildContext context = tester.element(find.text('Khu vực phụ huynh'));
    GoRouter.of(context).goNamed(ApRouteNames.parent);
    await tester.pumpAndSettle();
    expect(find.text('Mở bước xác minh lại'), findsNothing);
    expect(find.text('Mở phần giải thích dữ liệu'), findsNothing);
    expect(find.text('Mở phần tạo không gian gia đình'), findsNothing);
    expect(find.text('Mở danh sách thành viên'), findsNothing);
    expect(find.text('Mở quyền xem hồ sơ trẻ'), findsNothing);
    expect(find.text('Thử tạo hồ sơ cho bé'), findsNothing);
    expect(find.text('Thử quản lý hồ sơ của bé'), findsNothing);
  });

  testWidgets(
    'development F-037 opens F-038 and returns with a pending invitation',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            familyMemberDirectoryGatewayProvider.overrideWithValue(
              const SyntheticFamilyMemberDirectoryGateway(
                latency: Duration.zero,
              ),
            ),
            familyInvitationGatewayProvider.overrideWithValue(
              const SyntheticFamilyInvitationGateway(latency: Duration.zero),
            ),
          ],
          child: const FamilyMobileApp(),
        ),
      );
      await tester.pumpAndSettle();
      final BuildContext bootstrapContext = tester.element(
        find.text('Đã chuẩn bị xong'),
      );
      GoRouter.of(
        bootstrapContext,
      ).goNamed(ApRouteNames.familyMembersDevelopment);
      await tester.pumpAndSettle();

      expect(find.text('Ai đang ở trong gia đình?'), findsOneWidget);
      expect(find.text('Mai An'), findsOneWidget);
      expect(find.text('Lời mời đang chờ'), findsOneWidget);
      final Finder invite = find.widgetWithText(FilledButton, 'Mời người lớn');
      await tester.scrollUntilVisible(
        invite,
        ApSpacing.groupLarge,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(invite);
      await tester.pumpAndSettle();

      expect(find.text('Mời một người lớn'), findsOneWidget);
      final Finder review = find.widgetWithText(
        FilledButton,
        'Xem lại lời mời',
      );
      await tester.scrollUntilVisible(
        review,
        ApSpacing.groupLarge,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(review);
      await tester.pumpAndSettle();

      expect(find.text('Mọi thông tin đã đúng chưa?'), findsOneWidget);
      final Finder create = find.widgetWithText(
        FilledButton,
        'Xác nhận và tạo',
      );
      await tester.scrollUntilVisible(
        create,
        ApSpacing.groupLarge,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(create);
      await tester.pumpAndSettle();

      expect(find.text('Đang chờ người nhận trả lời'), findsOneWidget);
      final Finder returnToDirectory = find.widgetWithText(
        FilledButton,
        'Về danh sách thành viên',
      );
      await tester.scrollUntilVisible(
        returnToDirectory,
        ApSpacing.groupLarge,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(returnToDirectory);
      await tester.pumpAndSettle();

      expect(find.text('Lời mời đang chờ trả lời'), findsOneWidget);
      expect(
        find.textContaining('Người nhận chưa có quyền trước khi đồng ý'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'development F-037 opens F-009 without putting invite proof in the URL',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            familyMemberDirectoryGatewayProvider.overrideWithValue(
              const SyntheticFamilyMemberDirectoryGateway(
                latency: Duration.zero,
              ),
            ),
            inviteResponseGatewayProvider.overrideWithValue(
              const SyntheticInviteResponseGateway(latency: Duration.zero),
            ),
          ],
          child: const FamilyMobileApp(),
        ),
      );
      await tester.pumpAndSettle();
      final BuildContext bootstrapContext = tester.element(
        find.text('Đã chuẩn bị xong'),
      );
      GoRouter.of(
        bootstrapContext,
      ).goNamed(ApRouteNames.familyMembersDevelopment);
      await tester.pumpAndSettle();

      final Finder invitationAction = find
          .widgetWithText(TextButton, 'Xem')
          .last;
      await tester.ensureVisible(invitationAction);
      await tester.tap(invitationAction);
      await tester.pumpAndSettle();

      expect(find.text('Bạn được mời tham gia'), findsOneWidget);
      final BuildContext inviteContext = tester.element(
        find.text('Bạn được mời tham gia'),
      );
      final Uri uri = GoRouter.of(
        inviteContext,
      ).routeInformationProvider.value.uri;
      expect(uri.path, ApRoutePaths.inviteResponseDevelopment);
      expect(uri.queryParameters, isEmpty);
      expect(uri.toString(), isNot(contains('proof')));
    },
  );

  testWidgets(
    'development F-037 opens F-039 and F-039 enters F-040 child scope',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            familyMemberDirectoryGatewayProvider.overrideWithValue(
              const SyntheticFamilyMemberDirectoryGateway(
                latency: Duration.zero,
              ),
            ),
            familyMemberDetailGatewayProvider.overrideWithValue(
              const SyntheticFamilyMemberDetailGateway(latency: Duration.zero),
            ),
            caregiverChildAccessGatewayProvider.overrideWithValue(
              const SyntheticCaregiverChildAccessGateway(
                latency: Duration.zero,
              ),
            ),
          ],
          child: const FamilyMobileApp(),
        ),
      );
      await tester.pumpAndSettle();
      final BuildContext bootstrapContext = tester.element(
        find.text('Đã chuẩn bị xong'),
      );
      GoRouter.of(
        bootstrapContext,
      ).goNamed(ApRouteNames.familyMembersDevelopment);
      await tester.pumpAndSettle();

      final Finder memberAction = find.widgetWithText(TextButton, 'Xem').first;
      await tester.ensureVisible(memberAction);
      await tester.tap(memberAction);
      await tester.pumpAndSettle();

      expect(find.text('Quyền của Mai An'), findsOneWidget);
      final Finder adjustScope = find.text('Điều chỉnh');
      await tester.ensureVisible(adjustScope);
      await tester.tap(adjustScope);
      await tester.pumpAndSettle();

      expect(find.text('Mai An được xem hồ sơ nào?'), findsOneWidget);
    },
  );

  testWidgets(
    'development F-040 confirms an explicit child profile scope before save',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            caregiverChildAccessGatewayProvider.overrideWithValue(
              const SyntheticCaregiverChildAccessGateway(
                latency: Duration.zero,
              ),
            ),
          ],
          child: const FamilyMobileApp(),
        ),
      );
      await tester.pumpAndSettle();
      final BuildContext bootstrapContext = tester.element(
        find.text('Đã chuẩn bị xong'),
      );
      GoRouter.of(
        bootstrapContext,
      ).goNamed(ApRouteNames.caregiverChildAccessDevelopment);
      await tester.pumpAndSettle();

      expect(find.text('Mai An được xem hồ sơ nào?'), findsOneWidget);
      expect(find.text('Đang chọn 1 trong 3 hồ sơ'), findsWidgets);
      final Finder childChoice = find.text('Bé Nắng');
      await tester.scrollUntilVisible(
        childChoice,
        ApSpacing.groupLarge,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(childChoice);
      await tester.pump();
      expect(find.text('Đang chọn 2 trong 3 hồ sơ'), findsWidgets);

      final Finder review = find.widgetWithText(FilledButton, 'Lưu thay đổi');
      await tester.scrollUntilVisible(
        review,
        ApSpacing.groupLarge,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(review);
      await tester.pumpAndSettle();

      expect(find.text('Kiểm tra thay đổi cho Mai An'), findsOneWidget);
      expect(find.text('Sẽ được chia sẻ'), findsOneWidget);
      expect(find.text('Bé Nắng'), findsOneWidget);
      final Finder confirm = find.widgetWithText(
        FilledButton,
        'Xác nhận và lưu',
      );
      await tester.scrollUntilVisible(
        confirm,
        ApSpacing.groupLarge,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      expect(find.text('Hồ sơ được xem đã được cập nhật'), findsOneWidget);
      expect(find.text('Mai An hiện được xem 2 hồ sơ.'), findsOneWidget);
      final Finder done = find.widgetWithText(FilledButton, 'Xong');
      await tester.ensureVisible(done);
      await tester.tap(done);
      await tester.pumpAndSettle();
      expect(find.text('Cùng bé bắt đầu thật nhẹ nhàng.'), findsOneWidget);
    },
  );

  testWidgets(
    'development F-010 reviews minimum child data before one create command',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            childProfileCreationGatewayProvider.overrideWithValue(
              const SyntheticChildProfileCreationGateway(
                latency: Duration.zero,
              ),
            ),
          ],
          child: const FamilyMobileApp(),
        ),
      );
      await tester.pumpAndSettle();
      final BuildContext bootstrapContext = tester.element(
        find.text('Đã chuẩn bị xong'),
      );
      GoRouter.of(
        bootstrapContext,
      ).goNamed(ApRouteNames.childProfileCreationDevelopment);
      await tester.pumpAndSettle();

      expect(find.text('Tạo hồ sơ cho bé'), findsOneWidget);
      expect(find.text('Tên gọi ở nhà'), findsOneWidget);
      expect(find.text('Không bắt buộc'), findsOneWidget);

      final Finder ageSelect = find.byType(ApSelectField);
      await tester.ensureVisible(ageSelect);
      await tester.tap(ageSelect);
      await tester.pumpAndSettle();
      await tester.tap(find.text('36–47 tháng').last);
      await tester.pumpAndSettle();
      final Finder languageChoice = find.widgetWithText(
        ChoiceChip,
        'Tiếng Việt',
      );
      await tester.ensureVisible(languageChoice);
      await tester.tap(languageChoice);
      await tester.pump();

      final Finder review = find.widgetWithText(FilledButton, 'Tạo hồ sơ');
      await tester.ensureVisible(review);
      await tester.tap(review);
      await tester.pumpAndSettle();

      expect(find.text('Thông tin này đã đúng chưa?'), findsOneWidget);
      expect(find.text('Chưa có gì được lưu'), findsOneWidget);

      final Finder create = find.widgetWithText(FilledButton, 'Tạo hồ sơ');
      await tester.ensureVisible(create);
      await tester.tap(create);
      await tester.pumpAndSettle();

      expect(find.text('Đã tạo hồ sơ cho bé'), findsOneWidget);
      expect(find.text('Hồ sơ đã được tạo'), findsOneWidget);
      final Finder continueAction = find.widgetWithText(
        FilledButton,
        'Tiếp tục',
      );
      await tester.ensureVisible(continueAction);
      await tester.tap(continueAction);
      await tester.pumpAndSettle();
      expect(find.text('Cùng bé bắt đầu thật nhẹ nhàng.'), findsOneWidget);
    },
  );

  testWidgets(
    'development F-054 reviews and commits one allowlisted profile update',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            childProfileManagementGatewayProvider.overrideWithValue(
              const SyntheticChildProfileManagementGateway(
                latency: Duration.zero,
              ),
            ),
          ],
          child: const FamilyMobileApp(),
        ),
      );
      await tester.pumpAndSettle();
      final BuildContext bootstrapContext = tester.element(
        find.text('Đã chuẩn bị xong'),
      );
      GoRouter.of(
        bootstrapContext,
      ).goNamed(ApRouteNames.childProfileManagementDevelopment);
      await tester.pumpAndSettle();

      expect(find.text('Xem và sửa hồ sơ của bé'), findsOneWidget);
      expect(find.text('Mây'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Mây mới');
      await tester.pump();

      final Finder review = find.widgetWithText(
        FilledButton,
        'Xem lại thay đổi',
      );
      await tester.ensureVisible(review);
      await tester.tap(review);
      await tester.pumpAndSettle();

      expect(find.text('Những thay đổi này đã đúng chưa?'), findsOneWidget);
      expect(find.text('Mây mới'), findsOneWidget);
      final Finder save = find.widgetWithText(FilledButton, 'Lưu thay đổi');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(find.text('Hồ sơ đã được cập nhật'), findsOneWidget);
      expect(find.text('Mây mới'), findsOneWidget);
    },
  );

  testWidgets(
    'production router keeps F-008 success until Continue then opens Parent',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            householdCreationGatewayProvider.overrideWithValue(
              const SyntheticHouseholdCreationGateway(latency: Duration.zero),
            ),
          ],
          child: const FamilyMobileApp(includeDevelopmentRoutes: false),
        ),
      );
      await tester.pumpAndSettle();
      final BuildContext context = tester.element(
        find.text('Đã chuẩn bị xong'),
      );
      GoRouter.of(context).goNamed(ApRouteNames.householdCreation);
      await tester.pumpAndSettle();

      expect(find.text('Tạo không gian cho gia đình'), findsOneWidget);
      final Finder create = find.widgetWithText(
        FilledButton,
        'Tạo không gian gia đình',
      );
      await tester.ensureVisible(create);
      await tester.tap(create);
      await tester.pumpAndSettle();

      expect(find.text('Không gian gia đình đã sẵn sàng'), findsOneWidget);
      expect(find.text('Cùng bé bắt đầu thật nhẹ nhàng.'), findsNothing);
      final Finder continueAction = find.widgetWithText(
        FilledButton,
        'Tiếp tục',
      );
      await tester.ensureVisible(continueAction);
      await tester.tap(continueAction);
      await tester.pumpAndSettle();

      expect(find.text('Cùng bé bắt đầu thật nhẹ nhàng.'), findsOneWidget);
    },
  );
}
