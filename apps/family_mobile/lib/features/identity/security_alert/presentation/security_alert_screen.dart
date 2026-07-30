import 'dart:async';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/identity/security_alert/application/security_alert_controller.dart';
import 'package:family_mobile/features/identity/security_alert/domain/security_alert.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class SecurityAlertScreen extends ConsumerStatefulWidget {
  const SecurityAlertScreen({
    required this.routeContext,
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    required this.onOpenDevice,
    required this.onOpenDeviceList,
    required this.onCompleted,
    super.key,
  });

  final SecurityAlertContext routeContext;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onSignIn;
  final ValueChanged<String>? onOpenDevice;
  final VoidCallback? onOpenDeviceList;
  final ValueChanged<SecurityAlertAcknowledgementReceipt?>? onCompleted;

  @override
  ConsumerState<SecurityAlertScreen> createState() =>
      _SecurityAlertScreenState();
}

final class _SecurityAlertScreenState
    extends ConsumerState<SecurityAlertScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
  }

  @override
  void didUpdateWidget(SecurityAlertScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.routeContext.alertId != widget.routeContext.alertId) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
    }
  }

  void _begin() {
    if (!mounted) {
      return;
    }
    final SecurityAlertController controller = ref.read(
      securityAlertControllerProvider.notifier,
    );
    controller.begin(widget.routeContext);
    unawaited(controller.load());
  }

  @override
  Widget build(BuildContext context) {
    final SecurityAlertModel model = ref.watch(securityAlertControllerProvider);
    final SecurityAlertController controller = ref.read(
      securityAlertControllerProvider.notifier,
    );
    return SecurityAlertView(
      model: model,
      onBack: widget.onBack,
      onHelp: widget.onHelp,
      onRetry: () => unawaited(controller.retry()),
      onReviewAcknowledgement: controller.reviewAcknowledgement,
      onCancelAcknowledgement: controller.cancelAcknowledgement,
      onAcknowledge: () => unawaited(controller.acknowledge()),
      onSignIn: widget.onSignIn,
      onOpenDevice: widget.onOpenDevice,
      onOpenDeviceList: widget.onOpenDeviceList,
      onCompleted: () => widget.onCompleted?.call(model.receipt),
    );
  }
}

enum SecurityAlertVisualState {
  defaultView,
  loading,
  empty,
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

final class SecurityAlertView extends StatelessWidget {
  const SecurityAlertView({
    required this.model,
    required this.onBack,
    required this.onHelp,
    required this.onRetry,
    required this.onReviewAcknowledgement,
    required this.onCancelAcknowledgement,
    required this.onAcknowledge,
    required this.onSignIn,
    required this.onOpenDevice,
    required this.onOpenDeviceList,
    required this.onCompleted,
    this.forcedVisualState,
    super.key,
  });

  final SecurityAlertModel model;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onRetry;
  final VoidCallback? onReviewAcknowledgement;
  final VoidCallback? onCancelAcknowledgement;
  final VoidCallback? onAcknowledge;
  final VoidCallback? onSignIn;
  final ValueChanged<String>? onOpenDevice;
  final VoidCallback? onOpenDeviceList;
  final VoidCallback? onCompleted;
  final SecurityAlertVisualState? forcedVisualState;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final SecurityAlertVisualState visualState =
        forcedVisualState ?? resolveSecurityAlertVisualState(context, model);
    final _SecurityAlertCopy visualCopy = _copyFor(copy, visualState);
    return ApTrustIdentityShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ApLayoutTokens.trustContentMaxWidth,
              ),
              child: ApTrustSecurityHeader(
                backSemanticLabel: copy.securityAlertBackLabel,
                logoSemanticLabel: copy.logoSemanticLabel,
                helpLabel: copy.securityAlertHelpAction,
                onBack: onBack,
                onHelp: onHelp,
              ),
            ),
          ),
          const SizedBox(height: ApSpacing.groupSmall),
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ApLayoutTokens.readableMaxWidth,
              ),
              child: ApStateView<SecurityAlertSnapshot>.custom(
                state: model.screenState,
                customBuilder:
                    (
                      BuildContext context,
                      ApScreenState<SecurityAlertSnapshot> state,
                    ) => ApStateTransition(
                      duration: ApMotionTokens.component,
                      child: _SecurityAlertBody(
                        key: ValueKey<String>(visualState.name),
                        model: model,
                        visualState: visualState,
                        visualCopy: visualCopy,
                        copy: copy,
                        onBack: onBack,
                        onHelp: onHelp,
                        onRetry: onRetry,
                        onReviewAcknowledgement: onReviewAcknowledgement,
                        onCancelAcknowledgement: onCancelAcknowledgement,
                        onAcknowledge: onAcknowledge,
                        onSignIn: onSignIn,
                        onOpenDevice: onOpenDevice,
                        onOpenDeviceList: onOpenDeviceList,
                        onCompleted: onCompleted,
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

final class _SecurityAlertBody extends StatelessWidget {
  const _SecurityAlertBody({
    required this.model,
    required this.visualState,
    required this.visualCopy,
    required this.copy,
    required this.onBack,
    required this.onHelp,
    required this.onRetry,
    required this.onReviewAcknowledgement,
    required this.onCancelAcknowledgement,
    required this.onAcknowledge,
    required this.onSignIn,
    required this.onOpenDevice,
    required this.onOpenDeviceList,
    required this.onCompleted,
    super.key,
  });

  final SecurityAlertModel model;
  final SecurityAlertVisualState visualState;
  final _SecurityAlertCopy visualCopy;
  final AppLocalizations copy;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onRetry;
  final VoidCallback? onReviewAcknowledgement;
  final VoidCallback? onCancelAcknowledgement;
  final VoidCallback? onAcknowledge;
  final VoidCallback? onSignIn;
  final ValueChanged<String>? onOpenDevice;
  final VoidCallback? onOpenDeviceList;
  final VoidCallback? onCompleted;

  bool get _protected =>
      visualState == SecurityAlertVisualState.blocking ||
      visualState == SecurityAlertVisualState.permissionDenied ||
      visualState == SecurityAlertVisualState.sessionExpired;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      _SecurityAlertIntro(
        visualCopy: visualCopy,
        semanticLabel: copy.securityAlertIllustrationLabel,
        success: visualState == SecurityAlertVisualState.success,
        protected: _protected,
        warning:
            visualState == SecurityAlertVisualState.recoverable ||
            visualState == SecurityAlertVisualState.offline,
        reducedMotion:
            visualState == SecurityAlertVisualState.reducedMotion ||
            MediaQuery.disableAnimationsOf(context),
      ),
      const SizedBox(height: ApSpacing.cardSmall),
      _stateCard(context),
      const SizedBox(height: ApSpacing.cardSmall),
      _SecurityAlertNotice(
        message: _notice(copy, visualState),
        tone: visualState == SecurityAlertVisualState.success
            ? _NoticeTone.success
            : visualState == SecurityAlertVisualState.recoverable ||
                  visualState == SecurityAlertVisualState.offline
            ? _NoticeTone.warning
            : _NoticeTone.neutral,
      ),
      const SizedBox(height: ApSpacing.cardSmall),
      _SecurityAlertActions(
        model: model,
        visualState: visualState,
        copy: copy,
        onBack: onBack,
        onHelp: onHelp,
        onRetry: onRetry,
        onReviewAcknowledgement: onReviewAcknowledgement,
        onCancelAcknowledgement: onCancelAcknowledgement,
        onAcknowledge: onAcknowledge,
        onSignIn: onSignIn,
        onOpenDevice: onOpenDevice,
        onOpenDeviceList: onOpenDeviceList,
        onCompleted: onCompleted,
      ),
      const SizedBox(height: ApSpacing.cardSmall),
      Semantics(
        container: true,
        label: copy.securityAlertFooter,
        child: ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                Icons.shield_outlined,
                size: ApComponentTokens.progressSize,
                color: ApColorTokens.softInk,
              ),
              const SizedBox(width: ApSpacing.ctaGap / 2),
              Flexible(
                child: Text(
                  copy.securityAlertFooter,
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _stateCard(BuildContext context) => switch (visualState) {
    SecurityAlertVisualState.loading => const _SecurityAlertLoadingCard(),
    SecurityAlertVisualState.empty => _SecurityAlertFocusCard(
      icon: Icons.check_rounded,
      title: copy.securityAlertEmptyCardTitle,
      message: copy.securityAlertEmptyCardMessage,
      tone: ApColorTokens.teal,
    ),
    SecurityAlertVisualState.confirmation => _SecurityAlertFocusCard(
      icon: Icons.check_rounded,
      title: copy.securityAlertConfirmationCardTitle,
      message: copy.securityAlertConfirmationCardMessage,
      tone: ApColorTokens.teal,
    ),
    SecurityAlertVisualState.blocking ||
    SecurityAlertVisualState.permissionDenied ||
    SecurityAlertVisualState.sessionExpired => _SecurityAlertFocusCard(
      icon: Icons.shield_outlined,
      title: copy.securityAlertProtectedCardTitle,
      message: copy.securityAlertProtectedCardMessage,
      tone: ApColorTokens.navy,
    ),
    SecurityAlertVisualState.defaultView ||
    SecurityAlertVisualState.success ||
    SecurityAlertVisualState.recoverable ||
    SecurityAlertVisualState.offline ||
    SecurityAlertVisualState.readOnly ||
    SecurityAlertVisualState.reducedMotion ||
    SecurityAlertVisualState.largeText => _SecurityAlertCard(
      snapshot: model.lastKnown ?? syntheticSecurityAlertPresentationSnapshot,
      copy: copy,
      seen: visualState == SecurityAlertVisualState.success,
      stale: visualState == SecurityAlertVisualState.offline,
    ),
  };
}

final class _SecurityAlertIntro extends StatelessWidget {
  const _SecurityAlertIntro({
    required this.visualCopy,
    required this.semanticLabel,
    required this.success,
    required this.protected,
    required this.warning,
    required this.reducedMotion,
  });

  final _SecurityAlertCopy visualCopy;
  final String semanticLabel;
  final bool success;
  final bool protected;
  final bool warning;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final bool stack =
          constraints.maxWidth < ApBreakpoints.compact / 2 ||
          MediaQuery.textScalerOf(context).scale(1) >= 1.7;
      final Widget text = _SecurityAlertIntroCopy(
        copy: visualCopy,
        centered: stack,
      );
      final Widget hero = SizedBox(
        width: stack
            ? constraints.maxWidth
            : ApComponentTokens.stateIconSize * 3,
        child: _SecurityAlertHero(
          semanticLabel: semanticLabel,
          success: success,
          protected: protected,
          warning: warning,
          reducedMotion: reducedMotion,
        ),
      );
      if (stack) {
        return Column(
          children: <Widget>[
            hero,
            const SizedBox(height: ApSpacing.cardSmall),
            text,
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(child: text),
          const SizedBox(width: ApSpacing.ctaGap),
          hero,
        ],
      );
    },
  );
}

final class _SecurityAlertIntroCopy extends StatelessWidget {
  const _SecurityAlertIntroCopy({required this.copy, required this.centered});

  final _SecurityAlertCopy copy;
  final bool centered;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          copy.overline,
          textAlign: centered ? TextAlign.center : TextAlign.left,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: ApColorTokens.teal,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: ApSpacing.ctaGap / 2),
        Semantics(
          header: true,
          child: Text(
            copy.title,
            textAlign: centered ? TextAlign.center : TextAlign.left,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(color: ApColorTokens.navy),
          ),
        ),
        const SizedBox(height: ApSpacing.ctaGap / 2),
        Text(
          copy.message,
          textAlign: centered ? TextAlign.center : TextAlign.left,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: ApColorTokens.softInk),
        ),
      ],
    ),
  );
}

final class _SecurityAlertHero extends StatelessWidget {
  const _SecurityAlertHero({
    required this.semanticLabel,
    required this.success,
    required this.protected,
    required this.warning,
    required this.reducedMotion,
  });

  final String semanticLabel;
  final bool success;
  final bool protected;
  final bool warning;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final Color tone = success
        ? ApColorTokens.teal
        : warning
        ? ApColorTokens.orange
        : protected
        ? ApColorTokens.softInk
        : ApColorTokens.navy;
    final Widget illustration = SizedBox.square(
      dimension: ApComponentTokens.stateIconSize * 3,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Container(
            width: ApComponentTokens.stateIconSize * 3,
            height: ApComponentTokens.stateIconSize * 3,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tone.withValues(alpha: 0.06),
            ),
          ),
          Container(
            width: ApComponentTokens.stateIconSize * 2.4,
            height: ApComponentTokens.stateIconSize * 2.4,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: tone.withValues(alpha: 0.2)),
            ),
          ),
          Container(
            width: ApComponentTokens.stateIconSize * 1.75,
            height: ApComponentTokens.stateIconSize * 2.05,
            decoration: BoxDecoration(
              color: ApColorTokens.surface,
              borderRadius: BorderRadius.circular(ApRadius.card),
              border: Border.all(color: tone.withValues(alpha: 0.3)),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: tone.withValues(alpha: 0.12),
                  blurRadius: ApSpacing.cardLarge,
                  offset: const Offset(0, ApSpacing.ctaGap / 2),
                ),
              ],
            ),
            child: Icon(
              success
                  ? Icons.notifications_active_outlined
                  : protected
                  ? Icons.shield_outlined
                  : Icons.notifications_none_rounded,
              size: ApComponentTokens.stateIconSize,
              color: tone,
            ),
          ),
          if (!success && !protected)
            Positioned(
              right: ApSpacing.cardSmall,
              top: ApSpacing.cardSmall,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: warning ? ApColorTokens.orange : ApColorTokens.blue,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: ApColorTokens.surface,
                    width: ApComponentTokens.progressStroke,
                  ),
                ),
                child: SizedBox.square(
                  dimension: ApSpacing.cardLarge,
                  child: Icon(
                    Icons.priority_high_rounded,
                    color: ApColorTokens.surface,
                    size: ApComponentTokens.progressSize,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: reducedMotion
            ? illustration
            : TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.96, end: 1),
                duration: ApMotionTokens.page,
                curve: Curves.easeOutCubic,
                builder: (BuildContext context, double scale, Widget? child) =>
                    Transform.scale(scale: scale, child: child),
                child: illustration,
              ),
      ),
    );
  }
}

final class _SecurityAlertCard extends StatelessWidget {
  const _SecurityAlertCard({
    required this.snapshot,
    required this.copy,
    required this.seen,
    required this.stale,
  });

  final SecurityAlertSnapshot snapshot;
  final AppLocalizations copy;
  final bool seen;
  final bool stale;

  @override
  Widget build(BuildContext context) {
    final String device = _platformLabel(copy, snapshot.devicePlatform);
    final String time = copy.securityAlertTimeToday(
      MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay(
          hour: snapshot.occurredAtUtc.hour,
          minute: snapshot.occurredAtUtc.minute,
        ),
      ),
    );
    final String status = seen
        ? copy.securityAlertSeenLabel
        : copy.securityAlertNeedsReviewLabel;
    final String semanticLabel = copy.securityAlertCardSemanticLabel(
      status,
      copy.securityAlertCardTitle,
      device,
      time,
      copy.securityAlertLocationValue,
    );
    return Semantics(
      container: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: ApTrustIdentityFormSurface(
          padding: const EdgeInsets.all(ApSpacing.cardSmall),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: ApComponentTokens.buttonMinHeight,
                    height: ApComponentTokens.buttonMinHeight,
                    decoration: BoxDecoration(
                      color: ApColorTokens.blue.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(ApRadius.input),
                    ),
                    child: Icon(
                      Icons.phonelink_lock_outlined,
                      color: ApColorTokens.navy,
                    ),
                  ),
                  const SizedBox(width: ApSpacing.cardSmall),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          status,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: ApColorTokens.teal,
                                letterSpacing: 1.1,
                              ),
                        ),
                        const SizedBox(height: ApSpacing.ctaGap / 4),
                        Text(
                          copy.securityAlertCardTitle,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: ApColorTokens.navy),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: ApSpacing.ctaGap / 2),
                  Container(
                    width: ApSpacing.cardSmall,
                    height: ApSpacing.cardSmall,
                    decoration: BoxDecoration(
                      color: seen
                          ? ApColorTokens.border
                          : ApColorTokens.blue.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: seen
                            ? ApColorTokens.softInk
                            : ApColorTokens.blue,
                        width: ApComponentTokens.progressStroke,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: ApSpacing.cardSmall),
              const Divider(),
              _SecurityAlertDetailRow(
                label: copy.securityAlertDeviceLabel,
                value: device,
              ),
              const Divider(),
              _SecurityAlertDetailRow(
                label: copy.securityAlertTimeLabel,
                value: time,
              ),
              const Divider(),
              _SecurityAlertDetailRow(
                label: copy.securityAlertLocationLabel,
                value: copy.securityAlertLocationValue,
              ),
              const SizedBox(height: ApSpacing.cardSmall),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: ApColorTokens.canvas,
                  borderRadius: BorderRadius.circular(ApRadius.input),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(ApSpacing.cardSmall),
                  child: Text(
                    stale
                        ? copy.securityAlertSavedInformationNote
                        : copy.securityAlertPrivacyNote,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: ApColorTokens.softInk,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _SecurityAlertDetailRow extends StatelessWidget {
  const _SecurityAlertDetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final bool stack =
          constraints.maxWidth < ApBreakpoints.compact / 2 ||
          MediaQuery.textScalerOf(context).scale(1) >= 1.7;
      if (stack) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: ApSpacing.ctaGap / 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
              ),
              const SizedBox(height: ApSpacing.ctaGap / 4),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: ApColorTokens.navy,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      }
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: ApSpacing.ctaGap / 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
              ),
            ),
            const SizedBox(width: ApSpacing.cardSmall),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: ApColorTokens.navy,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

final class _SecurityAlertFocusCard extends StatelessWidget {
  const _SecurityAlertFocusCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.tone,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color tone;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '$title. $message',
    child: ExcludeSemantics(
      child: ApTrustIdentityFormSurface(
        padding: const EdgeInsets.all(ApSpacing.cardLarge),
        child: Column(
          children: <Widget>[
            Container(
              width: ApComponentTokens.buttonMinHeight,
              height: ApComponentTokens.buttonMinHeight,
              decoration: BoxDecoration(
                color: tone.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(ApRadius.input),
              ),
              child: Icon(icon, color: tone),
            ),
            const SizedBox(height: ApSpacing.cardSmall),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: ApColorTokens.navy),
            ),
            const SizedBox(height: ApSpacing.ctaGap / 2),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: ApColorTokens.softInk),
            ),
          ],
        ),
      ),
    ),
  );
}

final class _SecurityAlertLoadingCard extends StatelessWidget {
  const _SecurityAlertLoadingCard();

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: AppLocalizations.of(context).securityAlertLoadingSemanticLabel,
    child: ExcludeSemantics(
      child: ApTrustIdentityFormSurface(
        padding: const EdgeInsets.all(ApSpacing.cardSmall),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: ApComponentTokens.buttonMinHeight,
                  height: ApComponentTokens.buttonMinHeight,
                  decoration: BoxDecoration(
                    color: ApColorTokens.border,
                    borderRadius: BorderRadius.circular(ApRadius.input),
                  ),
                ),
                const SizedBox(width: ApSpacing.cardSmall),
                const Expanded(child: _Skeleton()),
              ],
            ),
            const SizedBox(height: ApSpacing.cardSmall),
            const _Skeleton(),
            const SizedBox(height: ApSpacing.ctaGap / 2),
            const _Skeleton(short: true),
            const SizedBox(height: ApSpacing.ctaGap / 2),
            const _Skeleton(),
          ],
        ),
      ),
    ),
  );
}

final class _Skeleton extends StatelessWidget {
  const _Skeleton({this.short = false});

  final bool short;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    widthFactor: short ? 0.7 : 1,
    alignment: Alignment.centerLeft,
    child: Container(
      height: ApSpacing.ctaGap / 2,
      decoration: BoxDecoration(
        color: ApColorTokens.border,
        borderRadius: BorderRadius.circular(ApRadius.input),
      ),
    ),
  );
}

enum _NoticeTone { neutral, warning, success }

final class _SecurityAlertNotice extends StatelessWidget {
  const _SecurityAlertNotice({required this.message, required this.tone});

  final String message;
  final _NoticeTone tone;

  @override
  Widget build(BuildContext context) {
    final Color color = switch (tone) {
      _NoticeTone.neutral => ApColorTokens.blue,
      _NoticeTone.warning => ApColorTokens.orange,
      _NoticeTone.success => ApColorTokens.teal,
    };
    if (tone == _NoticeTone.neutral) {
      return Semantics(
        container: true,
        label: message,
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ApSpacing.ctaGap / 2,
              vertical: ApSpacing.ctaGap / 4,
            ),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
            ),
          ),
        ),
      );
    }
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
                  tone == _NoticeTone.success
                      ? Icons.check_circle_outline_rounded
                      : Icons.info_outline_rounded,
                  color: color,
                  size: ApComponentTokens.progressSize,
                ),
                const SizedBox(width: ApSpacing.ctaGap / 2),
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

final class _SecurityAlertActions extends StatelessWidget {
  const _SecurityAlertActions({
    required this.model,
    required this.visualState,
    required this.copy,
    required this.onBack,
    required this.onHelp,
    required this.onRetry,
    required this.onReviewAcknowledgement,
    required this.onCancelAcknowledgement,
    required this.onAcknowledge,
    required this.onSignIn,
    required this.onOpenDevice,
    required this.onOpenDeviceList,
    required this.onCompleted,
  });

  final SecurityAlertModel model;
  final SecurityAlertVisualState visualState;
  final AppLocalizations copy;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onRetry;
  final VoidCallback? onReviewAcknowledgement;
  final VoidCallback? onCancelAcknowledgement;
  final VoidCallback? onAcknowledge;
  final VoidCallback? onSignIn;
  final ValueChanged<String>? onOpenDevice;
  final VoidCallback? onOpenDeviceList;
  final VoidCallback? onCompleted;

  @override
  Widget build(BuildContext context) {
    final SecurityAlertSnapshot? snapshot = model.lastKnown;
    final bool busy = model.operation == SecurityAlertOperation.acknowledge;
    final Widget? primary = switch (visualState) {
      SecurityAlertVisualState.defaultView ||
      SecurityAlertVisualState.reducedMotion ||
      SecurityAlertVisualState.largeText when snapshot?.canOpenDevice == true =>
        ApPrimaryButton(
          label: copy.securityAlertOpenDeviceAction,
          onPressed: () => onOpenDevice?.call(snapshot!.deviceId),
        ),
      SecurityAlertVisualState.empty => ApPrimaryButton(
        label: copy.securityAlertBackToAccountAction,
        onPressed: onBack,
      ),
      SecurityAlertVisualState.success => ApPrimaryButton(
        label: copy.securityAlertDoneAction,
        onPressed: onCompleted,
      ),
      SecurityAlertVisualState.confirmation => ApPrimaryButton(
        label: copy.securityAlertAcknowledgeAction,
        onPressed: onAcknowledge,
        loading: busy,
        loadingSemanticLabel: copy.securityAlertWorkingLabel,
      ),
      SecurityAlertVisualState.recoverable ||
      SecurityAlertVisualState.offline => ApPrimaryButton(
        label: copy.securityAlertRetryAction,
        onPressed: onRetry,
      ),
      SecurityAlertVisualState.sessionExpired => ApPrimaryButton(
        label: copy.securityAlertSignInAction,
        onPressed: onSignIn,
      ),
      SecurityAlertVisualState.loading => ApPrimaryButton(
        label: copy.securityAlertLoadingAction,
        onPressed: null,
        loading: true,
        loadingSemanticLabel: copy.securityAlertLoadingSemanticLabel,
      ),
      SecurityAlertVisualState.blocking ||
      SecurityAlertVisualState.permissionDenied ||
      SecurityAlertVisualState.readOnly ||
      SecurityAlertVisualState.defaultView ||
      SecurityAlertVisualState.reducedMotion ||
      SecurityAlertVisualState.largeText => null,
    };
    final String secondaryLabel = switch (visualState) {
      SecurityAlertVisualState.defaultView ||
      SecurityAlertVisualState.reducedMotion ||
      SecurityAlertVisualState.largeText
          when snapshot?.canAcknowledge == true =>
        copy.securityAlertReviewAcknowledgementAction,
      SecurityAlertVisualState.empty => copy.securityAlertOpenDevicesAction,
      SecurityAlertVisualState.success when snapshot?.canOpenDevice == true =>
        copy.securityAlertOpenDeviceAction,
      SecurityAlertVisualState.confirmation =>
        copy.securityAlertKeepUnseenAction,
      SecurityAlertVisualState.blocking ||
      SecurityAlertVisualState.permissionDenied ||
      SecurityAlertVisualState.readOnly => copy.securityAlertHelpAction,
      SecurityAlertVisualState.loading ||
      SecurityAlertVisualState.recoverable ||
      SecurityAlertVisualState.offline ||
      SecurityAlertVisualState.sessionExpired ||
      SecurityAlertVisualState.success ||
      SecurityAlertVisualState.defaultView ||
      SecurityAlertVisualState.reducedMotion ||
      SecurityAlertVisualState.largeText => copy.securityAlertBackAction,
    };
    final VoidCallback? secondaryAction = switch (visualState) {
      SecurityAlertVisualState.defaultView ||
      SecurityAlertVisualState.reducedMotion ||
      SecurityAlertVisualState.largeText
          when snapshot?.canAcknowledge == true =>
        onReviewAcknowledgement,
      SecurityAlertVisualState.empty => onOpenDeviceList,
      SecurityAlertVisualState.success when snapshot?.canOpenDevice == true =>
        () => onOpenDevice?.call(snapshot!.deviceId),
      SecurityAlertVisualState.confirmation => onCancelAcknowledgement,
      SecurityAlertVisualState.blocking ||
      SecurityAlertVisualState.permissionDenied ||
      SecurityAlertVisualState.readOnly => onHelp,
      SecurityAlertVisualState.loading ||
      SecurityAlertVisualState.recoverable ||
      SecurityAlertVisualState.offline ||
      SecurityAlertVisualState.sessionExpired ||
      SecurityAlertVisualState.success ||
      SecurityAlertVisualState.defaultView ||
      SecurityAlertVisualState.reducedMotion ||
      SecurityAlertVisualState.largeText => onBack,
    };
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth >= ApBreakpoints.compact * 0.7 &&
            primary != null) {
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

SecurityAlertVisualState resolveSecurityAlertVisualState(
  BuildContext context,
  SecurityAlertModel model,
) {
  if (model.step == SecurityAlertStep.success) {
    return SecurityAlertVisualState.success;
  }
  if (model.step == SecurityAlertStep.confirmation) {
    return SecurityAlertVisualState.confirmation;
  }
  final SecurityAlertVisualState state = switch (model.screenState) {
    ApScreenLoading<SecurityAlertSnapshot>() =>
      SecurityAlertVisualState.loading,
    ApScreenEmpty<SecurityAlertSnapshot>() => SecurityAlertVisualState.empty,
    ApScreenRecoverableError<SecurityAlertSnapshot>() =>
      SecurityAlertVisualState.recoverable,
    ApScreenBlockingError<SecurityAlertSnapshot>() =>
      SecurityAlertVisualState.blocking,
    ApScreenOfflineWithCache<SecurityAlertSnapshot>() ||
    ApScreenOfflineWithoutCache<SecurityAlertSnapshot>() =>
      SecurityAlertVisualState.offline,
    ApScreenPermissionRequired<SecurityAlertSnapshot>() ||
    ApScreenPermissionDenied<SecurityAlertSnapshot>() =>
      SecurityAlertVisualState.permissionDenied,
    ApScreenSessionExpired<SecurityAlertSnapshot>() =>
      SecurityAlertVisualState.sessionExpired,
    ApScreenReadOnly<SecurityAlertSnapshot>() =>
      SecurityAlertVisualState.readOnly,
    ApScreenInitial<SecurityAlertSnapshot>() ||
    ApScreenContent<SecurityAlertSnapshot>() =>
      SecurityAlertVisualState.defaultView,
  };
  if (state != SecurityAlertVisualState.defaultView) {
    return state;
  }
  if (MediaQuery.textScalerOf(context).scale(1) >= 1.7) {
    return SecurityAlertVisualState.largeText;
  }
  if (MediaQuery.disableAnimationsOf(context)) {
    return SecurityAlertVisualState.reducedMotion;
  }
  return state;
}

final class _SecurityAlertCopy {
  const _SecurityAlertCopy({
    required this.overline,
    required this.title,
    required this.message,
  });

  final String overline;
  final String title;
  final String message;
}

_SecurityAlertCopy _copyFor(
  AppLocalizations copy,
  SecurityAlertVisualState state,
) => switch (state) {
  SecurityAlertVisualState.loading => _SecurityAlertCopy(
    overline: copy.securityAlertLoadingOverline,
    title: copy.securityAlertLoadingTitle,
    message: copy.securityAlertLoadingMessage,
  ),
  SecurityAlertVisualState.empty => _SecurityAlertCopy(
    overline: copy.securityAlertEmptyOverline,
    title: copy.securityAlertEmptyTitle,
    message: copy.securityAlertEmptyMessage,
  ),
  SecurityAlertVisualState.success => _SecurityAlertCopy(
    overline: copy.securityAlertSuccessOverline,
    title: copy.securityAlertSuccessTitle,
    message: copy.securityAlertSuccessMessage,
  ),
  SecurityAlertVisualState.recoverable => _SecurityAlertCopy(
    overline: copy.securityAlertRecoverableOverline,
    title: copy.securityAlertRecoverableTitle,
    message: copy.securityAlertRecoverableMessage,
  ),
  SecurityAlertVisualState.blocking => _SecurityAlertCopy(
    overline: copy.securityAlertBlockingOverline,
    title: copy.securityAlertBlockingTitle,
    message: copy.securityAlertBlockingMessage,
  ),
  SecurityAlertVisualState.offline => _SecurityAlertCopy(
    overline: copy.securityAlertOfflineOverline,
    title: copy.securityAlertOfflineTitle,
    message: copy.securityAlertOfflineMessage,
  ),
  SecurityAlertVisualState.permissionDenied => _SecurityAlertCopy(
    overline: copy.securityAlertDeniedOverline,
    title: copy.securityAlertDeniedTitle,
    message: copy.securityAlertDeniedMessage,
  ),
  SecurityAlertVisualState.sessionExpired => _SecurityAlertCopy(
    overline: copy.securityAlertExpiredOverline,
    title: copy.securityAlertExpiredTitle,
    message: copy.securityAlertExpiredMessage,
  ),
  SecurityAlertVisualState.readOnly => _SecurityAlertCopy(
    overline: copy.securityAlertReadOnlyOverline,
    title: copy.securityAlertReadOnlyTitle,
    message: copy.securityAlertReadOnlyMessage,
  ),
  SecurityAlertVisualState.confirmation => _SecurityAlertCopy(
    overline: copy.securityAlertConfirmationOverline,
    title: copy.securityAlertConfirmationTitle,
    message: copy.securityAlertConfirmationMessage,
  ),
  SecurityAlertVisualState.reducedMotion => _SecurityAlertCopy(
    overline: copy.securityAlertDefaultOverline,
    title: copy.securityAlertDefaultTitle,
    message: copy.securityAlertReducedMotionMessage,
  ),
  SecurityAlertVisualState.largeText => _SecurityAlertCopy(
    overline: copy.securityAlertDefaultOverline,
    title: copy.securityAlertDefaultTitle,
    message: copy.securityAlertLargeTextMessage,
  ),
  SecurityAlertVisualState.defaultView => _SecurityAlertCopy(
    overline: copy.securityAlertDefaultOverline,
    title: copy.securityAlertDefaultTitle,
    message: copy.securityAlertDefaultMessage,
  ),
};

String _notice(
  AppLocalizations copy,
  SecurityAlertVisualState state,
) => switch (state) {
  SecurityAlertVisualState.success => copy.securityAlertSuccessNotice,
  SecurityAlertVisualState.recoverable => copy.securityAlertRecoverableNotice,
  SecurityAlertVisualState.offline => copy.securityAlertOfflineNotice,
  SecurityAlertVisualState.blocking ||
  SecurityAlertVisualState.permissionDenied ||
  SecurityAlertVisualState.sessionExpired => copy.securityAlertProtectedNotice,
  SecurityAlertVisualState.readOnly => copy.securityAlertReadOnlyNotice,
  SecurityAlertVisualState.confirmation => copy.securityAlertConfirmationNotice,
  SecurityAlertVisualState.loading ||
  SecurityAlertVisualState.empty ||
  SecurityAlertVisualState.defaultView ||
  SecurityAlertVisualState.reducedMotion ||
  SecurityAlertVisualState.largeText => copy.securityAlertNoChangeNotice,
};

String _platformLabel(
  AppLocalizations copy,
  SecurityAlertDevicePlatform platform,
) => switch (platform) {
  SecurityAlertDevicePlatform.android => copy.securityAlertAndroidDevice,
  SecurityAlertDevicePlatform.ios => copy.securityAlertAppleDevice,
  SecurityAlertDevicePlatform.web => copy.securityAlertWebDevice,
};

final SecurityAlertSnapshot syntheticSecurityAlertPresentationSnapshot =
    SecurityAlertSnapshot(
      alertId: '44000000-0000-4000-8000-000000000044',
      version: 4,
      deviceId: '70000000-0000-4000-8000-000000000042',
      devicePlatform: SecurityAlertDevicePlatform.android,
      occurredAtUtc: DateTime.utc(2026, 7, 28, 9, 42),
      observedAtUtc: DateTime.utc(2026, 7, 28, 9, 45),
      access: SecurityAlertAccess.manage,
    );
