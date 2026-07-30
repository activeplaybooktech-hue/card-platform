import 'dart:async';

import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/app.dart';
import 'package:family_mobile/app/bootstrap/app_bootstrap.dart';
import 'package:family_mobile/app/bootstrap/foundation_bootstrap_services.dart';
import 'package:family_mobile/app/errors/global_error_handling.dart';
import 'package:family_mobile/features/household/caregiver_child_access/application/caregiver_child_access_controller.dart';
import 'package:family_mobile/features/household/caregiver_child_access/data/caregiver_child_access_gateways.dart';
import 'package:family_mobile/features/household/child_profile_creation/application/child_profile_creation_controller.dart';
import 'package:family_mobile/features/household/child_profile_creation/data/child_profile_creation_gateways.dart';
import 'package:family_mobile/features/household/child_profile_management/application/child_profile_management_controller.dart';
import 'package:family_mobile/features/household/child_profile_management/data/child_profile_management_gateways.dart';
import 'package:family_mobile/features/household/data/household_api_providers.dart';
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
import 'package:family_mobile/features/household/parent_home/application/parent_home_controller.dart';
import 'package:family_mobile/features/household/parent_home/data/parent_home_gateways.dart';
import 'package:family_mobile/features/identity/account_recovery/application/account_recovery_controller.dart';
import 'package:family_mobile/features/identity/account_recovery/data/account_recovery_gateways.dart';
import 'package:family_mobile/features/identity/adult_entry/application/adult_auth_entry_controller.dart';
import 'package:family_mobile/features/identity/adult_entry/data/adult_auth_challenge_gateways.dart';
import 'package:family_mobile/features/identity/app_settings/application/app_settings_controller.dart';
import 'package:family_mobile/features/identity/app_settings/data/app_settings_gateways.dart';
import 'package:family_mobile/features/identity/authentication_methods/application/authentication_methods_controller.dart';
import 'package:family_mobile/features/identity/authentication_methods/data/authentication_methods_gateways.dart';
import 'package:family_mobile/features/identity/bootstrap/application/identity_bootstrap_controller.dart';
import 'package:family_mobile/features/identity/device_access_detail/application/device_access_detail_controller.dart';
import 'package:family_mobile/features/identity/device_access_detail/data/device_access_detail_gateways.dart';
import 'package:family_mobile/features/identity/device_list/application/device_list_controller.dart';
import 'package:family_mobile/features/identity/device_list/data/device_list_gateways.dart';
import 'package:family_mobile/features/identity/email_otp_verification/application/email_otp_verification_controller.dart';
import 'package:family_mobile/features/identity/email_otp_verification/data/email_otp_verification_gateways.dart';
import 'package:family_mobile/features/identity/passkey_verification/application/passkey_verification_controller.dart';
import 'package:family_mobile/features/identity/passkey_verification/data/passkey_verification_gateways.dart';
import 'package:family_mobile/features/identity/recent_authentication/application/recent_authentication_controller.dart';
import 'package:family_mobile/features/identity/recent_authentication/data/recent_authentication_gateways.dart';
import 'package:family_mobile/features/identity/security_alert/application/security_alert_controller.dart';
import 'package:family_mobile/features/identity/security_alert/data/security_alert_gateways.dart';
import 'package:family_mobile/features/identity/shared_device_mode/application/shared_device_mode_controller.dart';
import 'package:family_mobile/features/identity/shared_device_mode/data/shared_device_mode_gateways.dart';
import 'package:family_mobile/features/identity/shared_device_mode/domain/shared_device_mode.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final EphemeralApBearerTokenProvider _identitySessionStore =
    EphemeralApBearerTokenProvider();

bool usesSyntheticMobileProviders(ApFlavor flavor) => flavor == ApFlavor.dev;

Future<void> runFamilyMobile(
  ApFlavor flavor, {
  ApRuntimeConfigLoader? runtimeConfigLoader,
}) async {
  await runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      final ApErrorReporter reporter = kDebugMode
          ? const ConsoleErrorReporter()
          : const NoOpErrorReporter();
      ApUncaughtErrorHandler(reporter).install();
      final ApRuntimeConfigLoader configLoader =
          runtimeConfigLoader ?? ApCompileTimeConfigLoader(flavor);
      final bool usesSyntheticProviders = usesSyntheticMobileProviders(flavor);
      final AppBootstrapCoordinator coordinator = AppBootstrapCoordinator(
        configLoader: configLoader,
        services: const FoundationBootstrapServices(),
      );
      runApp(
        ProviderScope(
          overrides: [
            appBootstrapCoordinatorProvider.overrideWithValue(coordinator),
            bootstrapFailureReporterProvider.overrideWithValue(reporter),
            householdRuntimeConfigLoaderProvider.overrideWithValue(
              configLoader,
            ),
            householdBearerTokenProvider.overrideWithValue(
              _identitySessionStore,
            ),
            parentHomeGatewayProvider.overrideWithValue(
              usesSyntheticProviders
                  ? const SyntheticParentHomeGateway()
                  : RuntimeConfiguredParentHomeGateway(
                      configLoader: configLoader,
                      tokenProvider: _identitySessionStore,
                    ),
            ),
            adultAuthChallengeGatewayProvider.overrideWithValue(
              usesSyntheticProviders
                  ? const SyntheticAdultAuthChallengeGateway()
                  : RuntimeConfiguredAdultAuthChallengeGateway(
                      configLoader: configLoader,
                    ),
            ),
            passkeyCredentialGatewayProvider.overrideWithValue(
              usesSyntheticProviders
                  ? const SyntheticPasskeyCredentialGateway()
                  : const UnavailablePasskeyCredentialGateway(),
            ),
            adultAuthVerificationGatewayProvider.overrideWithValue(
              usesSyntheticProviders
                  ? const SyntheticAdultAuthVerificationGateway()
                  : const UnavailableAdultAuthVerificationGateway(),
            ),
            emailOtpVerificationGatewayProvider.overrideWithValue(
              usesSyntheticProviders
                  ? const SyntheticEmailOtpVerificationGateway()
                  : RuntimeConfiguredEmailOtpVerificationGateway(
                      configLoader: configLoader,
                      sessionStore: _identitySessionStore,
                    ),
            ),
            accountRecoveryCompletionGatewayProvider.overrideWithValue(
              usesSyntheticProviders
                  ? const SyntheticAccountRecoveryCompletionGateway()
                  : RuntimeConfiguredAccountRecoveryCompletionGateway(
                      configLoader: configLoader,
                      sessionStore: _identitySessionStore,
                    ),
            ),
            recentAuthenticationIntentGatewayProvider.overrideWithValue(
              usesSyntheticProviders
                  ? const SyntheticRecentAuthenticationIntentGateway()
                  : RuntimeConfiguredRecentAuthenticationIntentGateway(
                      configLoader: configLoader,
                      tokenProvider: _identitySessionStore,
                    ),
            ),
            if (usesSyntheticProviders)
              householdCreationGatewayProvider.overrideWithValue(
                const SyntheticHouseholdCreationGateway(),
              ),
            if (usesSyntheticProviders)
              familyInvitationGatewayProvider.overrideWithValue(
                const SyntheticFamilyInvitationGateway(),
              ),
            if (usesSyntheticProviders)
              familyMemberDirectoryGatewayProvider.overrideWithValue(
                const SyntheticFamilyMemberDirectoryGateway(),
              ),
            if (usesSyntheticProviders)
              inviteResponseGatewayProvider.overrideWithValue(
                const SyntheticInviteResponseGateway(),
              ),
            if (usesSyntheticProviders)
              familyMemberDetailGatewayProvider.overrideWithValue(
                const SyntheticFamilyMemberDetailGateway(),
              ),
            if (usesSyntheticProviders)
              caregiverChildAccessGatewayProvider.overrideWithValue(
                const SyntheticCaregiverChildAccessGateway(),
              ),
            if (usesSyntheticProviders)
              childProfileCreationGatewayProvider.overrideWithValue(
                const SyntheticChildProfileCreationGateway(),
              ),
            if (usesSyntheticProviders)
              childProfileManagementGatewayProvider.overrideWithValue(
                const SyntheticChildProfileManagementGateway(),
              ),
            if (usesSyntheticProviders)
              deviceListGatewayProvider.overrideWithValue(
                const SyntheticDeviceListGateway(),
              ),
            if (usesSyntheticProviders)
              deviceAccessDetailGatewayProvider.overrideWithValue(
                const SyntheticDeviceAccessDetailGateway(),
              ),
            if (usesSyntheticProviders)
              authenticationMethodsGatewayProvider.overrideWithValue(
                const SyntheticAuthenticationMethodsGateway(),
              ),
            if (usesSyntheticProviders)
              securityAlertGatewayProvider.overrideWithValue(
                const SyntheticSecurityAlertGateway(),
              ),
            if (!usesSyntheticProviders)
              securityAlertGatewayProvider.overrideWithValue(
                RuntimeConfiguredSecurityAlertGateway(
                  configLoader: configLoader,
                  tokenProvider: _identitySessionStore,
                ),
              ),
            if (usesSyntheticProviders)
              appSettingsGatewayProvider.overrideWithValue(
                SyntheticAppSettingsGateway(),
              ),
            if (!usesSyntheticProviders)
              appSettingsGatewayProvider.overrideWithValue(
                RuntimeConfiguredAppSettingsGateway(
                  configLoader: configLoader,
                  tokenProvider: _identitySessionStore,
                ),
              ),
            if (usesSyntheticProviders)
              deviceNotificationPermissionGatewayProvider.overrideWithValue(
                const SyntheticDeviceNotificationPermissionGateway(),
              ),
            if (usesSyntheticProviders)
              sharedDeviceModeGatewayProvider.overrideWithValue(
                SyntheticSharedDeviceModeGateway(
                  initialSnapshot: syntheticSharedDeviceModeSnapshot,
                ),
              ),
          ],
          child: const FamilyMobileApp(),
        ),
      );
    },
    (Object error, StackTrace stack) async {
      final ApErrorReporter reporter = kDebugMode
          ? const ConsoleErrorReporter()
          : const NoOpErrorReporter();
      await reporter.report(error, stack);
    },
  );
}
