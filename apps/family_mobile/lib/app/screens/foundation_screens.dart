import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/app/navigation/family_router.dart';
import 'package:family_mobile/app/play/foundation_play_controller.dart';
import 'package:family_mobile/features/identity/recent_authentication/domain/recent_authentication.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

ApStateCopy _stateCopy(AppLocalizations copy) => ApStateCopy(
  loading: copy.loadingLabel,
  emptyTitle: copy.emptyTitle,
  emptyMessage: copy.emptyMessage,
  offlineWithCache: copy.offlineWithCacheMessage,
  offlineWithoutCacheTitle: copy.offlineWithoutCacheTitle,
  offlineWithoutCacheMessage: copy.offlineWithoutCacheMessage,
  recoverableErrorTitle: copy.recoverableErrorTitle,
  recoverableErrorMessage: copy.recoverableErrorMessage,
  blockingErrorTitle: copy.blockingErrorTitle,
  blockingErrorMessage: copy.blockingErrorMessage,
  permissionRequiredTitle: copy.permissionRequiredTitle,
  permissionRequiredMessage: copy.permissionRequiredMessage,
  permissionDeniedTitle: copy.permissionDeniedTitle,
  permissionDeniedMessage: copy.permissionDeniedMessage,
  sessionExpiredTitle: copy.signedOutTitle,
  sessionExpiredMessage: copy.signedOutMessage,
  readOnlyTitle: copy.readOnlyTitle,
  readOnlyMessage: copy.readOnlyMessage,
  retryAction: copy.retryAction,
  permissionAction: copy.allowAction,
  signInAction: copy.signInAgainAction,
);

final class FoundationHome extends StatelessWidget {
  const FoundationHome({required this.showDevelopmentLinks, super.key});

  final bool showDevelopmentLinks;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    return ApOnboardingShell(
      title: copy.homeTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ApTrustNotice(
            message: copy.homeNotice,
            semanticLabel: copy.trustNoticeLabel,
          ),
          const SizedBox(height: ApSpacing.groupSmall),
          ApPrimaryButton(
            label: copy.parentAreaAction,
            onPressed: () => context.goNamed(ApRouteNames.parent),
          ),
          const SizedBox(height: ApSpacing.ctaGap),
          ApSecondaryButton(
            label: copy.playAreaAction,
            onPressed: () => context.goNamed(ApRouteNames.play),
          ),
          if (showDevelopmentLinks) ...<Widget>[
            const SizedBox(height: ApSpacing.groupSmall),
            const ApDivider(),
            ApSecondaryButton(
              label: copy.componentsAction,
              onPressed: () => context.goNamed(ApRouteNames.components),
            ),
            const SizedBox(height: ApSpacing.ctaGap),
            ApSecondaryButton(
              label: copy.statesAction,
              onPressed: () => context.goNamed(ApRouteNames.states),
            ),
            const SizedBox(height: ApSpacing.ctaGap),
            ApSecondaryButton(
              label: copy.typographyAction,
              onPressed: () => context.goNamed(ApRouteNames.typography),
            ),
            const SizedBox(height: ApSpacing.ctaGap),
            ApSecondaryButton(
              label: copy.motionAction,
              onPressed: () => context.goNamed(ApRouteNames.motion),
            ),
          ],
        ],
      ),
    );
  }
}

final class ParentFoundationScreen extends StatelessWidget {
  const ParentFoundationScreen({this.showDevelopmentAccess = false, super.key});

  final bool showDevelopmentAccess;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    return ApParentShell(
      title: copy.parentTitle,
      leading: ApBackButton(
        semanticLabel: copy.backAction,
        onPressed: () => context.goNamed(ApRouteNames.home),
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ApTrustNotice(
              message: copy.parentNotice,
              semanticLabel: copy.trustNoticeLabel,
            ),
            if (showDevelopmentAccess) ...<Widget>[
              const SizedBox(height: ApSpacing.groupSmall),
              ApPrimaryButton(
                label: copy.recentAuthDevelopmentAction,
                onPressed: () => context.goNamed(
                  ApRouteNames.recentAuthentication,
                  extra: const RecentAuthenticationRouteContext(
                    request: RecentAuthenticationRequest(
                      purpose: RecentAuthenticationPurpose.sessionRevoke,
                      returnIntent: 'parent/security/sessions',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: ApSpacing.ctaGap),
              ApSecondaryButton(
                label: copy.dataTransparencyDevelopmentAction,
                onPressed: () => context.goNamed(ApRouteNames.dataTransparency),
              ),
              const SizedBox(height: ApSpacing.ctaGap),
              ApSecondaryButton(
                label: copy.householdCreationDevelopmentAction,
                onPressed: () =>
                    context.goNamed(ApRouteNames.householdCreation),
              ),
              const SizedBox(height: ApSpacing.ctaGap),
              ApSecondaryButton(
                label: copy.familyMembersDevelopmentAction,
                onPressed: () =>
                    context.goNamed(ApRouteNames.familyMembersDevelopment),
              ),
              const SizedBox(height: ApSpacing.ctaGap),
              ApSecondaryButton(
                label: copy.caregiverChildAccessDevelopmentAction,
                onPressed: () => context.goNamed(
                  ApRouteNames.caregiverChildAccessDevelopment,
                ),
              ),
              const SizedBox(height: ApSpacing.ctaGap),
              ApSecondaryButton(
                label: copy.childProfileCreationDevelopmentAction,
                onPressed: () => context.goNamed(
                  ApRouteNames.childProfileCreationDevelopment,
                ),
              ),
              const SizedBox(height: ApSpacing.ctaGap),
              ApSecondaryButton(
                label: copy.childProfileManagementDevelopmentAction,
                onPressed: () => context.goNamed(
                  ApRouteNames.childProfileManagementDevelopment,
                ),
              ),
              const SizedBox(height: ApSpacing.ctaGap),
              ApSecondaryButton(
                label: copy.deviceListDevelopmentAction,
                onPressed: () =>
                    context.goNamed(ApRouteNames.deviceListDevelopment),
              ),
              const SizedBox(height: ApSpacing.ctaGap),
              ApSecondaryButton(
                label: copy.authenticationMethodsDevelopmentAction,
                onPressed: () => context.goNamed(
                  ApRouteNames.authenticationMethodsDevelopment,
                ),
              ),
              const SizedBox(height: ApSpacing.ctaGap),
              ApSecondaryButton(
                label: copy.securityAlertDevelopmentAction,
                onPressed: () =>
                    context.goNamed(ApRouteNames.securityAlertDevelopment),
              ),
              const SizedBox(height: ApSpacing.ctaGap),
              ApSecondaryButton(
                label: copy.appSettingsDevelopmentAction,
                onPressed: () =>
                    context.goNamed(ApRouteNames.appSettingsDevelopment),
              ),
              const SizedBox(height: ApSpacing.ctaGap),
              ApSecondaryButton(
                label: copy.sharedDeviceModeDevelopmentAction,
                onPressed: () =>
                    context.goNamed(ApRouteNames.sharedDeviceModeDevelopment),
              ),
              const SizedBox(height: ApSpacing.mobileMargin),
            ],
          ],
        ),
      ),
    );
  }
}

final class ChildPlayFoundationScreen extends ConsumerWidget {
  const ChildPlayFoundationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final FoundationPlayViewState playerState = ref.watch(
      foundationPlayControllerProvider,
    );
    final bool handoffRequired =
        playerState == FoundationPlayViewState.handoffRequired;
    return ApPlayShell(
      title: copy.playTitle,
      backLabel: copy.backAction,
      onBack: () => context.goNamed(ApRouteNames.home),
      body: Center(
        child: ApScreenHandoffTransition(
          duration: ApMotionTokens.component,
          child: handoffRequired
              ? ApParentGate(
                  title: copy.handoffTitle,
                  message: copy.handoffMessage,
                  actionLabel: copy.continueWithParentAction,
                  onContinue: () => context.goNamed(ApRouteNames.parentGate),
                )
              : ApPrimaryButton(
                  label: copy.startMomentAction,
                  onPressed: () => ref
                      .read(foundationPlayControllerProvider.notifier)
                      .startMoment(),
                ),
        ),
      ),
    );
  }
}

final class ParentGateFoundationScreen extends StatelessWidget {
  const ParentGateFoundationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    return ApModalShell(
      title: copy.parentGateTitle,
      closeLabel: copy.closeAction,
      onClose: () => context.goNamed(ApRouteNames.home),
      body: ApParentGate(
        title: copy.parentGateTitle,
        message: copy.parentGateMessage,
        actionLabel: copy.continueWithParentAction,
        onContinue: () => context.goNamed(ApRouteNames.parent),
      ),
    );
  }
}

final class FoundationErrorScreen extends StatelessWidget {
  const FoundationErrorScreen({this.title, this.message, super.key});

  final String? title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    return ApModalShell(
      title: title ?? copy.blockingErrorTitle,
      closeLabel: copy.closeAction,
      onClose: () => context.goNamed(ApRouteNames.home),
      body: ApBlockingErrorState(
        title: title ?? copy.blockingErrorTitle,
        message: message ?? copy.blockingErrorMessage,
        semanticLabel:
            '${title ?? copy.blockingErrorTitle}. '
            '${message ?? copy.blockingErrorMessage}',
      ),
    );
  }
}

final class ComponentGalleryScreen extends StatelessWidget {
  const ComponentGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    return ApModalShell(
      title: copy.componentGalleryTitle,
      closeLabel: copy.closeAction,
      onClose: () => context.goNamed(ApRouteNames.home),
      body: ListView(
        children: <Widget>[
          ApSurface(
            child: Wrap(
              alignment: WrapAlignment.spaceEvenly,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: ApSpacing.groupSmall,
              runSpacing: ApSpacing.groupSmall,
              children: <Widget>[
                ApLogo(
                  variant: ApLogoVariant.mark,
                  semanticLabel: copy.logoSemanticLabel,
                  height: ApComponentTokens.buttonMinHeight,
                ),
                ApLogo(
                  variant: ApLogoVariant.horizontalLockup,
                  semanticLabel: copy.logoSemanticLabel,
                  height: ApComponentTokens.buttonMinHeight,
                ),
                ApLogo(
                  variant: ApLogoVariant.verticalLockup,
                  semanticLabel: copy.logoSemanticLabel,
                  height: ApBreakpoints.compact / 2,
                ),
              ],
            ),
          ),
          const SizedBox(height: ApSpacing.groupSmall),
          ApPrimaryButton(label: copy.primaryActionSample),
          const SizedBox(height: ApSpacing.ctaGap),
          ApSecondaryButton(label: copy.secondaryActionSample),
          const SizedBox(height: ApSpacing.ctaGap),
          ApTertiaryButton(label: copy.tertiaryActionSample),
          const SizedBox(height: ApSpacing.ctaGap),
          ApDestructiveButton(label: copy.destructiveActionSample),
          const SizedBox(height: ApSpacing.groupSmall),
          ApTextField(
            label: copy.inputLabelSample,
            helperText: copy.inputHelperSample,
            errorText: copy.inputErrorSample,
          ),
          const SizedBox(height: ApSpacing.ctaGap),
          ApSearchField(
            label: copy.searchLabelSample,
            iconSemanticLabel: copy.searchIconLabel,
          ),
          const SizedBox(height: ApSpacing.groupSmall),
          ApTrustNotice(
            message: copy.trustNoticeSample,
            semanticLabel: copy.trustNoticeLabel,
          ),
        ],
      ),
    );
  }
}

final class StateGalleryScreen extends StatelessWidget {
  const StateGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final ApStateCopy stateCopy = _stateCopy(copy);
    final List<ApScreenState<String>> samples = <ApScreenState<String>>[
      const ApScreenLoading<String>(),
      const ApScreenEmpty<String>(),
      const ApScreenContent<String>('content'),
      const ApScreenOfflineWithCache<String>('cached'),
      const ApScreenOfflineWithoutCache<String>(),
      const ApScreenRecoverableError<String>(
        ApFailure(code: ApErrorCode.timeout, message: 'synthetic'),
      ),
      const ApScreenBlockingError<String>(
        ApFailure(code: ApErrorCode.unavailable, message: 'synthetic'),
      ),
      const ApScreenPermissionRequired<String>(),
      const ApScreenPermissionDenied<String>(),
      const ApScreenSessionExpired<String>(),
      const ApScreenReadOnly<String>('read-only'),
    ];
    return ApModalShell(
      title: copy.stateGalleryTitle,
      closeLabel: copy.closeAction,
      onClose: () => context.goNamed(ApRouteNames.home),
      body: ListView.separated(
        itemCount: samples.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(height: ApSpacing.groupSmall),
        itemBuilder: (BuildContext context, int index) => SizedBox(
          height: ApBreakpoints.compact,
          child: ApStateView<String>(
            state: samples[index],
            copy: stateCopy,
            contentBuilder: (BuildContext context, String value) => Center(
              child: Text(
                value == 'cached'
                    ? copy.cachedContentSample
                    : value == 'read-only'
                    ? copy.readOnlyContentSample
                    : copy.regularContentSample,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class TypographyGalleryScreen extends StatelessWidget {
  const TypographyGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    return ApModalShell(
      title: copy.typographyGalleryTitle,
      closeLabel: copy.closeAction,
      onClose: () => context.goNamed(ApRouteNames.home),
      body: ListView(
        children: <Widget>[
          Text(
            copy.vietnameseSampleTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          Text(copy.vietnameseSampleBody),
          const SizedBox(height: ApSpacing.cardSmall),
          Text(copy.pluralCards(0)),
          Text(copy.pluralCards(1)),
          Text(copy.pluralCards(12)),
        ],
      ),
    );
  }
}

final class MotionGalleryScreen extends StatelessWidget {
  const MotionGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return ApModalShell(
      title: copy.motionGalleryTitle,
      closeLabel: copy.closeAction,
      onClose: () => context.goNamed(ApRouteNames.home),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ApStatusBanner(
            message: reduced
                ? copy.motionReducedLabel
                : copy.motionStandardLabel,
            semanticLabel: reduced
                ? copy.motionReducedLabel
                : copy.motionStandardLabel,
          ),
          const SizedBox(height: ApSpacing.groupSmall),
          ApCardPortal(
            semanticLabel: copy.motionAnimatedDescription,
            animated: ApAnimatedVisibility(
              visible: true,
              duration: ApMotionTokens.cardPortal,
              child: Text(copy.motionAnimatedDescription),
            ),
            reduced: Text(copy.motionStaticDescription),
          ),
        ],
      ),
    );
  }
}
