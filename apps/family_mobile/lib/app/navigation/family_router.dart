import 'package:ap_design_system/ap_design_system.dart';
import 'package:family_mobile/app/screens/foundation_screens.dart';
import 'package:family_mobile/features/household/caregiver_child_access/domain/caregiver_child_access.dart';
import 'package:family_mobile/features/household/caregiver_child_access/presentation/caregiver_child_access_screen.dart';
import 'package:family_mobile/features/household/child_profile_creation/domain/child_profile_creation.dart';
import 'package:family_mobile/features/household/child_profile_creation/presentation/child_profile_creation_screen.dart';
import 'package:family_mobile/features/household/child_profile_management/domain/child_profile_management.dart';
import 'package:family_mobile/features/household/child_profile_management/presentation/child_profile_management_screen.dart';
import 'package:family_mobile/features/household/data_transparency/presentation/data_transparency_screen.dart';
import 'package:family_mobile/features/household/family_invitation/domain/family_invitation.dart';
import 'package:family_mobile/features/household/family_invitation/presentation/family_invitation_screen.dart';
import 'package:family_mobile/features/household/family_member_detail/domain/family_member_detail.dart';
import 'package:family_mobile/features/household/family_member_detail/presentation/family_member_detail_screen.dart';
import 'package:family_mobile/features/household/family_member_directory/domain/family_member_directory.dart';
import 'package:family_mobile/features/household/family_member_directory/presentation/family_member_directory_screen.dart';
import 'package:family_mobile/features/household/household_creation/domain/household_creation.dart';
import 'package:family_mobile/features/household/household_creation/presentation/household_creation_screen.dart';
import 'package:family_mobile/features/household/invite_response/domain/invite_response.dart';
import 'package:family_mobile/features/household/invite_response/presentation/invite_response_screen.dart';
import 'package:family_mobile/features/household/parent_home/domain/parent_home.dart';
import 'package:family_mobile/features/household/parent_home/presentation/parent_home_screen.dart';
import 'package:family_mobile/features/identity/account_recovery/application/account_recovery_controller.dart';
import 'package:family_mobile/features/identity/account_recovery/domain/account_recovery.dart';
import 'package:family_mobile/features/identity/account_recovery/presentation/account_recovery_screen.dart';
import 'package:family_mobile/features/identity/adult_entry/application/adult_auth_entry_controller.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/adult_entry/presentation/adult_auth_entry_screen.dart';
import 'package:family_mobile/features/identity/app_settings/presentation/app_settings_screen.dart';
import 'package:family_mobile/features/identity/authentication_methods/domain/authentication_methods.dart';
import 'package:family_mobile/features/identity/authentication_methods/presentation/authentication_methods_screen.dart';
import 'package:family_mobile/features/identity/bootstrap/application/identity_bootstrap_controller.dart';
import 'package:family_mobile/features/identity/bootstrap/presentation/identity_bootstrap_screen.dart';
import 'package:family_mobile/features/identity/device_access_detail/domain/device_access_detail.dart';
import 'package:family_mobile/features/identity/device_access_detail/presentation/device_access_detail_screen.dart';
import 'package:family_mobile/features/identity/device_list/domain/device_list.dart';
import 'package:family_mobile/features/identity/device_list/presentation/device_list_screen.dart';
import 'package:family_mobile/features/identity/email_otp_verification/presentation/email_otp_verification_screen.dart';
import 'package:family_mobile/features/identity/passkey_verification/presentation/passkey_verification_screen.dart';
import 'package:family_mobile/features/identity/recent_authentication/domain/recent_authentication.dart';
import 'package:family_mobile/features/identity/recent_authentication/presentation/recent_authentication_screen.dart';
import 'package:family_mobile/features/identity/security_alert/domain/security_alert.dart';
import 'package:family_mobile/features/identity/security_alert/presentation/security_alert_screen.dart';
import 'package:family_mobile/features/identity/shared_device_mode/domain/shared_device_mode.dart';
import 'package:family_mobile/features/identity/shared_device_mode/presentation/shared_device_mode_screen.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

abstract final class ApRouteNames {
  static const String bootstrap = 'identity-bootstrap';
  static const String adultEntry = 'adult-entry';
  static const String passkeyVerification = 'passkey-verification';
  static const String emailOtpVerification = 'email-otp-verification';
  static const String accountRecovery = 'account-recovery';
  static const String recentAuthentication = 'recent-authentication';
  static const String dataTransparency = 'data-transparency';
  static const String householdCreation = 'household-creation';
  static const String familyMembers = 'family-members';
  static const String caregiverChildAccess = 'caregiver-child-access';
  static const String childProfileCreation = 'child-profile-creation';
  static const String childProfileManagement = 'child-profile-management';
  static const String deviceList = 'device-list';
  static const String deviceAccessDetail = 'device-access-detail';
  static const String securityAlert = 'security-alert';
  static const String appSettings = 'app-settings';
  static const String sharedDeviceMode = 'shared-device-mode';
  static const String familyMembersDevelopment = 'family-members-development';
  static const String familyInvitationDevelopment =
      'family-invitation-development';
  static const String inviteResponseDevelopment = 'invite-response-development';
  static const String familyMemberDetailDevelopment =
      'family-member-detail-development';
  static const String caregiverChildAccessDevelopment =
      'caregiver-child-access-development';
  static const String childProfileCreationDevelopment =
      'child-profile-creation-development';
  static const String childProfileManagementDevelopment =
      'child-profile-management-development';
  static const String deviceListDevelopment = 'device-list-development';
  static const String deviceAccessDetailDevelopment =
      'device-access-detail-development';
  static const String authenticationMethodsDevelopment =
      'authentication-methods-development';
  static const String securityAlertDevelopment = 'security-alert-development';
  static const String appSettingsDevelopment = 'app-settings-development';
  static const String sharedDeviceModeDevelopment =
      'shared-device-mode-development';
  static const String home = 'home';
  static const String parent = 'parent';
  static const String play = 'play';
  static const String parentGate = 'parent-gate';
  static const String error = 'error';
  static const String components = 'components';
  static const String states = 'states';
  static const String typography = 'typography';
  static const String motion = 'motion';
}

abstract final class ApRoutePaths {
  static const String bootstrap = '/';
  static const String adultEntry = '/adult-entry';
  static const String passkeyVerification = '/passkey-verification';
  static const String emailOtpVerification = '/email-otp-verification';
  static const String accountRecovery = '/account-recovery';
  static const String recentAuthentication = '/recent-authentication';
  static const String dataTransparency = '/data-transparency';
  static const String householdCreation = '/household-creation';
  static const String familyMembers = '/family/members';
  static const String caregiverChildAccess = '/family/caregiver-child-access';
  static const String childProfileCreation = '/family/child-profiles/new';
  static const String childProfileManagement = '/family/child-profile';
  static const String deviceList = '/security/devices';
  static const String deviceAccessDetail = '/security/device-access';
  static const String securityAlert = '/security/alert';
  static const String appSettings = '/settings';
  static const String sharedDeviceMode = '/family/shared-device-mode';
  static const String familyMembersDevelopment = '/dev/family-members';
  static const String familyInvitationDevelopment = '/dev/family-invitation';
  static const String inviteResponseDevelopment = '/dev/invite-response';
  static const String familyMemberDetailDevelopment =
      '/dev/family-member-detail';
  static const String caregiverChildAccessDevelopment =
      '/dev/caregiver-child-access';
  static const String childProfileCreationDevelopment =
      '/dev/child-profile-creation';
  static const String childProfileManagementDevelopment =
      '/dev/child-profile-management';
  static const String deviceListDevelopment = '/dev/devices';
  static const String deviceAccessDetailDevelopment = '/dev/device-access';
  static const String authenticationMethodsDevelopment =
      '/dev/authentication-methods';
  static const String securityAlertDevelopment = '/dev/security-alert';
  static const String appSettingsDevelopment = '/dev/app-settings';
  static const String sharedDeviceModeDevelopment = '/dev/shared-device-mode';
  static const String home = '/home';
  static const String parent = '/parent';
  static const String play = '/play';
  static const String parentGate = '/parent-gate';
  static const String error = '/error';
  static const String components = '/dev/components';
  static const String states = '/dev/states';
  static const String typography = '/dev/typography';
  static const String motion = '/dev/motion';
}

abstract interface class ApRouteGuards {
  String? redirect(GoRouterState state);
}

final class AllowFoundationRouteGuards implements ApRouteGuards {
  const AllowFoundationRouteGuards();

  @override
  String? redirect(GoRouterState state) => null;
}

abstract final class ParentShellRoute {
  static RouteBase build() => GoRoute(
    name: ApRouteNames.parent,
    path: ApRoutePaths.parent,
    builder: (BuildContext context, GoRouterState state) => ParentHomeScreen(
      onHelp: () => ApSnackbar.show(
        context,
        message: AppLocalizations.of(context).parentHomeHelpMessage,
      ),
      onCreateHousehold: () => context.goNamed(ApRouteNames.dataTransparency),
      onCreateChildProfile: (ParentHomeSnapshot snapshot) => context.goNamed(
        ApRouteNames.childProfileCreation,
        extra: ChildProfileCreationContext(familyId: snapshot.familyId),
      ),
      onOpenChildProfile:
          (ParentHomeSnapshot snapshot, ParentHomeChildSummary child) =>
              context.goNamed(
                ApRouteNames.childProfileManagement,
                extra: ChildProfileManagementContext(
                  familyId: snapshot.familyId,
                  childProfileId: child.childProfileId,
                ),
              ),
      onOpenFamily: (ParentHomeSnapshot snapshot) => context.goNamed(
        ApRouteNames.familyMembers,
        extra: FamilyMemberDirectoryContext(
          familyId: snapshot.familyId,
          currentAccountId: snapshot.accountId,
        ),
      ),
      onOpenSecurity: (_) => context.goNamed(ApRouteNames.deviceList),
      onOpenSettings: (_) => context.goNamed(ApRouteNames.appSettings),
      onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
    ),
  );
}

abstract final class PlayShellRoute {
  static RouteBase build() => GoRoute(
    name: ApRouteNames.play,
    path: ApRoutePaths.play,
    builder: (BuildContext context, GoRouterState state) =>
        const ChildPlayFoundationScreen(),
  );
}

GoRouter createFamilyRouter({
  required ApRouteGuards guards,
  required bool includeDevelopmentRoutes,
}) => GoRouter(
  initialLocation: ApRoutePaths.bootstrap,
  redirect: (BuildContext context, GoRouterState state) =>
      guards.redirect(state),
  routes: <RouteBase>[
    GoRoute(
      name: ApRouteNames.bootstrap,
      path: ApRoutePaths.bootstrap,
      builder: (BuildContext context, GoRouterState state) =>
          IdentityBootstrapScreen(
            onContinue: (IdentityBootstrapDestination destination) {
              context.goNamed(
                destination == IdentityBootstrapDestination.parentHome
                    ? ApRouteNames.parent
                    : ApRouteNames.adultEntry,
              );
            },
            onUseOffline: () => context.goNamed(ApRouteNames.home),
            onSafeExit: () => context.goNamed(ApRouteNames.home),
          ),
    ),
    GoRoute(
      name: ApRouteNames.adultEntry,
      path: ApRoutePaths.adultEntry,
      builder: (BuildContext context, GoRouterState state) =>
          AdultAuthEntryScreen(
            onBack: () => context.goNamed(ApRouteNames.bootstrap),
            onHelp: () {
              final AppLocalizations copy = AppLocalizations.of(context);
              ApSnackbar.show(context, message: copy.adultAuthHelpMessage);
            },
            onRecoveryRequested: (String subject) => context.goNamed(
              ApRouteNames.accountRecovery,
              extra: AccountRecoveryRouteContext(subject: subject),
            ),
            onChallengeReady:
                (AdultAuthChallengeAcknowledgement acknowledgement) {
                  if (acknowledgement.method == AdultAuthMethod.passkey) {
                    context.goNamed(
                      ApRouteNames.passkeyVerification,
                      extra: acknowledgement,
                    );
                  } else if (acknowledgement.method ==
                      AdultAuthMethod.emailOtp) {
                    context.goNamed(
                      ApRouteNames.emailOtpVerification,
                      extra: acknowledgement,
                    );
                  }
                },
          ),
    ),
    GoRoute(
      name: ApRouteNames.passkeyVerification,
      path: ApRoutePaths.passkeyVerification,
      redirect: (BuildContext context, GoRouterState state) =>
          state.extra is AdultAuthChallengeAcknowledgement
          ? null
          : ApRoutePaths.adultEntry,
      builder: (BuildContext context, GoRouterState state) {
        final AdultAuthChallengeAcknowledgement challenge =
            state.extra! as AdultAuthChallengeAcknowledgement;
        final ProviderContainer container = ProviderScope.containerOf(
          context,
          listen: false,
        );
        final bool recovery = challenge.purpose == AdultAuthPurpose.recovery;
        final String recoverySubject = recovery
            ? container.read(accountRecoveryControllerProvider).subject
            : '';
        void returnToAdultEntry() {
          if (recovery) {
            context.goNamed(
              ApRouteNames.accountRecovery,
              extra: AccountRecoveryRouteContext(subject: recoverySubject),
            );
          } else {
            container.read(adultAuthEntryControllerProvider.notifier).reset();
            context.goNamed(ApRouteNames.adultEntry);
          }
        }

        return PasskeyVerificationScreen(
          challenge: challenge,
          onBack: returnToAdultEntry,
          onHelp: () {
            final AppLocalizations copy = AppLocalizations.of(context);
            ApSnackbar.show(context, message: copy.passkeyHelpMessage);
          },
          onUseAlternative: recovery
              ? () async {
                  final AccountRecoveryActionResult? result = await container
                      .read(accountRecoveryControllerProvider.notifier)
                      .requestEmailCodeChallenge();
                  if (!context.mounted) {
                    return;
                  }
                  if (result case AccountRecoveryChallengeReady(
                    challenge: final AdultAuthChallengeAcknowledgement
                    emailChallenge,
                  )) {
                    context.goNamed(
                      ApRouteNames.emailOtpVerification,
                      extra: emailChallenge,
                    );
                  } else {
                    context.goNamed(
                      ApRouteNames.accountRecovery,
                      extra: AccountRecoveryRouteContext(
                        subject: recoverySubject,
                      ),
                    );
                  }
                }
              : returnToAdultEntry,
          onVerified: (AdultAuthSessionResult session) {
            if (recovery) {
              context.goNamed(
                ApRouteNames.accountRecovery,
                extra: AccountRecoveryRouteContext(
                  subject: recoverySubject,
                  verificationReceipt: AccountRecoveryVerificationReceipt(
                    subject: recoverySubject,
                    challenge: challenge,
                    verificationResult: session,
                  ),
                ),
              );
            } else {
              context.goNamed(ApRouteNames.parent);
            }
          },
        );
      },
    ),
    GoRoute(
      name: ApRouteNames.emailOtpVerification,
      path: ApRoutePaths.emailOtpVerification,
      redirect: (BuildContext context, GoRouterState state) =>
          state.extra is AdultAuthChallengeAcknowledgement
          ? null
          : ApRoutePaths.adultEntry,
      builder: (BuildContext context, GoRouterState state) {
        final AdultAuthChallengeAcknowledgement challenge =
            state.extra! as AdultAuthChallengeAcknowledgement;
        final ProviderContainer container = ProviderScope.containerOf(
          context,
          listen: false,
        );
        final bool recovery = challenge.purpose == AdultAuthPurpose.recovery;
        final String email = recovery
            ? container.read(accountRecoveryControllerProvider).subject
            : container.read(adultAuthEntryControllerProvider).lastEmail;

        void returnToAdultEntry() {
          if (recovery) {
            context.goNamed(
              ApRouteNames.accountRecovery,
              extra: AccountRecoveryRouteContext(subject: email),
            );
          } else {
            container.read(adultAuthEntryControllerProvider.notifier).reset();
            context.goNamed(ApRouteNames.adultEntry);
          }
        }

        return EmailOtpVerificationScreen(
          challenge: challenge,
          email: email,
          onBack: returnToAdultEntry,
          onHelp: () {
            final AppLocalizations copy = AppLocalizations.of(context);
            ApSnackbar.show(context, message: copy.emailCodeHelpMessage);
          },
          onChangeEmail: () {
            container.read(adultAuthEntryControllerProvider.notifier).reset();
            context.goNamed(ApRouteNames.adultEntry);
          },
          onVerified: (AdultAuthSessionResult session) {
            if (recovery) {
              context.goNamed(
                ApRouteNames.accountRecovery,
                extra: AccountRecoveryRouteContext(
                  subject: email,
                  verificationReceipt: AccountRecoveryVerificationReceipt(
                    subject: email,
                    challenge: challenge,
                    verificationResult: session,
                  ),
                ),
              );
            } else {
              context.goNamed(ApRouteNames.parent);
            }
          },
        );
      },
    ),
    GoRoute(
      name: ApRouteNames.accountRecovery,
      path: ApRoutePaths.accountRecovery,
      builder: (BuildContext context, GoRouterState state) {
        final AccountRecoveryRouteContext routeContext =
            state.extra is AccountRecoveryRouteContext
            ? state.extra! as AccountRecoveryRouteContext
            : const AccountRecoveryRouteContext(subject: '');
        return AccountRecoveryScreen(
          subject: routeContext.subject,
          verificationReceipt: routeContext.verificationReceipt,
          onBack: () => context.goNamed(ApRouteNames.adultEntry),
          onHelp: () {
            final AppLocalizations copy = AppLocalizations.of(context);
            ApSnackbar.show(context, message: copy.accountRecoveryHelpMessage);
          },
          onChallengeReady: (AdultAuthChallengeAcknowledgement challenge) {
            context.goNamed(
              challenge.method == AdultAuthMethod.passkey
                  ? ApRouteNames.passkeyVerification
                  : ApRouteNames.emailOtpVerification,
              extra: challenge,
            );
          },
          onCompleted: (_) => context.goNamed(ApRouteNames.parent),
        );
      },
    ),
    GoRoute(
      name: ApRouteNames.recentAuthentication,
      path: ApRoutePaths.recentAuthentication,
      redirect: (BuildContext context, GoRouterState state) =>
          state.extra is RecentAuthenticationRouteContext
          ? null
          : ApRoutePaths.parent,
      builder: (BuildContext context, GoRouterState state) {
        final RecentAuthenticationRouteContext routeContext =
            state.extra! as RecentAuthenticationRouteContext;
        return RecentAuthenticationScreen(
          routeContext: routeContext,
          onBack: () =>
              routeContext.request.returnIntent == 'dev/authentication-methods'
              ? context.goNamed(ApRouteNames.authenticationMethodsDevelopment)
              : routeContext.request.returnIntent == 'dev/family-member-detail'
              ? context.goNamed(ApRouteNames.familyMemberDetailDevelopment)
              : routeContext.request.returnIntent ==
                    'dev/family/shared-device-mode'
              ? context.goNamed(
                  ApRouteNames.sharedDeviceModeDevelopment,
                  extra: routeContext.returnContext,
                )
              : routeContext.request.returnIntent == 'family/shared-device-mode'
              ? context.goNamed(
                  ApRouteNames.sharedDeviceMode,
                  extra: routeContext.returnContext,
                )
              : context.goNamed(ApRouteNames.parent),
          onHelp: () {
            final AppLocalizations copy = AppLocalizations.of(context);
            ApSnackbar.show(context, message: copy.recentAuthHelpMessage);
          },
          onSessionExpired: () => context.goNamed(ApRouteNames.adultEntry),
          onCompleted: (RecentAuthenticationReceipt receipt) {
            if (routeContext.request.returnIntent ==
                'dev/authentication-methods') {
              context.goNamed(
                ApRouteNames.authenticationMethodsDevelopment,
                extra: const AuthenticationMethodsContext().resumeWithStepUp(
                  receipt.intent.intentId,
                ),
              );
              return;
            }
            if (routeContext.request.returnIntent == 'dev/device-access') {
              context.goNamed(ApRouteNames.deviceListDevelopment);
              return;
            }
            if (routeContext.request.returnIntent ==
                'dev/family-member-detail') {
              context.goNamed(
                ApRouteNames.familyMemberDetailDevelopment,
                extra: _developmentFamilyMemberDetailContext.resumeWithStepUp(
                  receipt.intent.intentId,
                ),
              );
              return;
            }
            final Object? sharedDeviceContext = routeContext.returnContext;
            if (sharedDeviceContext is SharedDeviceModeContext &&
                (routeContext.request.returnIntent ==
                        'family/shared-device-mode' ||
                    routeContext.request.returnIntent ==
                        'dev/family/shared-device-mode')) {
              context.goNamed(
                routeContext.request.returnIntent.startsWith('dev/')
                    ? ApRouteNames.sharedDeviceModeDevelopment
                    : ApRouteNames.sharedDeviceMode,
                extra: sharedDeviceContext.resumeWithStepUp(
                  receipt.intent.intentId,
                ),
              );
              return;
            }
            context.goNamed(ApRouteNames.parent);
          },
        );
      },
    ),
    GoRoute(
      name: ApRouteNames.home,
      path: ApRoutePaths.home,
      builder: (BuildContext context, GoRouterState state) =>
          FoundationHome(showDevelopmentLinks: includeDevelopmentRoutes),
    ),
    ParentShellRoute.build(),
    PlayShellRoute.build(),
    GoRoute(
      name: ApRouteNames.parentGate,
      path: ApRoutePaths.parentGate,
      builder: (BuildContext context, GoRouterState state) =>
          const ParentGateFoundationScreen(),
    ),
    GoRoute(
      name: ApRouteNames.error,
      path: ApRoutePaths.error,
      builder: (BuildContext context, GoRouterState state) =>
          const FoundationErrorScreen(),
    ),
    GoRoute(
      name: ApRouteNames.dataTransparency,
      path: ApRoutePaths.dataTransparency,
      builder: (BuildContext context, GoRouterState state) =>
          DataTransparencyScreen(
            onBack: () => context.goNamed(ApRouteNames.parent),
            onHelp: () {
              final AppLocalizations copy = AppLocalizations.of(context);
              ApSnackbar.show(
                context,
                message: copy.dataTransparencyHelpMessage,
              );
            },
            onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
            onChoicesRequested: () =>
                context.goNamed(ApRouteNames.householdCreation),
          ),
    ),
    GoRoute(
      name: ApRouteNames.householdCreation,
      path: ApRoutePaths.householdCreation,
      builder: (BuildContext context, GoRouterState state) =>
          HouseholdCreationScreen(
            onBack: () => context.goNamed(ApRouteNames.dataTransparency),
            onHelp: () {
              final AppLocalizations copy = AppLocalizations.of(context);
              ApSnackbar.show(
                context,
                message: copy.householdCreationHelpMessage,
              );
            },
            onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
            onCompleted: (HouseholdCreationReceipt receipt) =>
                context.goNamed(ApRouteNames.parent),
          ),
    ),
    GoRoute(
      name: ApRouteNames.familyMembers,
      path: ApRoutePaths.familyMembers,
      redirect: (BuildContext context, GoRouterState state) =>
          state.extra is FamilyMemberDirectoryContext
          ? null
          : ApRoutePaths.parent,
      builder: (BuildContext context, GoRouterState state) =>
          FamilyMemberDirectoryScreen(
            routeContext: state.extra! as FamilyMemberDirectoryContext,
            returnState: FamilyMemberDirectoryReturnState.standard,
            onBack: () => context.goNamed(ApRouteNames.parent),
            onHelp: () => ApSnackbar.show(
              context,
              message: AppLocalizations.of(context).familyMembersHelpMessage,
            ),
            onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
            onInvite: () => context.goNamed(ApRouteNames.parent),
            onMemberSelected: (_) => context.goNamed(ApRouteNames.parent),
            onInvitationSelected: (_) => context.goNamed(ApRouteNames.parent),
          ),
    ),
    GoRoute(
      name: ApRouteNames.caregiverChildAccess,
      path: ApRoutePaths.caregiverChildAccess,
      redirect: (BuildContext context, GoRouterState state) =>
          state.extra is CaregiverChildAccessContext
          ? null
          : ApRoutePaths.parent,
      builder: (BuildContext context, GoRouterState state) =>
          CaregiverChildAccessScreen(
            routeContext: state.extra! as CaregiverChildAccessContext,
            onBack: () => context.goNamed(ApRouteNames.parent),
            onHelp: () => ApSnackbar.show(
              context,
              message: AppLocalizations.of(
                context,
              ).caregiverChildAccessHelpMessage,
            ),
            onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
            onRecentAuthentication: () => context.goNamed(
              ApRouteNames.recentAuthentication,
              extra: const RecentAuthenticationRouteContext(
                request: RecentAuthenticationRequest(
                  purpose: RecentAuthenticationPurpose.memberChange,
                  returnIntent: 'family/caregiver-child-access',
                ),
              ),
            ),
            onCreateProfile: () => context.goNamed(ApRouteNames.parent),
            onCompleted: (_) => context.goNamed(ApRouteNames.parent),
          ),
    ),
    GoRoute(
      name: ApRouteNames.childProfileCreation,
      path: ApRoutePaths.childProfileCreation,
      redirect: (BuildContext context, GoRouterState state) =>
          state.extra is ChildProfileCreationContext
          ? null
          : ApRoutePaths.parent,
      builder: (BuildContext context, GoRouterState state) =>
          ChildProfileCreationScreen(
            routeContext: state.extra! as ChildProfileCreationContext,
            onBack: () => context.goNamed(ApRouteNames.parent),
            onHelp: () => ApSnackbar.show(
              context,
              message: AppLocalizations.of(
                context,
              ).childProfileCreationHelpMessage,
            ),
            onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
            onCompleted: (_) => context.goNamed(ApRouteNames.parent),
          ),
    ),
    GoRoute(
      name: ApRouteNames.childProfileManagement,
      path: ApRoutePaths.childProfileManagement,
      redirect: (BuildContext context, GoRouterState state) =>
          state.extra is ChildProfileManagementContext
          ? null
          : ApRoutePaths.parent,
      builder: (BuildContext context, GoRouterState state) =>
          ChildProfileManagementScreen(
            routeContext: state.extra! as ChildProfileManagementContext,
            onBack: () => context.goNamed(ApRouteNames.parent),
            onHelp: () => ApSnackbar.show(
              context,
              message: AppLocalizations.of(
                context,
              ).childProfileManagementHelpMessage,
            ),
            onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
            onRecentAuthentication: () => context.goNamed(
              ApRouteNames.recentAuthentication,
              extra: const RecentAuthenticationRouteContext(
                request: RecentAuthenticationRequest(
                  purpose: RecentAuthenticationPurpose.childArchive,
                  returnIntent: 'parent/family/child-profile',
                ),
              ),
            ),
            onCompleted: (_) => context.goNamed(ApRouteNames.parent),
          ),
    ),
    GoRoute(
      name: ApRouteNames.deviceList,
      path: ApRoutePaths.deviceList,
      builder: (BuildContext context, GoRouterState state) => DeviceListScreen(
        routeContext: state.extra is DeviceListContext
            ? state.extra! as DeviceListContext
            : const DeviceListContext(),
        onBack: () => context.goNamed(ApRouteNames.parent),
        onHelp: () => ApSnackbar.show(
          context,
          message: AppLocalizations.of(context).deviceListHelpMessage,
        ),
        onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
        onDeviceSelected: (AdultDeviceSummary device) => context.goNamed(
          ApRouteNames.deviceAccessDetail,
          extra: DeviceAccessDetailContext(
            targetKind: DeviceAccessTargetKind.device,
            targetId: device.deviceId,
          ),
        ),
        onSignOutOtherDevices: () => ApSnackbar.show(
          context,
          message: AppLocalizations.of(
            context,
          ).familyMembersDetailsUnavailableMessage,
        ),
      ),
    ),
    GoRoute(
      name: ApRouteNames.deviceAccessDetail,
      path: ApRoutePaths.deviceAccessDetail,
      redirect: (BuildContext context, GoRouterState state) =>
          state.extra is DeviceAccessDetailContext
          ? null
          : ApRoutePaths.deviceList,
      builder: (BuildContext context, GoRouterState state) =>
          DeviceAccessDetailScreen(
            routeContext: state.extra! as DeviceAccessDetailContext,
            onBack: () => context.goNamed(ApRouteNames.deviceList),
            onHelp: () => ApSnackbar.show(
              context,
              message: AppLocalizations.of(
                context,
              ).deviceAccessDetailHelpMessage,
            ),
            onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
            onRecentAuthentication: (DeviceAccessTargetKind kind) =>
                context.goNamed(
                  ApRouteNames.recentAuthentication,
                  extra: RecentAuthenticationRouteContext(
                    request: RecentAuthenticationRequest(
                      purpose: kind == DeviceAccessTargetKind.device
                          ? RecentAuthenticationPurpose.deviceRevoke
                          : RecentAuthenticationPurpose.sessionRevoke,
                      returnIntent: 'security/device-access',
                    ),
                  ),
                ),
            onCompleted: (_) => context.goNamed(ApRouteNames.deviceList),
          ),
    ),
    GoRoute(
      name: ApRouteNames.securityAlert,
      path: ApRoutePaths.securityAlert,
      redirect: (BuildContext context, GoRouterState state) =>
          state.extra is SecurityAlertContext ? null : ApRoutePaths.parent,
      builder: (BuildContext context, GoRouterState state) =>
          SecurityAlertScreen(
            routeContext: state.extra! as SecurityAlertContext,
            onBack: () => context.goNamed(ApRouteNames.parent),
            onHelp: () => ApSnackbar.show(
              context,
              message: AppLocalizations.of(context).securityAlertHelpMessage,
            ),
            onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
            onOpenDevice: (String deviceId) => context.goNamed(
              ApRouteNames.deviceAccessDetail,
              extra: DeviceAccessDetailContext(
                targetKind: DeviceAccessTargetKind.device,
                targetId: deviceId,
              ),
            ),
            onOpenDeviceList: () => context.goNamed(ApRouteNames.deviceList),
            onCompleted: (_) => context.goNamed(ApRouteNames.parent),
          ),
    ),
    GoRoute(
      name: ApRouteNames.appSettings,
      path: ApRoutePaths.appSettings,
      builder: (BuildContext context, GoRouterState state) => AppSettingsScreen(
        onBack: () => context.goNamed(ApRouteNames.parent),
        onHelp: () => ApSnackbar.show(
          context,
          message: AppLocalizations.of(context).appSettingsHelpMessage,
        ),
        onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
        onOpenDeviceSettings: () => ApSnackbar.show(
          context,
          message: AppLocalizations.of(context).appSettingsHelpMessage,
        ),
        onCompleted: () => context.goNamed(ApRouteNames.parent),
      ),
    ),
    GoRoute(
      name: ApRouteNames.sharedDeviceMode,
      path: ApRoutePaths.sharedDeviceMode,
      redirect: (BuildContext context, GoRouterState state) =>
          state.extra is SharedDeviceModeContext ? null : ApRoutePaths.parent,
      builder: (BuildContext context, GoRouterState state) {
        final SharedDeviceModeContext routeContext =
            state.extra! as SharedDeviceModeContext;
        return SharedDeviceModeScreen(
          routeContext: routeContext,
          onBack: () => context.goNamed(ApRouteNames.parent),
          onHelp: () => ApSnackbar.show(
            context,
            message: AppLocalizations.of(context).sharedDeviceModeHelpMessage,
          ),
          onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
          onRecentAuthentication: () => context.goNamed(
            ApRouteNames.recentAuthentication,
            extra: RecentAuthenticationRouteContext(
              request: const RecentAuthenticationRequest(
                purpose: RecentAuthenticationPurpose.sharedDeviceDisable,
                returnIntent: 'family/shared-device-mode',
              ),
              returnContext: routeContext,
            ),
          ),
          onCompleted: (_) => context.goNamed(ApRouteNames.parent),
        );
      },
    ),
    if (includeDevelopmentRoutes) ...<RouteBase>[
      GoRoute(
        name: ApRouteNames.familyMembersDevelopment,
        path: ApRoutePaths.familyMembersDevelopment,
        builder: (BuildContext context, GoRouterState state) =>
            FamilyMemberDirectoryScreen(
              routeContext: _developmentFamilyMemberDirectoryContext,
              returnState:
                  state.uri.queryParameters['result'] == 'invitation-created'
                  ? FamilyMemberDirectoryReturnState.invitationCreated
                  : FamilyMemberDirectoryReturnState.standard,
              onBack: () => context.goNamed(ApRouteNames.parent),
              onHelp: () {
                final AppLocalizations copy = AppLocalizations.of(context);
                ApSnackbar.show(
                  context,
                  message: copy.familyMembersHelpMessage,
                );
              },
              onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
              onInvite: () => context.goNamed(
                ApRouteNames.familyInvitationDevelopment,
                queryParameters: const <String, String>{'from': 'members'},
              ),
              onMemberSelected: (FamilyMemberSummary member) {
                context.goNamed(
                  ApRouteNames.familyMemberDetailDevelopment,
                  extra: FamilyMemberDetailContext(
                    familyId: _developmentFamilyMemberDirectoryContext.familyId,
                    memberId: member.memberId,
                    currentAccountId: _developmentFamilyMemberDirectoryContext
                        .currentAccountId,
                  ),
                );
              },
              onInvitationSelected:
                  (PendingFamilyInvitationSummary invitation) {
                    context.goNamed(
                      ApRouteNames.inviteResponseDevelopment,
                      extra: InviteResponseContext(
                        inviteId: invitation.inviteId,
                        inviteProof: _developmentInviteProof,
                      ),
                    );
                  },
            ),
      ),
      GoRoute(
        name: ApRouteNames.familyInvitationDevelopment,
        path: ApRoutePaths.familyInvitationDevelopment,
        builder: (BuildContext context, GoRouterState state) {
          final bool fromMembers =
              state.uri.queryParameters['from'] == 'members';
          return FamilyInvitationScreen(
            routeContext: _developmentFamilyInvitationContext,
            onBack: () => context.goNamed(
              fromMembers
                  ? ApRouteNames.familyMembersDevelopment
                  : ApRouteNames.parent,
            ),
            onHelp: () {
              final AppLocalizations copy = AppLocalizations.of(context);
              ApSnackbar.show(
                context,
                message: copy.familyInvitationHelpMessage,
              );
            },
            onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
            onCompleted: (FamilyInvitationReceipt receipt) => context.goNamed(
              fromMembers
                  ? ApRouteNames.familyMembersDevelopment
                  : ApRouteNames.parent,
              queryParameters: fromMembers
                  ? const <String, String>{'result': 'invitation-created'}
                  : const <String, String>{},
            ),
          );
        },
      ),
      GoRoute(
        name: ApRouteNames.inviteResponseDevelopment,
        path: ApRoutePaths.inviteResponseDevelopment,
        redirect: (BuildContext context, GoRouterState state) =>
            state.extra is InviteResponseContext
            ? null
            : ApRoutePaths.familyMembersDevelopment,
        builder: (BuildContext context, GoRouterState state) =>
            InviteResponseScreen(
              routeContext: state.extra! as InviteResponseContext,
              onBack: () =>
                  context.goNamed(ApRouteNames.familyMembersDevelopment),
              onHelp: () {
                final AppLocalizations copy = AppLocalizations.of(context);
                ApSnackbar.show(
                  context,
                  message: copy.inviteResponseHelpMessage,
                );
              },
              onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
              onCompleted: (_) =>
                  context.goNamed(ApRouteNames.familyMembersDevelopment),
            ),
      ),
      GoRoute(
        name: ApRouteNames.familyMemberDetailDevelopment,
        path: ApRoutePaths.familyMemberDetailDevelopment,
        builder: (BuildContext context, GoRouterState state) {
          final FamilyMemberDetailContext routeContext =
              state.extra is FamilyMemberDetailContext
              ? state.extra! as FamilyMemberDetailContext
              : _developmentFamilyMemberDetailContext;
          return FamilyMemberDetailScreen(
            routeContext: routeContext,
            onBack: () =>
                context.goNamed(ApRouteNames.familyMembersDevelopment),
            onHelp: () {
              final AppLocalizations copy = AppLocalizations.of(context);
              ApSnackbar.show(
                context,
                message: copy.familyMemberDetailHelpMessage,
              );
            },
            onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
            onRecentAuthentication: () => context.goNamed(
              ApRouteNames.recentAuthentication,
              extra: const RecentAuthenticationRouteContext(
                request: RecentAuthenticationRequest(
                  purpose: RecentAuthenticationPurpose.memberChange,
                  returnIntent: 'dev/family-member-detail',
                ),
              ),
            ),
            onChildScope: (FamilyMemberDetailSnapshot member) =>
                context.goNamed(
                  ApRouteNames.caregiverChildAccessDevelopment,
                  extra: CaregiverChildAccessContext(
                    familyId: member.familyId,
                    memberId: member.memberId,
                  ),
                ),
            onCompleted: () =>
                context.goNamed(ApRouteNames.familyMembersDevelopment),
          );
        },
      ),
      GoRoute(
        name: ApRouteNames.caregiverChildAccessDevelopment,
        path: ApRoutePaths.caregiverChildAccessDevelopment,
        builder: (BuildContext context, GoRouterState state) =>
            CaregiverChildAccessScreen(
              routeContext: state.extra is CaregiverChildAccessContext
                  ? state.extra! as CaregiverChildAccessContext
                  : _developmentCaregiverChildAccessContext,
              onBack: () => state.extra is CaregiverChildAccessContext
                  ? context.goNamed(
                      ApRouteNames.familyMemberDetailDevelopment,
                      extra: FamilyMemberDetailContext(
                        familyId: (state.extra! as CaregiverChildAccessContext)
                            .familyId,
                        memberId: (state.extra! as CaregiverChildAccessContext)
                            .memberId,
                        currentAccountId:
                            _developmentFamilyMemberDirectoryContext
                                .currentAccountId,
                      ),
                    )
                  : context.goNamed(ApRouteNames.parent),
              onHelp: () {
                final AppLocalizations copy = AppLocalizations.of(context);
                ApSnackbar.show(
                  context,
                  message: copy.caregiverChildAccessHelpMessage,
                );
              },
              onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
              onRecentAuthentication: () => context.goNamed(
                ApRouteNames.recentAuthentication,
                extra: const RecentAuthenticationRouteContext(
                  request: RecentAuthenticationRequest(
                    purpose: RecentAuthenticationPurpose.memberChange,
                    returnIntent: 'parent/family/caregiver-child-access',
                  ),
                ),
              ),
              onCreateProfile: () => context.goNamed(
                ApRouteNames.childProfileCreationDevelopment,
                queryParameters: const <String, String>{
                  'from': 'caregiver-access',
                },
              ),
              onCompleted: (CaregiverChildAccessReceipt receipt) =>
                  context.goNamed(ApRouteNames.parent),
            ),
      ),
      GoRoute(
        name: ApRouteNames.childProfileCreationDevelopment,
        path: ApRoutePaths.childProfileCreationDevelopment,
        builder: (BuildContext context, GoRouterState state) {
          final bool fromCaregiverAccess =
              state.uri.queryParameters['from'] == 'caregiver-access';
          return ChildProfileCreationScreen(
            routeContext: _developmentChildProfileCreationContext,
            onBack: () => context.goNamed(
              fromCaregiverAccess
                  ? ApRouteNames.caregiverChildAccessDevelopment
                  : ApRouteNames.parent,
            ),
            onHelp: () {
              final AppLocalizations copy = AppLocalizations.of(context);
              ApSnackbar.show(
                context,
                message: copy.childProfileCreationHelpMessage,
              );
            },
            onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
            onCompleted: (ChildProfileCreationReceipt receipt) =>
                context.goNamed(ApRouteNames.parent),
          );
        },
      ),
      GoRoute(
        name: ApRouteNames.childProfileManagementDevelopment,
        path: ApRoutePaths.childProfileManagementDevelopment,
        builder: (BuildContext context, GoRouterState state) =>
            ChildProfileManagementScreen(
              routeContext: _developmentChildProfileManagementContext,
              onBack: () => context.goNamed(ApRouteNames.parent),
              onHelp: () {
                final AppLocalizations copy = AppLocalizations.of(context);
                ApSnackbar.show(
                  context,
                  message: copy.childProfileManagementHelpMessage,
                );
              },
              onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
              onRecentAuthentication: () => context.goNamed(
                ApRouteNames.recentAuthentication,
                extra: const RecentAuthenticationRouteContext(
                  request: RecentAuthenticationRequest(
                    purpose: RecentAuthenticationPurpose.childArchive,
                    returnIntent: 'parent/family/child-profile',
                  ),
                ),
              ),
              onCompleted: (ChildProfileSnapshot snapshot) =>
                  context.goNamed(ApRouteNames.parent),
            ),
      ),
      GoRoute(
        name: ApRouteNames.deviceListDevelopment,
        path: ApRoutePaths.deviceListDevelopment,
        builder: (BuildContext context, GoRouterState state) =>
            DeviceListScreen(
              routeContext: _developmentDeviceListContext,
              onBack: () => context.goNamed(ApRouteNames.parent),
              onHelp: () {
                final AppLocalizations copy = AppLocalizations.of(context);
                ApSnackbar.show(context, message: copy.deviceListHelpMessage);
              },
              onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
              onDeviceSelected: (AdultDeviceSummary device) => context.goNamed(
                ApRouteNames.deviceAccessDetailDevelopment,
                extra: DeviceAccessDetailContext(
                  targetKind: DeviceAccessTargetKind.device,
                  targetId: device.deviceId,
                  currentDeviceId:
                      _developmentDeviceListContext.currentDeviceId,
                ),
              ),
              onSignOutOtherDevices: () {
                final AppLocalizations copy = AppLocalizations.of(context);
                ApSnackbar.show(
                  context,
                  message: copy.familyMembersDetailsUnavailableMessage,
                );
              },
            ),
      ),
      GoRoute(
        name: ApRouteNames.deviceAccessDetailDevelopment,
        path: ApRoutePaths.deviceAccessDetailDevelopment,
        redirect: (BuildContext context, GoRouterState state) =>
            state.extra is DeviceAccessDetailContext
            ? null
            : ApRoutePaths.deviceListDevelopment,
        builder: (BuildContext context, GoRouterState state) =>
            DeviceAccessDetailScreen(
              routeContext: state.extra! as DeviceAccessDetailContext,
              onBack: () => context.goNamed(ApRouteNames.deviceListDevelopment),
              onHelp: () {
                final AppLocalizations copy = AppLocalizations.of(context);
                ApSnackbar.show(
                  context,
                  message: copy.deviceAccessDetailHelpMessage,
                );
              },
              onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
              onRecentAuthentication: (DeviceAccessTargetKind kind) =>
                  context.goNamed(
                    ApRouteNames.recentAuthentication,
                    extra: RecentAuthenticationRouteContext(
                      request: RecentAuthenticationRequest(
                        purpose: kind == DeviceAccessTargetKind.device
                            ? RecentAuthenticationPurpose.deviceRevoke
                            : RecentAuthenticationPurpose.sessionRevoke,
                        returnIntent: 'dev/device-access',
                      ),
                    ),
                  ),
              onCompleted: (_) =>
                  context.goNamed(ApRouteNames.deviceListDevelopment),
            ),
      ),
      GoRoute(
        name: ApRouteNames.authenticationMethodsDevelopment,
        path: ApRoutePaths.authenticationMethodsDevelopment,
        builder: (BuildContext context, GoRouterState state) =>
            AuthenticationMethodsScreen(
              routeContext: state.extra is AuthenticationMethodsContext
                  ? state.extra! as AuthenticationMethodsContext
                  : const AuthenticationMethodsContext(),
              onBack: () => context.goNamed(ApRouteNames.parent),
              onHelp: () {
                final AppLocalizations copy = AppLocalizations.of(context);
                ApSnackbar.show(
                  context,
                  message: copy.authenticationMethodsHelpMessage,
                );
              },
              onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
              onRecentAuthentication: () => context.goNamed(
                ApRouteNames.recentAuthentication,
                extra: const RecentAuthenticationRouteContext(
                  request: RecentAuthenticationRequest(
                    purpose: RecentAuthenticationPurpose.factorChange,
                    returnIntent: 'dev/authentication-methods',
                  ),
                ),
              ),
              onCompleted: (_) => context.goNamed(ApRouteNames.parent),
            ),
      ),
      GoRoute(
        name: ApRouteNames.securityAlertDevelopment,
        path: ApRoutePaths.securityAlertDevelopment,
        builder: (BuildContext context, GoRouterState state) =>
            SecurityAlertScreen(
              routeContext: _developmentSecurityAlertContext,
              onBack: () => context.goNamed(ApRouteNames.parent),
              onHelp: () {
                final AppLocalizations copy = AppLocalizations.of(context);
                ApSnackbar.show(
                  context,
                  message: copy.securityAlertHelpMessage,
                );
              },
              onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
              onOpenDevice: (String deviceId) => context.goNamed(
                ApRouteNames.deviceAccessDetailDevelopment,
                extra: DeviceAccessDetailContext(
                  targetKind: DeviceAccessTargetKind.device,
                  targetId: deviceId,
                  currentDeviceId:
                      _developmentDeviceListContext.currentDeviceId,
                ),
              ),
              onOpenDeviceList: () =>
                  context.goNamed(ApRouteNames.deviceListDevelopment),
              onCompleted: (_) => context.goNamed(ApRouteNames.parent),
            ),
      ),
      GoRoute(
        name: ApRouteNames.appSettingsDevelopment,
        path: ApRoutePaths.appSettingsDevelopment,
        builder: (BuildContext context, GoRouterState state) =>
            AppSettingsScreen(
              onBack: () => context.goNamed(ApRouteNames.parent),
              onHelp: () {
                final AppLocalizations copy = AppLocalizations.of(context);
                ApSnackbar.show(context, message: copy.appSettingsHelpMessage);
              },
              onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
              onOpenDeviceSettings: () {
                final AppLocalizations copy = AppLocalizations.of(context);
                ApSnackbar.show(context, message: copy.appSettingsHelpMessage);
              },
              onCompleted: () => context.goNamed(ApRouteNames.parent),
            ),
      ),
      GoRoute(
        name: ApRouteNames.sharedDeviceModeDevelopment,
        path: ApRoutePaths.sharedDeviceModeDevelopment,
        builder: (BuildContext context, GoRouterState state) {
          final SharedDeviceModeContext routeContext =
              state.extra is SharedDeviceModeContext
              ? state.extra! as SharedDeviceModeContext
              : syntheticSharedDeviceModeContext;
          return SharedDeviceModeScreen(
            routeContext: routeContext,
            onBack: () => context.goNamed(ApRouteNames.parent),
            onHelp: () => ApSnackbar.show(
              context,
              message: AppLocalizations.of(context).sharedDeviceModeHelpMessage,
            ),
            onSignIn: () => context.goNamed(ApRouteNames.adultEntry),
            onRecentAuthentication: () => context.goNamed(
              ApRouteNames.recentAuthentication,
              extra: RecentAuthenticationRouteContext(
                request: const RecentAuthenticationRequest(
                  purpose: RecentAuthenticationPurpose.sharedDeviceDisable,
                  returnIntent: 'dev/family/shared-device-mode',
                ),
                returnContext: routeContext,
              ),
            ),
            onCompleted: (_) => context.goNamed(ApRouteNames.parent),
          );
        },
      ),
      GoRoute(
        name: ApRouteNames.components,
        path: ApRoutePaths.components,
        builder: (BuildContext context, GoRouterState state) =>
            const ComponentGalleryScreen(),
      ),
      GoRoute(
        name: ApRouteNames.states,
        path: ApRoutePaths.states,
        builder: (BuildContext context, GoRouterState state) =>
            const StateGalleryScreen(),
      ),
      GoRoute(
        name: ApRouteNames.typography,
        path: ApRoutePaths.typography,
        builder: (BuildContext context, GoRouterState state) =>
            const TypographyGalleryScreen(),
      ),
      GoRoute(
        name: ApRouteNames.motion,
        path: ApRoutePaths.motion,
        builder: (BuildContext context, GoRouterState state) =>
            const MotionGalleryScreen(),
      ),
    ],
  ],
  errorBuilder: (BuildContext context, GoRouterState state) {
    final AppLocalizations copy = AppLocalizations.of(context);
    return FoundationErrorScreen(
      title: copy.notFoundTitle,
      message: copy.notFoundMessage,
    );
  },
);

final FamilyInvitationContext _developmentFamilyInvitationContext =
    FamilyInvitationContext(
      familyId: '70000000-0000-4000-8000-000000000038',
      initialRecipient: 'minh@example.test',
      initialRole: FamilyInviteRole.caregiver,
      childOptions: const <FamilyInviteChildOption>[
        FamilyInviteChildOption(
          id: '71000000-0000-4000-8000-000000000038',
          label: 'Bé Mây',
        ),
      ],
      initialChildProfileIds: const <String>{
        '71000000-0000-4000-8000-000000000038',
      },
      expiresInHours: 24,
      previewExpiresAtUtc: DateTime.utc(2027, 7, 20, 13),
    );

const FamilyMemberDirectoryContext _developmentFamilyMemberDirectoryContext =
    FamilyMemberDirectoryContext(
      familyId: '70000000-0000-4000-8000-000000000038',
      currentAccountId: '73000000-0000-4000-8000-000000000037',
    );

const FamilyMemberDetailContext _developmentFamilyMemberDetailContext =
    FamilyMemberDetailContext(
      familyId: '70000000-0000-4000-8000-000000000038',
      memberId: '72000000-0000-4000-8000-000000000038',
      currentAccountId: '73000000-0000-4000-8000-000000000037',
    );

const String _developmentInviteProof =
    'synthetic-purpose-bound-invite-proof-000000000009';

const CaregiverChildAccessContext _developmentCaregiverChildAccessContext =
    CaregiverChildAccessContext(
      familyId: '70000000-0000-4000-8000-000000000038',
      memberId: '72000000-0000-4000-8000-000000000040',
    );

const ChildProfileCreationContext _developmentChildProfileCreationContext =
    ChildProfileCreationContext(
      familyId: '70000000-0000-4000-8000-000000000038',
    );

const ChildProfileManagementContext _developmentChildProfileManagementContext =
    ChildProfileManagementContext(
      familyId: '70000000-0000-4000-8000-000000000038',
      childProfileId: '71000000-0000-4000-8000-000000000010',
    );

const DeviceListContext _developmentDeviceListContext = DeviceListContext(
  currentDeviceId: '70000000-0000-4000-8000-000000000041',
);

const SecurityAlertContext _developmentSecurityAlertContext =
    SecurityAlertContext(alertId: '44000000-0000-4000-8000-000000000044');
