import 'dart:async';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/identity/shared_device_mode/application/shared_device_mode_controller.dart';
import 'package:family_mobile/features/identity/shared_device_mode/domain/shared_device_mode.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class SharedDeviceModeScreen extends ConsumerStatefulWidget {
  const SharedDeviceModeScreen({
    required this.routeContext,
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    required this.onRecentAuthentication,
    required this.onCompleted,
    super.key,
  });

  final SharedDeviceModeContext routeContext;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onSignIn;
  final VoidCallback? onRecentAuthentication;
  final ValueChanged<SharedDeviceModeReceipt?>? onCompleted;

  @override
  ConsumerState<SharedDeviceModeScreen> createState() =>
      _SharedDeviceModeScreenState();
}

final class _SharedDeviceModeScreenState
    extends ConsumerState<SharedDeviceModeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
  }

  @override
  void didUpdateWidget(SharedDeviceModeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.routeContext.familyId != widget.routeContext.familyId ||
        oldWidget.routeContext.deviceId != widget.routeContext.deviceId ||
        oldWidget.routeContext.stepUpIntentId !=
            widget.routeContext.stepUpIntentId) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
    }
  }

  void _begin() {
    if (!mounted) {
      return;
    }
    final SharedDeviceModeController controller = ref.read(
      sharedDeviceModeControllerProvider.notifier,
    );
    controller.begin(widget.routeContext);
    unawaited(controller.load());
  }

  @override
  Widget build(BuildContext context) {
    final SharedDeviceModeModel model = ref.watch(
      sharedDeviceModeControllerProvider,
    );
    final SharedDeviceModeController controller = ref.read(
      sharedDeviceModeControllerProvider.notifier,
    );
    return SharedDeviceModeView(
      model: model,
      onBack: widget.onBack,
      onHelp: widget.onHelp,
      onSignIn: widget.onSignIn,
      onRecentAuthentication: widget.onRecentAuthentication,
      onRetry: () => unawaited(controller.retry()),
      onReviewEnable: controller.reviewEnable,
      onEnterParent: () => unawaited(controller.enterParentMode()),
      onExitParent: () => unawaited(controller.safeExitParentMode()),
      onReviewDisable: () {
        final bool ready = controller.reviewDisable();
        if (!ready) {
          widget.onRecentAuthentication?.call();
        }
      },
      onCancelReview: controller.cancelReview,
      onConfirm: () => unawaited(controller.confirm()),
      onCompleted: () => widget.onCompleted?.call(model.receipt),
    );
  }
}

enum SharedDeviceModeVisualState {
  defaultView,
  loading,
  empty,
  success,
  recoverable,
  blocking,
  offline,
  permissionRequired,
  permissionDenied,
  sessionExpired,
  readOnly,
  confirmation,
  reducedMotion,
  largeText,
}

final class SharedDeviceModeView extends StatelessWidget {
  const SharedDeviceModeView({
    required this.model,
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    required this.onRecentAuthentication,
    required this.onRetry,
    required this.onReviewEnable,
    required this.onEnterParent,
    required this.onExitParent,
    required this.onReviewDisable,
    required this.onCancelReview,
    required this.onConfirm,
    required this.onCompleted,
    this.forcedVisualState,
    super.key,
  });

  final SharedDeviceModeModel model;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onSignIn;
  final VoidCallback? onRecentAuthentication;
  final VoidCallback? onRetry;
  final VoidCallback? onReviewEnable;
  final VoidCallback? onEnterParent;
  final VoidCallback? onExitParent;
  final VoidCallback? onReviewDisable;
  final VoidCallback? onCancelReview;
  final VoidCallback? onConfirm;
  final VoidCallback? onCompleted;
  final SharedDeviceModeVisualState? forcedVisualState;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final SharedDeviceModeVisualState visualState =
        forcedVisualState ?? resolveSharedDeviceModeVisualState(context, model);
    return ApTrustIdentityShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ApTrustSettingsHeader(
            backSemanticLabel: copy.sharedDeviceModeBackLabel,
            logoSemanticLabel: copy.logoSemanticLabel,
            helpLabel: copy.sharedDeviceModeHelpAction,
            onBack: onBack,
            onHelp: onHelp,
          ),
          const SizedBox(height: ApSpacing.groupLarge),
          ApStateView<SharedDeviceModeSnapshot>.custom(
            state: model.screenState,
            customBuilder:
                (
                  BuildContext context,
                  ApScreenState<SharedDeviceModeSnapshot> state,
                ) => ApStateTransition(
                  duration: ApMotionTokens.component,
                  child: _SharedDeviceModeBody(
                    key: ValueKey<String>(visualState.name),
                    model: model,
                    visualState: visualState,
                    onBack: onBack,
                    onHelp: onHelp,
                    onSignIn: onSignIn,
                    onRecentAuthentication: onRecentAuthentication,
                    onRetry: onRetry,
                    onReviewEnable: onReviewEnable,
                    onEnterParent: onEnterParent,
                    onExitParent: onExitParent,
                    onReviewDisable: onReviewDisable,
                    onCancelReview: onCancelReview,
                    onConfirm: onConfirm,
                    onCompleted: onCompleted,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

final class _SharedDeviceModeBody extends StatelessWidget {
  const _SharedDeviceModeBody({
    required this.model,
    required this.visualState,
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    required this.onRecentAuthentication,
    required this.onRetry,
    required this.onReviewEnable,
    required this.onEnterParent,
    required this.onExitParent,
    required this.onReviewDisable,
    required this.onCancelReview,
    required this.onConfirm,
    required this.onCompleted,
    super.key,
  });

  final SharedDeviceModeModel model;
  final SharedDeviceModeVisualState visualState;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onSignIn;
  final VoidCallback? onRecentAuthentication;
  final VoidCallback? onRetry;
  final VoidCallback? onReviewEnable;
  final VoidCallback? onEnterParent;
  final VoidCallback? onExitParent;
  final VoidCallback? onReviewDisable;
  final VoidCallback? onCancelReview;
  final VoidCallback? onConfirm;
  final VoidCallback? onCompleted;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final _SharedDeviceModeCopy copy = _copyFor(
      localizations,
      visualState,
      model,
    );
    final bool showStatus =
        visualState == SharedDeviceModeVisualState.defaultView ||
        visualState == SharedDeviceModeVisualState.empty ||
        visualState == SharedDeviceModeVisualState.readOnly ||
        visualState == SharedDeviceModeVisualState.reducedMotion ||
        visualState == SharedDeviceModeVisualState.largeText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _SharedDeviceModeIntro(copy: copy, visualState: visualState),
        const SizedBox(height: ApSpacing.groupLarge),
        if (showStatus)
          _SharedDeviceModeStatusCard(
            snapshot: model.lastKnown,
            empty: visualState == SharedDeviceModeVisualState.empty,
          )
        else
          _SharedDeviceModeStateCard(visualState: visualState, copy: copy),
        const SizedBox(height: ApSpacing.groupLarge),
        _SharedDeviceModeNotice(
          message: _noticeFor(localizations, visualState, model),
          success: visualState == SharedDeviceModeVisualState.success,
        ),
        const SizedBox(height: ApSpacing.groupLarge),
        _SharedDeviceModeActions(
          model: model,
          visualState: visualState,
          onBack: onBack,
          onHelp: onHelp,
          onSignIn: onSignIn,
          onRecentAuthentication: onRecentAuthentication,
          onRetry: onRetry,
          onReviewEnable: onReviewEnable,
          onEnterParent: onEnterParent,
          onExitParent: onExitParent,
          onReviewDisable: onReviewDisable,
          onCancelReview: onCancelReview,
          onConfirm: onConfirm,
          onCompleted: onCompleted,
        ),
        const SizedBox(height: ApSpacing.groupSmall),
        Text(
          localizations.sharedDeviceModeFooter,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
        ),
      ],
    );
  }
}

final class _SharedDeviceModeIntro extends StatelessWidget {
  const _SharedDeviceModeIntro({required this.copy, required this.visualState});

  final _SharedDeviceModeCopy copy;
  final SharedDeviceModeVisualState visualState;

  @override
  Widget build(BuildContext context) {
    final IconData icon = switch (visualState) {
      SharedDeviceModeVisualState.loading => Icons.hourglass_top_rounded,
      SharedDeviceModeVisualState.success => Icons.check_circle_outline_rounded,
      SharedDeviceModeVisualState.offline => Icons.cloud_off_rounded,
      SharedDeviceModeVisualState.permissionRequired =>
        Icons.verified_user_outlined,
      SharedDeviceModeVisualState.permissionDenied ||
      SharedDeviceModeVisualState.sessionExpired ||
      SharedDeviceModeVisualState.blocking => Icons.lock_outline_rounded,
      SharedDeviceModeVisualState.empty => Icons.devices_other_rounded,
      SharedDeviceModeVisualState.recoverable => Icons.refresh_rounded,
      SharedDeviceModeVisualState.confirmation => Icons.fact_check_outlined,
      SharedDeviceModeVisualState.defaultView ||
      SharedDeviceModeVisualState.readOnly ||
      SharedDeviceModeVisualState.reducedMotion ||
      SharedDeviceModeVisualState.largeText => Icons.family_restroom_rounded,
    };
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: ApLayoutTokens.readableMaxWidth,
        ),
        child: Column(
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: ApColorTokens.teal.withValues(alpha: 0.08),
                shape: BoxShape.circle,
                border: Border.all(
                  color: ApColorTokens.teal.withValues(alpha: 0.22),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(ApSpacing.cardLarge),
                child: Icon(
                  icon,
                  size: ApComponentTokens.stateIconSize,
                  color: ApColorTokens.navy,
                ),
              ),
            ),
            const SizedBox(height: ApSpacing.groupSmall),
            Text(
              copy.overline,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: ApColorTokens.teal,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: ApSpacing.ctaGap),
            Semantics(
              header: true,
              child: Text(
                copy.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: ApColorTokens.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: ApSpacing.ctaGap),
            Text(
              copy.message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: ApColorTokens.softInk),
            ),
          ],
        ),
      ),
    );
  }
}

final class _SharedDeviceModeStatusCard extends StatelessWidget {
  const _SharedDeviceModeStatusCard({
    required this.snapshot,
    required this.empty,
  });

  final SharedDeviceModeSnapshot? snapshot;
  final bool empty;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final String status = empty
        ? copy.sharedDeviceModeStatusNotEnabled
        : switch (snapshot?.state) {
            SharedDeviceModeState.adultReady =>
              copy.sharedDeviceModeStatusAdultReady,
            SharedDeviceModeState.parentMode =>
              copy.sharedDeviceModeStatusParentMode,
            SharedDeviceModeState.disabled =>
              copy.sharedDeviceModeStatusDisabled,
            SharedDeviceModeState.revoked => copy.sharedDeviceModeStatusRevoked,
            null => copy.sharedDeviceModeStatusNotEnabled,
          };
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: ApLayoutTokens.readableMaxWidth,
        ),
        child: ApCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                copy.sharedDeviceModeStatusSectionTitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: ApColorTokens.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: ApSpacing.cardSmall),
              _StatusLine(
                icon: Icons.shield_outlined,
                title: copy.sharedDeviceModeStatusLabel,
                message: status,
                accent: true,
              ),
              const SizedBox(height: ApSpacing.cardSmall),
              _StatusLine(
                icon: Icons.person_outline_rounded,
                title: copy.sharedDeviceModeSeparateAccountsTitle,
                message: copy.sharedDeviceModeSeparateAccountsMessage,
              ),
              const SizedBox(height: ApSpacing.cardSmall),
              _StatusLine(
                icon: Icons.timer_outlined,
                title: copy.sharedDeviceModeAutoLockTitle,
                message: copy.sharedDeviceModeAutoLockMessage,
              ),
              const SizedBox(height: ApSpacing.cardSmall),
              _StatusLine(
                icon: Icons.wifi_rounded,
                title: copy.sharedDeviceModeOnlineOnlyTitle,
                message: copy.sharedDeviceModeOnlineOnlyMessage,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.icon,
    required this.title,
    required this.message,
    this.accent = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool accent;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Icon(
        icon,
        size: 24,
        color: accent ? ApColorTokens.teal : ApColorTokens.navy,
      ),
      const SizedBox(width: ApSpacing.cardSmall),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: ApColorTokens.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: ApColorTokens.softInk),
            ),
          ],
        ),
      ),
    ],
  );
}

final class _SharedDeviceModeStateCard extends StatelessWidget {
  const _SharedDeviceModeStateCard({
    required this.visualState,
    required this.copy,
  });

  final SharedDeviceModeVisualState visualState;
  final _SharedDeviceModeCopy copy;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: ApLayoutTokens.readableMaxWidth,
      ),
      child: ApCard(
        child: Semantics(
          container: true,
          liveRegion:
              visualState == SharedDeviceModeVisualState.success ||
              visualState == SharedDeviceModeVisualState.recoverable ||
              visualState == SharedDeviceModeVisualState.permissionDenied,
          child: Column(
            children: <Widget>[
              Icon(
                visualState == SharedDeviceModeVisualState.success
                    ? Icons.check_circle_outline_rounded
                    : Icons.shield_outlined,
                size: ApComponentTokens.stateIconSize,
                color: visualState == SharedDeviceModeVisualState.success
                    ? ApColorTokens.teal
                    : ApColorTokens.navy,
              ),
              const SizedBox(height: ApSpacing.cardSmall),
              Text(
                copy.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: ApColorTokens.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: ApSpacing.ctaGap),
              Text(
                copy.message,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: ApColorTokens.softInk),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

final class _SharedDeviceModeNotice extends StatelessWidget {
  const _SharedDeviceModeNotice({required this.message, required this.success});

  final String message;
  final bool success;

  @override
  Widget build(BuildContext context) {
    final Color color = success ? ApColorTokens.teal : ApColorTokens.blue;
    return Semantics(
      container: true,
      liveRegion: true,
      label: message,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(ApRadius.input),
            border: Border.all(color: color.withValues(alpha: 0.24)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(ApSpacing.cardSmall),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  success
                      ? Icons.check_circle_outline_rounded
                      : Icons.info_outline_rounded,
                  color: color,
                ),
                const SizedBox(width: ApSpacing.ctaGap),
                Expanded(
                  child: Text(
                    message,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: ApColorTokens.softInk,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _SharedDeviceModeActions extends StatelessWidget {
  const _SharedDeviceModeActions({
    required this.model,
    required this.visualState,
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    required this.onRecentAuthentication,
    required this.onRetry,
    required this.onReviewEnable,
    required this.onEnterParent,
    required this.onExitParent,
    required this.onReviewDisable,
    required this.onCancelReview,
    required this.onConfirm,
    required this.onCompleted,
  });

  final SharedDeviceModeModel model;
  final SharedDeviceModeVisualState visualState;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onSignIn;
  final VoidCallback? onRecentAuthentication;
  final VoidCallback? onRetry;
  final VoidCallback? onReviewEnable;
  final VoidCallback? onEnterParent;
  final VoidCallback? onExitParent;
  final VoidCallback? onReviewDisable;
  final VoidCallback? onCancelReview;
  final VoidCallback? onConfirm;
  final VoidCallback? onCompleted;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final SharedDeviceModeSnapshot? snapshot = model.lastKnown;
    final Widget? primary = switch (visualState) {
      SharedDeviceModeVisualState.empty => ApPrimaryButton(
        label: copy.sharedDeviceModeEnableAction,
        onPressed: onReviewEnable,
      ),
      SharedDeviceModeVisualState.defaultView ||
      SharedDeviceModeVisualState.reducedMotion ||
      SharedDeviceModeVisualState.largeText
          when snapshot?.state == SharedDeviceModeState.adultReady &&
              snapshot?.canUse == true =>
        ApPrimaryButton(
          label: copy.sharedDeviceModeEnterParentAction,
          onPressed: onEnterParent,
        ),
      SharedDeviceModeVisualState.defaultView ||
      SharedDeviceModeVisualState.reducedMotion ||
      SharedDeviceModeVisualState.largeText
          when snapshot?.state == SharedDeviceModeState.parentMode =>
        ApPrimaryButton(
          label: copy.sharedDeviceModeExitParentAction,
          onPressed: onExitParent,
        ),
      SharedDeviceModeVisualState.loading => ApPrimaryButton(
        label: copy.sharedDeviceModeLoadingAction,
        onPressed: null,
        loading: true,
        loadingSemanticLabel: copy.sharedDeviceModeLoadingAction,
      ),
      SharedDeviceModeVisualState.success => ApPrimaryButton(
        label: copy.sharedDeviceModeDoneAction,
        onPressed: onCompleted,
      ),
      SharedDeviceModeVisualState.recoverable ||
      SharedDeviceModeVisualState.offline => ApPrimaryButton(
        label: copy.sharedDeviceModeRetryAction,
        onPressed: onRetry,
      ),
      SharedDeviceModeVisualState.permissionRequired => ApPrimaryButton(
        label: copy.sharedDeviceModeAuthenticateAction,
        onPressed: onRecentAuthentication,
      ),
      SharedDeviceModeVisualState.sessionExpired => ApPrimaryButton(
        label: copy.sharedDeviceModeSignInAction,
        onPressed: onSignIn,
      ),
      SharedDeviceModeVisualState.confirmation => ApPrimaryButton(
        label: model.pendingTransition == SharedDeviceModeTransition.disable
            ? copy.sharedDeviceModeConfirmDisableAction
            : copy.sharedDeviceModeConfirmEnableAction,
        onPressed: onConfirm,
        loading: model.operation == SharedDeviceModeOperation.command,
        loadingSemanticLabel: copy.sharedDeviceModeWorkingLabel,
      ),
      SharedDeviceModeVisualState.blocking ||
      SharedDeviceModeVisualState.permissionDenied ||
      SharedDeviceModeVisualState.readOnly => ApPrimaryButton(
        label: copy.sharedDeviceModeBackAction,
        onPressed: onBack,
      ),
      SharedDeviceModeVisualState.defaultView ||
      SharedDeviceModeVisualState.reducedMotion ||
      SharedDeviceModeVisualState.largeText => null,
    };
    final bool canDisable =
        (visualState == SharedDeviceModeVisualState.defaultView ||
            visualState == SharedDeviceModeVisualState.reducedMotion ||
            visualState == SharedDeviceModeVisualState.largeText) &&
        snapshot?.canConfigure == true &&
        snapshot?.state != SharedDeviceModeState.disabled &&
        snapshot?.state != SharedDeviceModeState.revoked;
    final String secondaryLabel = canDisable
        ? copy.sharedDeviceModeDisableAction
        : visualState == SharedDeviceModeVisualState.confirmation ||
              visualState == SharedDeviceModeVisualState.permissionRequired
        ? copy.sharedDeviceModeKeepAction
        : visualState == SharedDeviceModeVisualState.blocking ||
              visualState == SharedDeviceModeVisualState.permissionDenied ||
              visualState == SharedDeviceModeVisualState.readOnly
        ? copy.sharedDeviceModeHelpAction
        : copy.sharedDeviceModeBackAction;
    final VoidCallback? secondaryAction = canDisable
        ? onReviewDisable
        : visualState == SharedDeviceModeVisualState.confirmation ||
              visualState == SharedDeviceModeVisualState.permissionRequired
        ? onCancelReview
        : visualState == SharedDeviceModeVisualState.blocking ||
              visualState == SharedDeviceModeVisualState.permissionDenied ||
              visualState == SharedDeviceModeVisualState.readOnly
        ? onHelp
        : onBack;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool row =
            primary != null &&
            constraints.maxWidth >= ApBreakpoints.compact &&
            MediaQuery.textScalerOf(context).scale(1) < 1.7;
        if (row) {
          return Row(
            children: <Widget>[
              Expanded(
                child: ApSecondaryButton(
                  label: secondaryLabel,
                  onPressed: secondaryAction,
                ),
              ),
              const SizedBox(width: ApSpacing.cardSmall),
              Expanded(child: primary),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (primary != null) primary,
            if (primary != null) const SizedBox(height: ApSpacing.cardSmall),
            ApSecondaryButton(
              label: secondaryLabel,
              onPressed: secondaryAction,
            ),
          ],
        );
      },
    );
  }
}

SharedDeviceModeVisualState resolveSharedDeviceModeVisualState(
  BuildContext context,
  SharedDeviceModeModel model,
) {
  if (model.step == SharedDeviceModeStep.success) {
    return SharedDeviceModeVisualState.success;
  }
  if (model.step == SharedDeviceModeStep.confirmation) {
    return SharedDeviceModeVisualState.confirmation;
  }
  final SharedDeviceModeVisualState visualState = switch (model.screenState) {
    ApScreenLoading<SharedDeviceModeSnapshot>() =>
      SharedDeviceModeVisualState.loading,
    ApScreenEmpty<SharedDeviceModeSnapshot>() =>
      SharedDeviceModeVisualState.empty,
    ApScreenRecoverableError<SharedDeviceModeSnapshot>() =>
      SharedDeviceModeVisualState.recoverable,
    ApScreenBlockingError<SharedDeviceModeSnapshot>() =>
      SharedDeviceModeVisualState.blocking,
    ApScreenOfflineWithCache<SharedDeviceModeSnapshot>() ||
    ApScreenOfflineWithoutCache<SharedDeviceModeSnapshot>() =>
      SharedDeviceModeVisualState.offline,
    ApScreenPermissionRequired<SharedDeviceModeSnapshot>() =>
      SharedDeviceModeVisualState.permissionRequired,
    ApScreenPermissionDenied<SharedDeviceModeSnapshot>() =>
      SharedDeviceModeVisualState.permissionDenied,
    ApScreenSessionExpired<SharedDeviceModeSnapshot>() =>
      SharedDeviceModeVisualState.sessionExpired,
    ApScreenReadOnly<SharedDeviceModeSnapshot>() =>
      SharedDeviceModeVisualState.readOnly,
    ApScreenInitial<SharedDeviceModeSnapshot>() ||
    ApScreenContent<SharedDeviceModeSnapshot>() =>
      SharedDeviceModeVisualState.defaultView,
  };
  if (visualState != SharedDeviceModeVisualState.defaultView) {
    return visualState;
  }
  if (MediaQuery.textScalerOf(context).scale(1) >= 1.7) {
    return SharedDeviceModeVisualState.largeText;
  }
  if (MediaQuery.disableAnimationsOf(context)) {
    return SharedDeviceModeVisualState.reducedMotion;
  }
  return visualState;
}

final class _SharedDeviceModeCopy {
  const _SharedDeviceModeCopy({
    required this.overline,
    required this.title,
    required this.message,
  });

  final String overline;
  final String title;
  final String message;
}

_SharedDeviceModeCopy _copyFor(
  AppLocalizations copy,
  SharedDeviceModeVisualState state,
  SharedDeviceModeModel model,
) => switch (state) {
  SharedDeviceModeVisualState.loading => _SharedDeviceModeCopy(
    overline: copy.sharedDeviceModeLoadingOverline,
    title: copy.sharedDeviceModeLoadingTitle,
    message: copy.sharedDeviceModeLoadingMessage,
  ),
  SharedDeviceModeVisualState.empty => _SharedDeviceModeCopy(
    overline: copy.sharedDeviceModeEmptyOverline,
    title: copy.sharedDeviceModeEmptyTitle,
    message: copy.sharedDeviceModeEmptyMessage,
  ),
  SharedDeviceModeVisualState.success => _SharedDeviceModeCopy(
    overline: copy.sharedDeviceModeSuccessOverline,
    title: copy.sharedDeviceModeSuccessTitle,
    message: copy.sharedDeviceModeSuccessMessage,
  ),
  SharedDeviceModeVisualState.recoverable => _SharedDeviceModeCopy(
    overline: copy.sharedDeviceModeRecoverableOverline,
    title: copy.sharedDeviceModeRecoverableTitle,
    message: copy.sharedDeviceModeRecoverableMessage,
  ),
  SharedDeviceModeVisualState.blocking => _SharedDeviceModeCopy(
    overline: copy.sharedDeviceModeBlockingOverline,
    title: copy.sharedDeviceModeBlockingTitle,
    message: copy.sharedDeviceModeBlockingMessage,
  ),
  SharedDeviceModeVisualState.offline => _SharedDeviceModeCopy(
    overline: copy.sharedDeviceModeOfflineOverline,
    title: copy.sharedDeviceModeOfflineTitle,
    message: copy.sharedDeviceModeOfflineMessage,
  ),
  SharedDeviceModeVisualState.permissionRequired => _SharedDeviceModeCopy(
    overline: copy.sharedDeviceModePermissionOverline,
    title: copy.sharedDeviceModePermissionTitle,
    message: copy.sharedDeviceModePermissionMessage,
  ),
  SharedDeviceModeVisualState.permissionDenied => _SharedDeviceModeCopy(
    overline: copy.sharedDeviceModeDeniedOverline,
    title: copy.sharedDeviceModeDeniedTitle,
    message: copy.sharedDeviceModeDeniedMessage,
  ),
  SharedDeviceModeVisualState.sessionExpired => _SharedDeviceModeCopy(
    overline: copy.sharedDeviceModeExpiredOverline,
    title: copy.sharedDeviceModeExpiredTitle,
    message: copy.sharedDeviceModeExpiredMessage,
  ),
  SharedDeviceModeVisualState.readOnly => _SharedDeviceModeCopy(
    overline: copy.sharedDeviceModeReadOnlyOverline,
    title: copy.sharedDeviceModeReadOnlyTitle,
    message: copy.sharedDeviceModeReadOnlyMessage,
  ),
  SharedDeviceModeVisualState.confirmation => _SharedDeviceModeCopy(
    overline: copy.sharedDeviceModeConfirmationOverline,
    title: model.pendingTransition == SharedDeviceModeTransition.disable
        ? copy.sharedDeviceModeDisableConfirmationTitle
        : copy.sharedDeviceModeEnableConfirmationTitle,
    message: model.pendingTransition == SharedDeviceModeTransition.disable
        ? copy.sharedDeviceModeDisableConfirmationMessage
        : copy.sharedDeviceModeEnableConfirmationMessage,
  ),
  SharedDeviceModeVisualState.reducedMotion => _SharedDeviceModeCopy(
    overline: copy.sharedDeviceModeDefaultOverline,
    title: copy.sharedDeviceModeDefaultTitle,
    message: copy.sharedDeviceModeReducedMotionMessage,
  ),
  SharedDeviceModeVisualState.largeText => _SharedDeviceModeCopy(
    overline: copy.sharedDeviceModeDefaultOverline,
    title: copy.sharedDeviceModeDefaultTitle,
    message: copy.sharedDeviceModeLargeTextMessage,
  ),
  SharedDeviceModeVisualState.defaultView => _SharedDeviceModeCopy(
    overline: copy.sharedDeviceModeDefaultOverline,
    title: copy.sharedDeviceModeDefaultTitle,
    message: copy.sharedDeviceModeDefaultMessage,
  ),
};

String _noticeFor(
  AppLocalizations copy,
  SharedDeviceModeVisualState state,
  SharedDeviceModeModel model,
) {
  if (model.lastKnown?.localSafeExitOnly == true) {
    return copy.sharedDeviceModeLocalExitNotice;
  }
  return switch (state) {
    SharedDeviceModeVisualState.success => copy.sharedDeviceModeSuccessNotice,
    SharedDeviceModeVisualState.offline => copy.sharedDeviceModeOfflineNotice,
    SharedDeviceModeVisualState.blocking ||
    SharedDeviceModeVisualState.permissionRequired ||
    SharedDeviceModeVisualState.permissionDenied ||
    SharedDeviceModeVisualState.sessionExpired ||
    SharedDeviceModeVisualState.readOnly ||
    SharedDeviceModeVisualState.confirmation =>
      copy.sharedDeviceModeProtectedNotice,
    SharedDeviceModeVisualState.defaultView ||
    SharedDeviceModeVisualState.loading ||
    SharedDeviceModeVisualState.empty ||
    SharedDeviceModeVisualState.recoverable ||
    SharedDeviceModeVisualState.reducedMotion ||
    SharedDeviceModeVisualState.largeText =>
      copy.sharedDeviceModeNoChangeNotice,
  };
}

SharedDeviceModeModel sharedDeviceModePresentationModel(
  SharedDeviceModeVisualState visualState,
) {
  final SharedDeviceModeSnapshot snapshot =
      visualState == SharedDeviceModeVisualState.readOnly
      ? syntheticSharedDeviceModeSnapshot.copyWith(
          access: SharedDeviceModeAccess.readOnly,
        )
      : syntheticSharedDeviceModeSnapshot;
  final ApScreenState<SharedDeviceModeSnapshot>
  screenState = switch (visualState) {
    SharedDeviceModeVisualState.loading =>
      const ApScreenLoading<SharedDeviceModeSnapshot>(),
    SharedDeviceModeVisualState.empty =>
      const ApScreenEmpty<SharedDeviceModeSnapshot>(),
    SharedDeviceModeVisualState.recoverable =>
      const ApScreenRecoverableError<SharedDeviceModeSnapshot>(
        ApFailure(code: ApErrorCode.timeout, message: 'synthetic-recoverable'),
      ),
    SharedDeviceModeVisualState.blocking =>
      const ApScreenBlockingError<SharedDeviceModeSnapshot>(
        ApFailure(code: ApErrorCode.unavailable, message: 'synthetic-blocking'),
      ),
    SharedDeviceModeVisualState.offline =>
      ApScreenOfflineWithCache<SharedDeviceModeSnapshot>(snapshot),
    SharedDeviceModeVisualState.permissionRequired =>
      const ApScreenPermissionRequired<SharedDeviceModeSnapshot>(),
    SharedDeviceModeVisualState.permissionDenied =>
      const ApScreenPermissionDenied<SharedDeviceModeSnapshot>(),
    SharedDeviceModeVisualState.sessionExpired =>
      const ApScreenSessionExpired<SharedDeviceModeSnapshot>(),
    SharedDeviceModeVisualState.readOnly =>
      ApScreenReadOnly<SharedDeviceModeSnapshot>(snapshot),
    SharedDeviceModeVisualState.defaultView ||
    SharedDeviceModeVisualState.success ||
    SharedDeviceModeVisualState.confirmation ||
    SharedDeviceModeVisualState.reducedMotion ||
    SharedDeviceModeVisualState.largeText =>
      ApScreenContent<SharedDeviceModeSnapshot>(snapshot),
  };
  return SharedDeviceModeModel(
    context: syntheticSharedDeviceModeContext,
    screenState: screenState,
    lastKnown: visualState == SharedDeviceModeVisualState.empty
        ? null
        : snapshot,
    step: visualState == SharedDeviceModeVisualState.success
        ? SharedDeviceModeStep.success
        : visualState == SharedDeviceModeVisualState.confirmation
        ? SharedDeviceModeStep.confirmation
        : SharedDeviceModeStep.overview,
    operation: SharedDeviceModeOperation.none,
    pendingTransition: visualState == SharedDeviceModeVisualState.confirmation
        ? SharedDeviceModeTransition.disable
        : null,
    receipt: visualState == SharedDeviceModeVisualState.success
        ? SharedDeviceModeReceipt(
            transition: SharedDeviceModeTransition.enterParent,
            snapshot: snapshot.copyWith(
              state: SharedDeviceModeState.parentMode,
              parentModeExpiresAtUtc: DateTime.utc(2026, 7, 29, 10, 5),
              version: snapshot.version + 1,
            ),
          )
        : null,
  );
}
