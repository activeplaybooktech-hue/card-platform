import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/identity/recent_authentication/application/recent_authentication_controller.dart';
import 'package:family_mobile/features/identity/recent_authentication/domain/recent_authentication.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class RecentAuthenticationScreen extends ConsumerStatefulWidget {
  const RecentAuthenticationScreen({
    required this.routeContext,
    required this.onBack,
    required this.onHelp,
    required this.onSessionExpired,
    required this.onCompleted,
    super.key,
  });

  final RecentAuthenticationRouteContext routeContext;
  final VoidCallback onBack;
  final VoidCallback onHelp;
  final VoidCallback onSessionExpired;
  final ValueChanged<RecentAuthenticationReceipt> onCompleted;

  @override
  ConsumerState<RecentAuthenticationScreen> createState() =>
      _RecentAuthenticationScreenState();
}

final class _RecentAuthenticationScreenState
    extends ConsumerState<RecentAuthenticationScreen> {
  late final TextEditingController _codeController;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController();
    _scheduleEntry();
  }

  @override
  void didUpdateWidget(covariant RecentAuthenticationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.routeContext.request.purpose !=
            widget.routeContext.request.purpose ||
        oldWidget.routeContext.request.returnIntent !=
            widget.routeContext.request.returnIntent ||
        oldWidget.routeContext.receipt?.intent.intentId !=
            widget.routeContext.receipt?.intent.intentId) {
      _codeController.clear();
      _scheduleEntry();
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _scheduleEntry() {
    final RecentAuthenticationRouteContext routeContext = widget.routeContext;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.routeContext.request != routeContext.request) {
        return;
      }
      final RecentAuthenticationController controller = ref.read(
        recentAuthenticationControllerProvider.notifier,
      );
      final RecentAuthenticationReceipt? receipt = routeContext.receipt;
      if (receipt == null) {
        controller.begin(routeContext.request);
      } else {
        controller.completeFromReceipt(receipt);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final RecentAuthenticationModel model = ref.watch(
      recentAuthenticationControllerProvider,
    );
    return RecentAuthenticationView(
      model: model,
      codeController: _codeController,
      onBack: widget.onBack,
      onHelp: widget.onHelp,
      onPrimary: () => _handlePrimary(model),
      onSecondary: () => _handleSecondary(model),
    );
  }

  Future<void> _handlePrimary(RecentAuthenticationModel model) async {
    switch (model.screenState) {
      case ApScreenContent<RecentAuthenticationContent>(
        value: RecentAuthenticationSucceeded(receipt: final receipt),
      ):
        widget.onCompleted(receipt);
        return;
      case ApScreenContent<RecentAuthenticationContent>(
        value: RecentAuthenticationEmailCode(),
      ):
        await ref
            .read(recentAuthenticationControllerProvider.notifier)
            .verifyEmailCode(_codeController.text);
        return;
      case ApScreenSessionExpired<RecentAuthenticationContent>():
        widget.onSessionExpired();
        return;
      case ApScreenBlockingError<RecentAuthenticationContent>() ||
          ApScreenReadOnly<RecentAuthenticationContent>() ||
          ApScreenEmpty<RecentAuthenticationContent>():
        widget.onBack();
        return;
      case ApScreenRecoverableError<RecentAuthenticationContent>() ||
          ApScreenOfflineWithCache<RecentAuthenticationContent>() ||
          ApScreenOfflineWithoutCache<RecentAuthenticationContent>():
        await ref.read(recentAuthenticationControllerProvider.notifier).retry();
        return;
      case ApScreenInitial<RecentAuthenticationContent>() ||
          ApScreenContent<RecentAuthenticationContent>(
            value: RecentAuthenticationConfirmation(),
          ) ||
          ApScreenPermissionRequired<RecentAuthenticationContent>() ||
          ApScreenPermissionDenied<RecentAuthenticationContent>():
        await ref
            .read(recentAuthenticationControllerProvider.notifier)
            .verifyWithPasskey();
        return;
      case ApScreenLoading<RecentAuthenticationContent>():
        return;
    }
  }

  Future<void> _handleSecondary(RecentAuthenticationModel model) async {
    switch (model.screenState) {
      case ApScreenInitial<RecentAuthenticationContent>() ||
          ApScreenContent<RecentAuthenticationContent>(
            value: RecentAuthenticationConfirmation(),
          ) ||
          ApScreenPermissionRequired<RecentAuthenticationContent>() ||
          ApScreenPermissionDenied<RecentAuthenticationContent>() ||
          ApScreenRecoverableError<RecentAuthenticationContent>():
        final bool ready = await ref
            .read(recentAuthenticationControllerProvider.notifier)
            .requestEmailCode();
        if (mounted && ready) {
          _codeController.clear();
        }
        return;
      case ApScreenContent<RecentAuthenticationContent>(
        value: RecentAuthenticationEmailCode(),
      ):
        await ref
            .read(recentAuthenticationControllerProvider.notifier)
            .verifyWithPasskey();
        return;
      case ApScreenLoading<RecentAuthenticationContent>():
        ref.read(recentAuthenticationControllerProvider.notifier).cancel();
        widget.onBack();
        return;
      case ApScreenBlockingError<RecentAuthenticationContent>():
        widget.onHelp();
        return;
      case ApScreenContent<RecentAuthenticationContent>(
            value: RecentAuthenticationSucceeded(),
          ) ||
          ApScreenOfflineWithCache<RecentAuthenticationContent>() ||
          ApScreenOfflineWithoutCache<RecentAuthenticationContent>() ||
          ApScreenSessionExpired<RecentAuthenticationContent>() ||
          ApScreenEmpty<RecentAuthenticationContent>() ||
          ApScreenReadOnly<RecentAuthenticationContent>():
        widget.onBack();
        return;
    }
  }
}

final class RecentAuthenticationView extends StatelessWidget {
  const RecentAuthenticationView({
    required this.model,
    required this.codeController,
    required this.onBack,
    required this.onHelp,
    required this.onPrimary,
    required this.onSecondary,
    super.key,
  });

  final RecentAuthenticationModel model;
  final TextEditingController codeController;
  final VoidCallback onBack;
  final VoidCallback onHelp;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final _RecentAuthenticationPresentation presentation = _presentationFor(
      copy,
      model,
      reducedMotion: MediaQuery.disableAnimationsOf(context),
      largeText: MediaQuery.textScalerOf(context).scale(1) >= 1.7,
    );
    return ApTrustIdentityShell(
      child: ApStateView<RecentAuthenticationContent>.custom(
        state: model.screenState,
        customBuilder:
            (
              BuildContext context,
              ApScreenState<RecentAuthenticationContent> state,
            ) => LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final Size window = MediaQuery.sizeOf(context);
                final bool sideBySide =
                    constraints.maxWidth >= ApBreakpoints.medium &&
                    window.height <= 900;
                final Widget summary = _RecentAuthenticationSummary(
                  presentation: presentation,
                );
                final Widget details = _RecentAuthenticationDetails(
                  model: model,
                  presentation: presentation,
                  codeController: codeController,
                  onPrimary: onPrimary,
                  onSecondary: onSecondary,
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    ApTrustVerificationHeader(
                      backSemanticLabel: copy.recentAuthBackAction,
                      logoSemanticLabel: copy.logoSemanticLabel,
                      helpLabel: copy.recentAuthHelpAction,
                      onBack: onBack,
                      onHelp: onHelp,
                    ),
                    const SizedBox(height: ApSpacing.groupSmall),
                    if (sideBySide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Expanded(child: summary),
                          const SizedBox(width: ApSpacing.groupLarge),
                          Expanded(child: details),
                        ],
                      )
                    else
                      Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: ApLayoutTokens.readableMaxWidth,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              summary,
                              const SizedBox(height: ApSpacing.groupSmall),
                              details,
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
      ),
    );
  }
}

final class _RecentAuthenticationSummary extends StatelessWidget {
  const _RecentAuthenticationSummary({required this.presentation});

  final _RecentAuthenticationPresentation presentation;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Semantics(
        image: true,
        label: presentation.heroLabel,
        child: ExcludeSemantics(
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _toneColor(presentation.tone).withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(ApSpacing.cardLarge),
                child: Icon(
                  _toneIcon(presentation.tone),
                  size: ApComponentTokens.stateIconSize,
                  color: _toneForeground(presentation.tone),
                ),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: ApSpacing.cardSmall),
      ApStateTransition(
        duration: ApMotionTokens.micro,
        child: ApTrustIdentityCopy(
          key: ValueKey<_RecentAuthenticationTone>(presentation.tone),
          overline: presentation.overline,
          title: presentation.title,
          message: presentation.message,
        ),
      ),
    ],
  );
}

final class _RecentAuthenticationDetails extends StatelessWidget {
  const _RecentAuthenticationDetails({
    required this.model,
    required this.presentation,
    required this.codeController,
    required this.onPrimary,
    required this.onSecondary,
  });

  final RecentAuthenticationModel model;
  final _RecentAuthenticationPresentation presentation;
  final TextEditingController codeController;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final bool showCode = switch (model.screenState) {
      ApScreenContent<RecentAuthenticationContent>(
        value: RecentAuthenticationEmailCode(),
      ) =>
        true,
      _ => false,
    };
    final String? codeError = switch (model.codeIssue) {
      RecentAuthenticationCodeIssue.required => copy.recentAuthCodeRequired,
      RecentAuthenticationCodeIssue.digitsOnly => copy.recentAuthCodeDigitsOnly,
      null => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ApTrustIdentityFormSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                container: true,
                liveRegion:
                    presentation.tone != _RecentAuthenticationTone.standard,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ExcludeSemantics(
                      child: Icon(
                        _toneIcon(presentation.tone),
                        color: _toneForeground(presentation.tone),
                        size: ApComponentTokens.stateIconSize,
                      ),
                    ),
                    const SizedBox(width: ApSpacing.cardSmall),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            presentation.statusTitle,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: ApColorTokens.navy,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: ApSpacing.cardSmall / 2),
                          Text(
                            presentation.statusMessage,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: ApColorTokens.softInk),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (showCode) ...<Widget>[
                const SizedBox(height: ApSpacing.ctaGap),
                ApOtpField(
                  label: copy.recentAuthCodeLabel,
                  hintText: copy.recentAuthCodeHint,
                  helperText: copy.recentAuthCodeHelper,
                  showLabelAbove: true,
                  errorText: codeError,
                  controller: codeController,
                  onSubmitted: (_) => onPrimary(),
                  prefixIcon: Icon(
                    Icons.more_horiz_rounded,
                    color: ApColorTokens.teal,
                  ),
                ),
              ],
              const SizedBox(height: ApSpacing.ctaGap),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: codeController,
                builder:
                    (
                      BuildContext context,
                      TextEditingValue code,
                      Widget? child,
                    ) => ApPrimaryButton(
                      label: presentation.primaryLabel,
                      loading:
                          presentation.tone ==
                          _RecentAuthenticationTone.loading,
                      loadingSemanticLabel: presentation.primaryLabel,
                      onPressed:
                          presentation.tone ==
                                  _RecentAuthenticationTone.loading ||
                              (showCode && code.text.trim().isEmpty)
                          ? null
                          : onPrimary,
                    ),
              ),
              if (presentation.secondaryLabel != null) ...<Widget>[
                const SizedBox(height: ApSpacing.ctaGap),
                ApSecondaryButton(
                  label: presentation.secondaryLabel!,
                  onPressed: onSecondary,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: ApSpacing.ctaGap),
        ApTrustNotice(
          message: presentation.footnote,
          semanticLabel: presentation.footnote,
        ),
      ],
    );
  }
}

enum _RecentAuthenticationTone {
  standard,
  loading,
  success,
  warning,
  blocking,
  offline,
}

final class _RecentAuthenticationPresentation {
  const _RecentAuthenticationPresentation({
    required this.tone,
    required this.overline,
    required this.title,
    required this.message,
    required this.statusTitle,
    required this.statusMessage,
    required this.primaryLabel,
    required this.footnote,
    required this.heroLabel,
    this.secondaryLabel,
  });

  final _RecentAuthenticationTone tone;
  final String overline;
  final String title;
  final String message;
  final String statusTitle;
  final String statusMessage;
  final String primaryLabel;
  final String? secondaryLabel;
  final String footnote;
  final String heroLabel;
}

_RecentAuthenticationPresentation _presentationFor(
  AppLocalizations copy,
  RecentAuthenticationModel model, {
  required bool reducedMotion,
  required bool largeText,
}) {
  final String action = _actionCopy(copy, model.request?.purpose);
  final String defaultMessage = largeText
      ? copy.recentAuthLargeTextMessage(action)
      : reducedMotion
      ? copy.recentAuthReducedMotionMessage(action)
      : copy.recentAuthDefaultMessage(action);
  return switch (model.screenState) {
    ApScreenInitial<RecentAuthenticationContent>() =>
      _RecentAuthenticationPresentation(
        tone: _RecentAuthenticationTone.standard,
        overline: copy.recentAuthDefaultOverline,
        title: copy.recentAuthDefaultTitle,
        message: defaultMessage,
        statusTitle: copy.recentAuthDefaultStatusTitle,
        statusMessage: copy.recentAuthDefaultStatusMessage,
        primaryLabel: copy.recentAuthPasskeyAction,
        secondaryLabel: copy.recentAuthEmailAction,
        footnote: copy.recentAuthDefaultFootnote,
        heroLabel: copy.recentAuthDefaultHeroLabel,
      ),
    ApScreenLoading<RecentAuthenticationContent>() =>
      _RecentAuthenticationPresentation(
        tone: _RecentAuthenticationTone.loading,
        overline: copy.recentAuthLoadingOverline,
        title: copy.recentAuthLoadingTitle,
        message: copy.recentAuthLoadingMessage,
        statusTitle: copy.recentAuthLoadingStatusTitle,
        statusMessage: copy.recentAuthLoadingStatusMessage,
        primaryLabel: copy.recentAuthLoadingAction,
        footnote: copy.recentAuthLoadingFootnote,
        heroLabel: copy.recentAuthLoadingHeroLabel,
      ),
    ApScreenContent<RecentAuthenticationContent>(
      value: RecentAuthenticationSucceeded(),
    ) =>
      _RecentAuthenticationPresentation(
        tone: _RecentAuthenticationTone.success,
        overline: copy.recentAuthSuccessOverline,
        title: copy.recentAuthSuccessTitle,
        message: copy.recentAuthSuccessMessage(action),
        statusTitle: copy.recentAuthSuccessStatusTitle,
        statusMessage: copy.recentAuthSuccessStatusMessage,
        primaryLabel: copy.recentAuthContinueAction,
        footnote: copy.recentAuthSuccessFootnote,
        heroLabel: copy.recentAuthSuccessHeroLabel,
      ),
    ApScreenContent<RecentAuthenticationContent>(
      value: RecentAuthenticationEmailCode(),
    ) =>
      _RecentAuthenticationPresentation(
        tone: _RecentAuthenticationTone.standard,
        overline: copy.recentAuthEmailOverline,
        title: copy.recentAuthEmailTitle,
        message: copy.recentAuthEmailMessage,
        statusTitle: copy.recentAuthEmailStatusTitle,
        statusMessage: copy.recentAuthEmailStatusMessage,
        primaryLabel: copy.recentAuthVerifyCodeAction,
        secondaryLabel: copy.recentAuthPasskeyAlternativeAction,
        footnote: copy.recentAuthEmailFootnote,
        heroLabel: copy.recentAuthEmailHeroLabel,
      ),
    ApScreenContent<RecentAuthenticationContent>(
      value: RecentAuthenticationConfirmation(),
    ) =>
      _RecentAuthenticationPresentation(
        tone: _RecentAuthenticationTone.standard,
        overline: copy.recentAuthConfirmationOverline,
        title: copy.recentAuthConfirmationTitle,
        message: copy.recentAuthConfirmationMessage(action),
        statusTitle: copy.recentAuthConfirmationStatusTitle,
        statusMessage: copy.recentAuthConfirmationStatusMessage,
        primaryLabel: copy.recentAuthPasskeyAction,
        secondaryLabel: copy.recentAuthEmailAction,
        footnote: copy.recentAuthConfirmationFootnote,
        heroLabel: copy.recentAuthConfirmationHeroLabel,
      ),
    ApScreenRecoverableError<RecentAuthenticationContent>() =>
      _RecentAuthenticationPresentation(
        tone: _RecentAuthenticationTone.warning,
        overline: copy.recentAuthRecoverableOverline,
        title: copy.recentAuthRecoverableTitle,
        message: copy.recentAuthRecoverableMessage,
        statusTitle: copy.recentAuthRecoverableStatusTitle,
        statusMessage: copy.recentAuthRecoverableStatusMessage,
        primaryLabel: copy.recentAuthRetryAction,
        secondaryLabel: copy.recentAuthEmailAction,
        footnote: copy.recentAuthRecoverableFootnote,
        heroLabel: copy.recentAuthRecoverableHeroLabel,
      ),
    ApScreenBlockingError<RecentAuthenticationContent>() =>
      _RecentAuthenticationPresentation(
        tone: _RecentAuthenticationTone.blocking,
        overline: copy.recentAuthBlockingOverline,
        title: copy.recentAuthBlockingTitle,
        message: copy.recentAuthBlockingMessage,
        statusTitle: copy.recentAuthBlockingStatusTitle,
        statusMessage: copy.recentAuthBlockingStatusMessage,
        primaryLabel: copy.recentAuthBackAction,
        secondaryLabel: copy.recentAuthHelpAction,
        footnote: copy.recentAuthBlockingFootnote,
        heroLabel: copy.recentAuthBlockingHeroLabel,
      ),
    ApScreenOfflineWithCache<RecentAuthenticationContent>() ||
    ApScreenOfflineWithoutCache<RecentAuthenticationContent>() =>
      _RecentAuthenticationPresentation(
        tone: _RecentAuthenticationTone.offline,
        overline: copy.recentAuthOfflineOverline,
        title: copy.recentAuthOfflineTitle,
        message: copy.recentAuthOfflineMessage,
        statusTitle: copy.recentAuthOfflineStatusTitle,
        statusMessage: copy.recentAuthOfflineStatusMessage,
        primaryLabel: copy.recentAuthReconnectAction,
        secondaryLabel: copy.recentAuthBackAction,
        footnote: copy.recentAuthOfflineFootnote,
        heroLabel: copy.recentAuthOfflineHeroLabel,
      ),
    ApScreenPermissionRequired<RecentAuthenticationContent>() =>
      _RecentAuthenticationPresentation(
        tone: _RecentAuthenticationTone.standard,
        overline: copy.recentAuthPermissionOverline,
        title: copy.recentAuthPermissionTitle,
        message: copy.recentAuthPermissionMessage,
        statusTitle: copy.recentAuthPermissionStatusTitle,
        statusMessage: copy.recentAuthPermissionStatusMessage,
        primaryLabel: copy.recentAuthPasskeyAction,
        secondaryLabel: copy.recentAuthEmailAction,
        footnote: copy.recentAuthPermissionFootnote,
        heroLabel: copy.recentAuthPermissionHeroLabel,
      ),
    ApScreenPermissionDenied<RecentAuthenticationContent>() =>
      _RecentAuthenticationPresentation(
        tone: _RecentAuthenticationTone.warning,
        overline: copy.recentAuthDeniedOverline,
        title: copy.recentAuthDeniedTitle,
        message: copy.recentAuthDeniedMessage,
        statusTitle: copy.recentAuthDeniedStatusTitle,
        statusMessage: copy.recentAuthDeniedStatusMessage,
        primaryLabel: copy.recentAuthPasskeyAction,
        secondaryLabel: copy.recentAuthEmailAction,
        footnote: copy.recentAuthDeniedFootnote,
        heroLabel: copy.recentAuthDeniedHeroLabel,
      ),
    ApScreenSessionExpired<RecentAuthenticationContent>() =>
      _RecentAuthenticationPresentation(
        tone: _RecentAuthenticationTone.blocking,
        overline: copy.recentAuthExpiredOverline,
        title: copy.recentAuthExpiredTitle,
        message: copy.recentAuthExpiredMessage,
        statusTitle: copy.recentAuthExpiredStatusTitle,
        statusMessage: copy.recentAuthExpiredStatusMessage,
        primaryLabel: copy.recentAuthSignInAgainAction,
        secondaryLabel: copy.recentAuthBackAction,
        footnote: copy.recentAuthExpiredFootnote,
        heroLabel: copy.recentAuthExpiredHeroLabel,
      ),
    ApScreenEmpty<RecentAuthenticationContent>() ||
    ApScreenReadOnly<RecentAuthenticationContent>() =>
      _RecentAuthenticationPresentation(
        tone: _RecentAuthenticationTone.blocking,
        overline: copy.recentAuthBlockingOverline,
        title: copy.recentAuthBlockingTitle,
        message: copy.recentAuthBlockingMessage,
        statusTitle: copy.recentAuthBlockingStatusTitle,
        statusMessage: copy.recentAuthBlockingStatusMessage,
        primaryLabel: copy.recentAuthBackAction,
        footnote: copy.recentAuthBlockingFootnote,
        heroLabel: copy.recentAuthBlockingHeroLabel,
      ),
  };
}

String _actionCopy(
  AppLocalizations copy,
  RecentAuthenticationPurpose? purpose,
) => switch (purpose) {
  RecentAuthenticationPurpose.recovery => copy.recentAuthActionRecovery,
  RecentAuthenticationPurpose.factorChange => copy.recentAuthActionFactorChange,
  RecentAuthenticationPurpose.ownerTransfer =>
    copy.recentAuthActionOwnerTransfer,
  RecentAuthenticationPurpose.revokeAll => copy.recentAuthActionRevokeAll,
  RecentAuthenticationPurpose.memberChange => copy.recentAuthActionMemberChange,
  RecentAuthenticationPurpose.childArchive => copy.recentAuthActionChildArchive,
  RecentAuthenticationPurpose.deviceRevoke => copy.recentAuthActionDeviceRevoke,
  RecentAuthenticationPurpose.sessionRevoke =>
    copy.recentAuthActionSessionRevoke,
  RecentAuthenticationPurpose.sharedDeviceDisable =>
    copy.recentAuthActionSharedDeviceDisable,
  null => copy.recentAuthActionGeneric,
};

Color _toneColor(_RecentAuthenticationTone tone) => switch (tone) {
  _RecentAuthenticationTone.standard ||
  _RecentAuthenticationTone.loading ||
  _RecentAuthenticationTone.success => ApColorTokens.teal,
  _RecentAuthenticationTone.warning => ApColorTokens.orange,
  _RecentAuthenticationTone.blocking => ApColorTokens.coral,
  _RecentAuthenticationTone.offline => ApColorTokens.softInk,
};

Color _toneForeground(_RecentAuthenticationTone tone) => switch (tone) {
  _RecentAuthenticationTone.warning => ApColorTokens.navy,
  _RecentAuthenticationTone.standard ||
  _RecentAuthenticationTone.loading ||
  _RecentAuthenticationTone.success ||
  _RecentAuthenticationTone.blocking => ApColorTokens.surface,
  _RecentAuthenticationTone.offline => ApColorTokens.softInk,
};

IconData _toneIcon(_RecentAuthenticationTone tone) => switch (tone) {
  _RecentAuthenticationTone.standard => Icons.shield_outlined,
  _RecentAuthenticationTone.loading => Icons.hourglass_top_rounded,
  _RecentAuthenticationTone.success => Icons.verified_user_outlined,
  _RecentAuthenticationTone.warning => Icons.info_outline_rounded,
  _RecentAuthenticationTone.blocking => Icons.lock_outline_rounded,
  _RecentAuthenticationTone.offline => Icons.cloud_off_outlined,
};
