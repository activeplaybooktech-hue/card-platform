import 'dart:async';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/household/family_invitation/domain/family_invitation.dart';
import 'package:family_mobile/features/household/invite_response/application/invite_response_controller.dart';
import 'package:family_mobile/features/household/invite_response/domain/invite_response.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class InviteResponseScreen extends ConsumerStatefulWidget {
  const InviteResponseScreen({
    required this.routeContext,
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    required this.onCompleted,
    super.key,
  });

  final InviteResponseContext routeContext;
  final VoidCallback onBack;
  final VoidCallback onHelp;
  final VoidCallback onSignIn;
  final ValueChanged<InviteResponseReceipt> onCompleted;

  @override
  ConsumerState<InviteResponseScreen> createState() =>
      _InviteResponseScreenState();
}

final class _InviteResponseScreenState
    extends ConsumerState<InviteResponseScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_begin()));
  }

  @override
  void didUpdateWidget(InviteResponseScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.routeContext != widget.routeContext) {
      unawaited(_begin());
    }
  }

  Future<void> _begin() async {
    if (!mounted) {
      return;
    }
    final InviteResponseController controller = ref.read(
      inviteResponseControllerProvider.notifier,
    );
    controller.begin(widget.routeContext);
    await controller.load();
  }

  @override
  Widget build(BuildContext context) {
    final InviteResponseModel model = ref.watch(
      inviteResponseControllerProvider,
    );
    final InviteResponseController controller = ref.read(
      inviteResponseControllerProvider.notifier,
    );
    final InviteResponseVisualState visualState = resolveInviteResponseState(
      context,
      model,
    );
    return InviteResponseView(
      model: model,
      onBack: widget.onBack,
      onHelp: widget.onHelp,
      onPrimary: switch (visualState) {
        InviteResponseVisualState.standard ||
        InviteResponseVisualState.reducedMotion ||
        InviteResponseVisualState.largeText => controller.reviewAcceptance,
        InviteResponseVisualState.confirmation => () async {
          final InviteResponseReceipt? receipt = await controller.accept();
          if (receipt != null && mounted) {
            widget.onCompleted(receipt);
          }
        },
        InviteResponseVisualState.success =>
          model.receipt == null
              ? widget.onBack
              : () => widget.onCompleted(model.receipt!),
        InviteResponseVisualState.recoverable ||
        InviteResponseVisualState.offline => () => unawaited(
          controller.retry(),
        ),
        InviteResponseVisualState.permissionDenied ||
        InviteResponseVisualState.sessionExpired => widget.onSignIn,
        InviteResponseVisualState.readOnly ||
        InviteResponseVisualState.blocking => widget.onBack,
        InviteResponseVisualState.loading => null,
      },
      onSecondary: switch (visualState) {
        InviteResponseVisualState.standard ||
        InviteResponseVisualState.reducedMotion ||
        InviteResponseVisualState.largeText => () async {
          final InviteResponseReceipt? receipt = await controller.decline();
          if (receipt != null && mounted) {
            widget.onCompleted(receipt);
          }
        },
        InviteResponseVisualState.confirmation => controller.continueReviewing,
        InviteResponseVisualState.blocking ||
        InviteResponseVisualState.readOnly => widget.onHelp,
        _ => widget.onBack,
      },
    );
  }
}

enum InviteResponseVisualState {
  standard,
  loading,
  success,
  recoverable,
  blocking,
  offline,
  permissionDenied,
  sessionExpired,
  readOnly,
  confirmation,
  reducedMotion,
  largeText,
}

InviteResponseVisualState resolveInviteResponseState(
  BuildContext context,
  InviteResponseModel model,
) {
  if (model.step == InviteResponseStep.success) {
    return InviteResponseVisualState.success;
  }
  if (model.step == InviteResponseStep.confirmation) {
    return InviteResponseVisualState.confirmation;
  }
  return switch (model.screenState) {
    ApScreenLoading<InviteResponseSnapshot>() =>
      InviteResponseVisualState.loading,
    ApScreenRecoverableError<InviteResponseSnapshot>() =>
      InviteResponseVisualState.recoverable,
    ApScreenBlockingError<InviteResponseSnapshot>() =>
      InviteResponseVisualState.blocking,
    ApScreenOfflineWithCache<InviteResponseSnapshot>() ||
    ApScreenOfflineWithoutCache<InviteResponseSnapshot>() =>
      InviteResponseVisualState.offline,
    ApScreenPermissionDenied<InviteResponseSnapshot>() =>
      InviteResponseVisualState.permissionDenied,
    ApScreenSessionExpired<InviteResponseSnapshot>() =>
      InviteResponseVisualState.sessionExpired,
    ApScreenReadOnly<InviteResponseSnapshot>() =>
      InviteResponseVisualState.readOnly,
    _ when MediaQuery.textScalerOf(context).scale(1) >= 1.7 =>
      InviteResponseVisualState.largeText,
    _ when MediaQuery.disableAnimationsOf(context) =>
      InviteResponseVisualState.reducedMotion,
    _ => InviteResponseVisualState.standard,
  };
}

final class InviteResponseView extends StatelessWidget {
  const InviteResponseView({
    required this.model,
    required this.onBack,
    required this.onHelp,
    required this.onPrimary,
    required this.onSecondary,
    super.key,
  });

  final InviteResponseModel model;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final InviteResponseVisualState visualState = resolveInviteResponseState(
      context,
      model,
    );
    final _InviteVisualCopy visualCopy = _copyFor(copy, visualState, model);
    return ApTrustIdentityShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.sizeOf(context).width >= 600 ? 56 : 0,
                ),
                child: ApTrustHouseholdHeader(
                  backSemanticLabel: copy.inviteResponseBackLabel,
                  logoSemanticLabel: copy.logoSemanticLabel,
                  helpLabel: copy.inviteResponseHelpAction,
                  onBack: onBack,
                  onHelp: onHelp,
                ),
              ),
            ),
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ApStateView<InviteResponseSnapshot>.custom(
                state: model.screenState,
                customBuilder:
                    (
                      BuildContext context,
                      ApScreenState<InviteResponseSnapshot> state,
                    ) => ApStateTransition(
                      duration: ApMotionTokens.component,
                      child: _InviteResponseBody(
                        key: ValueKey<String>(visualState.name),
                        model: model,
                        visualState: visualState,
                        visualCopy: visualCopy,
                        copy: copy,
                        onPrimary: onPrimary,
                        onSecondary: onSecondary,
                      ),
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _InviteResponseBody extends StatelessWidget {
  const _InviteResponseBody({
    required this.model,
    required this.visualState,
    required this.visualCopy,
    required this.copy,
    required this.onPrimary,
    required this.onSecondary,
    super.key,
  });

  final InviteResponseModel model;
  final InviteResponseVisualState visualState;
  final _InviteVisualCopy visualCopy;
  final AppLocalizations copy;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;

  bool get _showSummary =>
      model.snapshot != null &&
      (visualState == InviteResponseVisualState.standard ||
          visualState == InviteResponseVisualState.confirmation ||
          visualState == InviteResponseVisualState.reducedMotion ||
          visualState == InviteResponseVisualState.largeText);

  @override
  Widget build(BuildContext context) {
    final bool loading = visualState == InviteResponseVisualState.loading;
    final double gap = MediaQuery.sizeOf(context).height < 900
        ? ApSpacing.cardSmall / 2
        : ApSpacing.cardSmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _InviteHero(copy: visualCopy),
        SizedBox(height: gap),
        if (loading)
          const _InviteLoadingSurface()
        else if (_showSummary)
          _InviteSummary(snapshot: model.snapshot!, copy: copy)
        else
          _InviteResult(copy: visualCopy),
        SizedBox(height: gap),
        if (_showSummary || loading)
          _InviteAssurance(
            title: visualCopy.noticeTitle,
            message: visualCopy.noticeMessage,
            tone: visualCopy.tone,
            loading: loading,
          ),
        SizedBox(height: gap),
        ApPrimaryButton(
          key: const ValueKey<String>('invite-response-primary'),
          label: visualCopy.primaryAction,
          onPressed: onPrimary,
          loading: loading,
          loadingSemanticLabel: copy.inviteResponseWorkingLabel,
        ),
        if (visualCopy.secondaryAction.isNotEmpty) ...<Widget>[
          SizedBox(height: gap / 2),
          ApSecondaryButton(
            key: const ValueKey<String>('invite-response-secondary'),
            label: visualCopy.secondaryAction,
            onPressed: loading ? null : onSecondary,
          ),
        ],
        SizedBox(height: gap / 2),
        Text(
          copy.inviteResponseFootnote,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
        ),
      ],
    );
  }
}

final class _InviteHero extends StatelessWidget {
  const _InviteHero({required this.copy});

  final _InviteVisualCopy copy;

  @override
  Widget build(BuildContext context) {
    final bool compactHeight = MediaQuery.sizeOf(context).height < 900;
    return Column(
      children: <Widget>[
        Semantics(
          image: true,
          label: copy.title,
          child: ExcludeSemantics(
            child: SizedBox(
              height: compactHeight ? 94 : 116,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Container(
                    width: compactHeight ? 204 : 224,
                    height: compactHeight ? 76 : 92,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: ApColorTokens.teal.withValues(alpha: 0.36),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      _InviteHeroTile(
                        compact: compactHeight,
                        color: ApColorTokens.navy,
                        icon: Icons.person_rounded,
                      ),
                      Container(
                        width: 54,
                        height: 3,
                        color: ApColorTokens.border,
                      ),
                      _InviteHeroTile(
                        compact: compactHeight,
                        color: ApColorTokens.teal,
                        icon: Icons.home_rounded,
                      ),
                    ],
                  ),
                  Positioned(
                    right: 86,
                    bottom: 4,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: _toneColor(copy.tone),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: ApColorTokens.surface,
                          width: 3,
                        ),
                      ),
                      child: const SizedBox.square(
                        dimension: 34,
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Text(
          copy.overline,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: _toneColor(copy.tone),
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        SizedBox(
          height: compactHeight
              ? ApSpacing.cardSmall / 4
              : ApSpacing.cardSmall / 2,
        ),
        Semantics(
          header: true,
          child: Text(
            copy.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: ApColorTokens.navy,
              fontSize: compactHeight ? 25 : 27,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        SizedBox(
          height: compactHeight
              ? ApSpacing.cardSmall / 4
              : ApSpacing.cardSmall / 2,
        ),
        Text(
          copy.message,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: ApColorTokens.softInk),
        ),
      ],
    );
  }
}

final class _InviteHeroTile extends StatelessWidget {
  const _InviteHeroTile({
    required this.color,
    required this.icon,
    required this.compact,
  });

  final Color color;
  final IconData icon;
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
    width: compact ? 62 : 72,
    height: compact ? 70 : 82,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(ApRadius.card),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: color.withValues(alpha: 0.16),
          blurRadius: 20,
          offset: const Offset(0, 10),
        ),
      ],
    ),
    child: Icon(icon, color: Colors.white, size: compact ? 36 : 42),
  );
}

final class _InviteSummary extends StatelessWidget {
  const _InviteSummary({required this.snapshot, required this.copy});

  final InviteResponseSnapshot snapshot;
  final AppLocalizations copy;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: copy.inviteResponseSummaryLabel,
    child: ExcludeSemantics(
      child: _InviteSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _InviteSummaryRow(
              icon: Icons.home_outlined,
              label: copy.inviteResponseFamilyLabel,
              value: copy.inviteResponseFamilyValue,
            ),
            Divider(
              height: MediaQuery.sizeOf(context).height < 900
                  ? ApSpacing.cardSmall
                  : ApSpacing.cardLarge,
            ),
            _InviteSummaryRow(
              icon: Icons.shield_outlined,
              label: copy.inviteResponseRoleLabel,
              value: snapshot.role == FamilyInviteRole.caregiver
                  ? copy.inviteResponseCaregiverRole
                  : copy.inviteResponseAdminRole,
            ),
            SizedBox(
              height: MediaQuery.sizeOf(context).height < 900
                  ? ApSpacing.cardSmall / 2
                  : ApSpacing.cardSmall,
            ),
            _InviteSummaryRow(
              icon: Icons.child_care_outlined,
              label: copy.inviteResponseScopeLabel,
              value: copy.inviteResponseScopeCount(
                snapshot.childProfileIds.length,
              ),
            ),
            SizedBox(
              height: MediaQuery.sizeOf(context).height < 900
                  ? ApSpacing.cardSmall / 2
                  : ApSpacing.cardSmall,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.schedule_rounded,
                  size: 19,
                  color: ApColorTokens.teal,
                ),
                const SizedBox(width: ApSpacing.cardSmall / 2),
                Expanded(
                  child: Text(
                    copy.inviteResponseExpiryLabel,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: ApColorTokens.softInk,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

final class _InviteSummaryRow extends StatelessWidget {
  const _InviteSummaryRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: ApColorTokens.canvas,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: ApColorTokens.teal, size: 21),
      ),
      const SizedBox(width: ApSpacing.cardSmall),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
            ),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: ApColorTokens.navy),
            ),
          ],
        ),
      ),
    ],
  );
}

final class _InviteLoadingSurface extends StatelessWidget {
  const _InviteLoadingSurface();

  @override
  Widget build(BuildContext context) => const _InviteSurface(
    child: SizedBox(
      height: 128,
      child: Center(
        child: SizedBox.square(
          dimension: 34,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
      ),
    ),
  );
}

final class _InviteResult extends StatelessWidget {
  const _InviteResult({required this.copy});

  final _InviteVisualCopy copy;

  @override
  Widget build(BuildContext context) => _InviteAssurance(
    title: copy.noticeTitle,
    message: copy.noticeMessage,
    tone: copy.tone,
    loading: false,
    prominent: true,
  );
}

final class _InviteAssurance extends StatelessWidget {
  const _InviteAssurance({
    required this.title,
    required this.message,
    required this.tone,
    required this.loading,
    this.prominent = false,
  });

  final String title;
  final String message;
  final _InviteTone tone;
  final bool loading;
  final bool prominent;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: '$title. $message',
    child: ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _toneColor(tone).withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(ApRadius.input),
          border: Border.all(color: _toneColor(tone).withValues(alpha: 0.28)),
        ),
        child: Padding(
          padding: EdgeInsets.all(
            MediaQuery.sizeOf(context).height < 900
                ? 12
                : prominent
                ? ApSpacing.cardLarge
                : ApSpacing.cardSmall,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox.square(
                dimension: 34,
                child: loading
                    ? const Padding(
                        padding: EdgeInsets.all(7),
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : Icon(_toneIcon(tone), color: _toneColor(tone), size: 24),
              ),
              const SizedBox(width: ApSpacing.cardSmall),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 2),
                    Text(
                      message,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: ApColorTokens.softInk,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

final class _InviteSurface extends StatelessWidget {
  const _InviteSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool compact = MediaQuery.sizeOf(context).height < 900;
    if (!compact) {
      return ApTrustIdentityFormSurface(child: child);
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ApColorTokens.surface,
        borderRadius: BorderRadius.circular(ApRadius.card),
        border: Border.all(color: ApColorTokens.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ApColorTokens.ink.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(padding: const EdgeInsets.all(12), child: child),
    );
  }
}

enum _InviteTone { neutral, success, warning, danger }

final class _InviteVisualCopy {
  const _InviteVisualCopy({
    required this.overline,
    required this.title,
    required this.message,
    required this.noticeTitle,
    required this.noticeMessage,
    required this.primaryAction,
    required this.secondaryAction,
    required this.tone,
  });

  final String overline;
  final String title;
  final String message;
  final String noticeTitle;
  final String noticeMessage;
  final String primaryAction;
  final String secondaryAction;
  final _InviteTone tone;
}

_InviteVisualCopy _copyFor(
  AppLocalizations copy,
  InviteResponseVisualState visualState,
  InviteResponseModel model,
) => switch (visualState) {
  InviteResponseVisualState.standard => _InviteVisualCopy(
    overline: copy.inviteResponseDefaultOverline,
    title: copy.inviteResponseDefaultTitle,
    message: copy.inviteResponseDefaultMessage,
    noticeTitle: copy.inviteResponseNoChangeTitle,
    noticeMessage: copy.inviteResponseNoChangeMessage,
    primaryAction: copy.inviteResponseAcceptAction,
    secondaryAction: copy.inviteResponseDeclineAction,
    tone: _InviteTone.neutral,
  ),
  InviteResponseVisualState.loading => _InviteVisualCopy(
    overline: copy.inviteResponseLoadingOverline,
    title: copy.inviteResponseLoadingTitle,
    message: copy.inviteResponseLoadingMessage,
    noticeTitle: copy.inviteResponseNoChangeTitle,
    noticeMessage: copy.inviteResponseLoadingNotice,
    primaryAction: copy.inviteResponseLoadingTitle,
    secondaryAction: copy.inviteResponseBackLabel,
    tone: _InviteTone.neutral,
  ),
  InviteResponseVisualState.success => _InviteVisualCopy(
    overline: copy.inviteResponseSuccessOverline,
    title: model.receipt?.decision == InviteResponseDecision.decline
        ? copy.inviteResponseDeclineSuccessTitle
        : copy.inviteResponseAcceptSuccessTitle,
    message: model.receipt?.decision == InviteResponseDecision.decline
        ? copy.inviteResponseDeclineSuccessMessage
        : copy.inviteResponseAcceptSuccessMessage,
    noticeTitle: copy.inviteResponseSuccessOverline,
    noticeMessage: copy.inviteResponseProtectedNotice,
    primaryAction: copy.inviteResponseDoneAction,
    secondaryAction: '',
    tone: _InviteTone.success,
  ),
  InviteResponseVisualState.recoverable => _InviteVisualCopy(
    overline: copy.inviteResponseRecoverableOverline,
    title: copy.inviteResponseRecoverableTitle,
    message: copy.inviteResponseRecoverableMessage,
    noticeTitle: copy.inviteResponseNoChangeTitle,
    noticeMessage: copy.inviteResponseRetryNotice,
    primaryAction: copy.inviteResponseRetryAction,
    secondaryAction: copy.inviteResponseBackLabel,
    tone: _InviteTone.warning,
  ),
  InviteResponseVisualState.blocking => _InviteVisualCopy(
    overline: copy.inviteResponseBlockingOverline,
    title: copy.inviteResponseBlockingTitle,
    message: copy.inviteResponseBlockingMessage,
    noticeTitle: copy.inviteResponseNoChangeTitle,
    noticeMessage: copy.inviteResponseProtectedNotice,
    primaryAction: copy.inviteResponseCloseAction,
    secondaryAction: copy.inviteResponseHelpAction,
    tone: _InviteTone.danger,
  ),
  InviteResponseVisualState.offline => _InviteVisualCopy(
    overline: copy.inviteResponseOfflineOverline,
    title: copy.inviteResponseOfflineTitle,
    message: copy.inviteResponseOfflineMessage,
    noticeTitle: copy.inviteResponseNoChangeTitle,
    noticeMessage: copy.inviteResponseProtectedNotice,
    primaryAction: copy.inviteResponseReconnectAction,
    secondaryAction: copy.inviteResponseBackLabel,
    tone: _InviteTone.warning,
  ),
  InviteResponseVisualState.permissionDenied => _InviteVisualCopy(
    overline: copy.inviteResponseDeniedOverline,
    title: copy.inviteResponseDeniedTitle,
    message: copy.inviteResponseDeniedMessage,
    noticeTitle: copy.inviteResponseNoChangeTitle,
    noticeMessage: copy.inviteResponseProtectedNotice,
    primaryAction: copy.inviteResponseSignInAction,
    secondaryAction: copy.inviteResponseBackLabel,
    tone: _InviteTone.danger,
  ),
  InviteResponseVisualState.sessionExpired => _InviteVisualCopy(
    overline: copy.inviteResponseExpiredOverline,
    title: copy.inviteResponseExpiredTitle,
    message: copy.inviteResponseExpiredMessage,
    noticeTitle: copy.inviteResponseNoChangeTitle,
    noticeMessage: copy.inviteResponseProtectedNotice,
    primaryAction: copy.inviteResponseSignInAction,
    secondaryAction: copy.inviteResponseBackLabel,
    tone: _InviteTone.warning,
  ),
  InviteResponseVisualState.readOnly => _InviteVisualCopy(
    overline: copy.inviteResponseReadOnlyOverline,
    title: copy.inviteResponseReadOnlyTitle,
    message: copy.inviteResponseReadOnlyMessage,
    noticeTitle: copy.inviteResponseNoChangeTitle,
    noticeMessage: copy.inviteResponseProtectedNotice,
    primaryAction: copy.inviteResponseCloseAction,
    secondaryAction: copy.inviteResponseHelpAction,
    tone: _InviteTone.warning,
  ),
  InviteResponseVisualState.confirmation => _InviteVisualCopy(
    overline: copy.inviteResponseConfirmationOverline,
    title: copy.inviteResponseConfirmationTitle,
    message: copy.inviteResponseConfirmationMessage,
    noticeTitle: copy.inviteResponseNoChangeTitle,
    noticeMessage: copy.inviteResponseConfirmationNotice,
    primaryAction: copy.inviteResponseConfirmAction,
    secondaryAction: copy.inviteResponseReviewAction,
    tone: _InviteTone.success,
  ),
  InviteResponseVisualState.reducedMotion => _InviteVisualCopy(
    overline: copy.inviteResponseDefaultOverline,
    title: copy.inviteResponseDefaultTitle,
    message: copy.inviteResponseDefaultMessage,
    noticeTitle: copy.inviteResponseNoChangeTitle,
    noticeMessage: copy.inviteResponseReducedMotionNotice,
    primaryAction: copy.inviteResponseAcceptAction,
    secondaryAction: copy.inviteResponseDeclineAction,
    tone: _InviteTone.neutral,
  ),
  InviteResponseVisualState.largeText => _InviteVisualCopy(
    overline: copy.inviteResponseDefaultOverline,
    title: copy.inviteResponseDefaultTitle,
    message: copy.inviteResponseDefaultMessage,
    noticeTitle: copy.inviteResponseNoChangeTitle,
    noticeMessage: copy.inviteResponseLargeTextNotice,
    primaryAction: copy.inviteResponseAcceptAction,
    secondaryAction: copy.inviteResponseDeclineAction,
    tone: _InviteTone.neutral,
  ),
};

Color _toneColor(_InviteTone tone) => switch (tone) {
  _InviteTone.neutral => ApColorTokens.teal,
  _InviteTone.success => ApColorTokens.teal,
  _InviteTone.warning => ApColorTokens.orange,
  _InviteTone.danger => ApColorTokens.coral,
};

IconData _toneIcon(_InviteTone tone) => switch (tone) {
  _InviteTone.neutral => Icons.arrow_forward_rounded,
  _InviteTone.success => Icons.check_rounded,
  _InviteTone.warning => Icons.info_outline_rounded,
  _InviteTone.danger => Icons.priority_high_rounded,
};
