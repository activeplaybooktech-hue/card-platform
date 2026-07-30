import 'dart:async';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/identity/device_access_detail/application/device_access_detail_controller.dart';
import 'package:family_mobile/features/identity/device_access_detail/domain/device_access_detail.dart';
import 'package:family_mobile/features/identity/device_list/domain/device_list.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class DeviceAccessDetailScreen extends ConsumerStatefulWidget {
  const DeviceAccessDetailScreen({
    required this.routeContext,
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    required this.onRecentAuthentication,
    required this.onCompleted,
    super.key,
  });

  final DeviceAccessDetailContext routeContext;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onSignIn;
  final ValueChanged<DeviceAccessTargetKind>? onRecentAuthentication;
  final ValueChanged<DeviceAccessRevokeReceipt?>? onCompleted;

  @override
  ConsumerState<DeviceAccessDetailScreen> createState() =>
      _DeviceAccessDetailScreenState();
}

final class _DeviceAccessDetailScreenState
    extends ConsumerState<DeviceAccessDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
  }

  @override
  void didUpdateWidget(DeviceAccessDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.routeContext.targetId != widget.routeContext.targetId ||
        oldWidget.routeContext.targetKind != widget.routeContext.targetKind ||
        oldWidget.routeContext.canRevoke != widget.routeContext.canRevoke ||
        oldWidget.routeContext.stepUpIntentId !=
            widget.routeContext.stepUpIntentId) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
    }
  }

  void _begin() {
    if (!mounted) {
      return;
    }
    final DeviceAccessDetailController controller = ref.read(
      deviceAccessDetailControllerProvider.notifier,
    );
    controller.begin(widget.routeContext);
    unawaited(controller.load());
  }

  @override
  Widget build(BuildContext context) {
    final DeviceAccessDetailModel model = ref.watch(
      deviceAccessDetailControllerProvider,
    );
    final DeviceAccessDetailController controller = ref.read(
      deviceAccessDetailControllerProvider.notifier,
    );
    return DeviceAccessDetailView(
      model: model,
      onBack: widget.onBack,
      onHelp: widget.onHelp,
      onRetry: () => unawaited(controller.retry()),
      onReviewImpact: controller.reviewImpact,
      onContinue: controller.continueToFinalConfirmation,
      onCancel: controller.cancelConfirmation,
      onConfirm: () => unawaited(controller.confirmRevoke()),
      onSignIn: widget.onSignIn,
      onRecentAuthentication: widget.onRecentAuthentication == null
          ? null
          : () =>
                widget.onRecentAuthentication!(widget.routeContext.targetKind),
      onCompleted: () => widget.onCompleted?.call(model.receipt),
    );
  }
}

enum DeviceAccessDetailVisualState {
  defaultView,
  loading,
  success,
  recoverable,
  blocking,
  offline,
  permissionDenied,
  sessionExpired,
  readOnly,
  confirmation,
  destructiveConfirmation,
  reducedMotion,
  largeText,
}

final class DeviceAccessDetailView extends StatelessWidget {
  const DeviceAccessDetailView({
    required this.model,
    required this.onBack,
    required this.onHelp,
    required this.onRetry,
    required this.onReviewImpact,
    required this.onContinue,
    required this.onCancel,
    required this.onConfirm,
    required this.onSignIn,
    required this.onRecentAuthentication,
    required this.onCompleted,
    this.forcedVisualState,
    super.key,
  });

  final DeviceAccessDetailModel model;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onRetry;
  final VoidCallback? onReviewImpact;
  final VoidCallback? onContinue;
  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;
  final VoidCallback? onSignIn;
  final VoidCallback? onRecentAuthentication;
  final VoidCallback? onCompleted;
  final DeviceAccessDetailVisualState? forcedVisualState;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final DeviceAccessDetailVisualState visualState =
        forcedVisualState ??
        resolveDeviceAccessDetailVisualState(context, model);
    final _DeviceAccessCopy visualCopy = _copyFor(copy, model, visualState);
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
                child: ApTrustSecurityHeader(
                  backSemanticLabel: copy.deviceAccessDetailBackLabel,
                  logoSemanticLabel: copy.logoSemanticLabel,
                  helpLabel: copy.deviceAccessDetailHelpAction,
                  onBack: onBack,
                  onHelp: onHelp,
                ),
              ),
            ),
          ),
          const SizedBox(height: ApSpacing.groupSmall),
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ApStateView<DeviceAccessDetailSnapshot>.custom(
                state: model.screenState,
                customBuilder:
                    (
                      BuildContext context,
                      ApScreenState<DeviceAccessDetailSnapshot> state,
                    ) => ApStateTransition(
                      duration: ApMotionTokens.component,
                      child: _DeviceAccessBody(
                        key: ValueKey<String>(visualState.name),
                        model: model,
                        visualState: visualState,
                        visualCopy: visualCopy,
                        copy: copy,
                        onBack: onBack,
                        onRetry: onRetry,
                        onReviewImpact: onReviewImpact,
                        onContinue: onContinue,
                        onCancel: onCancel,
                        onConfirm: onConfirm,
                        onSignIn: onSignIn,
                        onRecentAuthentication: onRecentAuthentication,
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

final class _DeviceAccessBody extends StatelessWidget {
  const _DeviceAccessBody({
    required this.model,
    required this.visualState,
    required this.visualCopy,
    required this.copy,
    required this.onBack,
    required this.onRetry,
    required this.onReviewImpact,
    required this.onContinue,
    required this.onCancel,
    required this.onConfirm,
    required this.onSignIn,
    required this.onRecentAuthentication,
    required this.onCompleted,
    super.key,
  });

  final DeviceAccessDetailModel model;
  final DeviceAccessDetailVisualState visualState;
  final _DeviceAccessCopy visualCopy;
  final AppLocalizations copy;
  final VoidCallback? onBack;
  final VoidCallback? onRetry;
  final VoidCallback? onReviewImpact;
  final VoidCallback? onContinue;
  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;
  final VoidCallback? onSignIn;
  final VoidCallback? onRecentAuthentication;
  final VoidCallback? onCompleted;

  bool get _protected =>
      visualState == DeviceAccessDetailVisualState.blocking ||
      visualState == DeviceAccessDetailVisualState.permissionDenied ||
      visualState == DeviceAccessDetailVisualState.sessionExpired;

  @override
  Widget build(BuildContext context) {
    final DeviceAccessDetailSnapshot? snapshot = model.lastKnown;
    final bool confirmation =
        visualState == DeviceAccessDetailVisualState.confirmation ||
        visualState == DeviceAccessDetailVisualState.destructiveConfirmation;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _DeviceAccessIntro(
          visualCopy: visualCopy,
          semanticLabel: copy.deviceAccessDetailIllustrationLabel,
          destructive:
              visualState ==
              DeviceAccessDetailVisualState.destructiveConfirmation,
          success: visualState == DeviceAccessDetailVisualState.success,
          protected: _protected,
          reducedMotion:
              visualState == DeviceAccessDetailVisualState.reducedMotion ||
              MediaQuery.disableAnimationsOf(context),
        ),
        const SizedBox(height: ApSpacing.cardSmall),
        if (visualState == DeviceAccessDetailVisualState.loading)
          const _DeviceAccessLoadingCard()
        else if (!_protected && snapshot != null)
          _DeviceAccessInformationCard(
            snapshot: snapshot,
            copy: copy,
            confirmation: confirmation,
          )
        else
          _DeviceAccessNotice(
            message: copy.deviceAccessDetailProtectedNotice,
            tone: _NoticeTone.neutral,
          ),
        const SizedBox(height: ApSpacing.cardSmall),
        _DeviceAccessNotice(
          message: _notice(copy, visualState),
          tone: visualState == DeviceAccessDetailVisualState.success
              ? _NoticeTone.success
              : visualState ==
                        DeviceAccessDetailVisualState.destructiveConfirmation ||
                    visualState == DeviceAccessDetailVisualState.recoverable
              ? _NoticeTone.warning
              : _NoticeTone.neutral,
        ),
        const SizedBox(height: ApSpacing.cardSmall),
        _DeviceAccessActions(
          model: model,
          visualState: visualState,
          copy: copy,
          onBack: onBack,
          onRetry: onRetry,
          onReviewImpact: onReviewImpact,
          onContinue: onContinue,
          onCancel: onCancel,
          onConfirm: onConfirm,
          onSignIn: onSignIn,
          onRecentAuthentication: onRecentAuthentication,
          onCompleted: onCompleted,
        ),
      ],
    );
  }
}

final class _DeviceAccessIntro extends StatelessWidget {
  const _DeviceAccessIntro({
    required this.visualCopy,
    required this.semanticLabel,
    required this.destructive,
    required this.success,
    required this.protected,
    required this.reducedMotion,
  });

  final _DeviceAccessCopy visualCopy;
  final String semanticLabel;
  final bool destructive;
  final bool success;
  final bool protected;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final bool stack =
          constraints.maxWidth < 280 ||
          MediaQuery.textScalerOf(context).scale(1) >= 1.7;
      final double titleSize = constraints.maxWidth >= 560
          ? 36
          : constraints.maxWidth <= 340
          ? 25
          : 28;
      final Widget copy = _IntroCopy(
        copy: visualCopy,
        centered: stack,
        titleSize: titleSize,
      );
      final Widget hero = SizedBox(
        width: stack ? constraints.maxWidth : 108,
        child: _SecurityFocusHero(
          semanticLabel: semanticLabel,
          destructive: destructive,
          success: success,
          protected: protected,
          reducedMotion: reducedMotion,
        ),
      );
      if (stack) {
        return Column(
          children: <Widget>[
            hero,
            const SizedBox(height: ApSpacing.cardSmall),
            copy,
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(child: copy),
          const SizedBox(width: 4),
          hero,
        ],
      );
    },
  );
}

final class _IntroCopy extends StatelessWidget {
  const _IntroCopy({
    required this.copy,
    required this.centered,
    required this.titleSize,
  });

  final _DeviceAccessCopy copy;
  final bool centered;
  final double titleSize;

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
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(
            copy.title,
            textAlign: centered ? TextAlign.center : TextAlign.left,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: ApColorTokens.navy,
              fontSize: titleSize,
            ),
          ),
        ),
        const SizedBox(height: 6),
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

final class _SecurityFocusHero extends StatelessWidget {
  const _SecurityFocusHero({
    required this.semanticLabel,
    required this.destructive,
    required this.success,
    required this.protected,
    required this.reducedMotion,
  });

  final String semanticLabel;
  final bool destructive;
  final bool success;
  final bool protected;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final Color tone = success
        ? ApColorTokens.teal
        : destructive
        ? Theme.of(context).colorScheme.error
        : ApColorTokens.navy;
    final Widget hero = SizedBox(
      height: 122,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Container(
            width: 124,
            height: 124,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tone.withValues(alpha: 0.06),
            ),
          ),
          Container(
            width: 94,
            height: 94,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: tone.withValues(alpha: 0.2)),
            ),
          ),
          Container(
            width: 68,
            height: 76,
            decoration: BoxDecoration(
              color: ApColorTokens.surface,
              borderRadius: BorderRadius.circular(ApRadius.card),
              border: Border.all(color: tone.withValues(alpha: 0.32)),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: tone.withValues(alpha: 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              success
                  ? Icons.verified_user_rounded
                  : protected
                  ? Icons.shield_outlined
                  : Icons.phonelink_lock_rounded,
              size: 34,
              color: tone,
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
            ? hero
            : TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.96, end: 1),
                duration: ApMotionTokens.page,
                curve: Curves.easeOutCubic,
                builder: (BuildContext context, double value, Widget? child) =>
                    Transform.scale(scale: value, child: child),
                child: hero,
              ),
      ),
    );
  }
}

final class _DeviceAccessInformationCard extends StatelessWidget {
  const _DeviceAccessInformationCard({
    required this.snapshot,
    required this.copy,
    required this.confirmation,
  });

  final DeviceAccessDetailSnapshot snapshot;
  final AppLocalizations copy;
  final bool confirmation;

  @override
  Widget build(BuildContext context) {
    final String name = _deviceName(copy, snapshot);
    final String lastActive = snapshot.lastSeenAtUtc == null
        ? copy.deviceAccessDetailUnknownValue
        : _formatDeviceDate(
            context,
            copy,
            snapshot.lastSeenAtUtc!,
            snapshot.updatedAtUtc,
          );
    final Widget icon = Container(
      width: 52,
      height: 58,
      decoration: BoxDecoration(
        color: confirmation
            ? ApColorTokens.orange.withValues(alpha: 0.1)
            : ApColorTokens.navy.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(ApRadius.input),
      ),
      child: Icon(
        snapshot.platform == AdultDevicePlatform.web
            ? Icons.laptop_windows_rounded
            : Icons.smartphone_rounded,
        color: confirmation ? ApColorTokens.orange : ApColorTokens.navy,
      ),
    );
    final Widget details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          (snapshot.isDeviceTarget
                  ? copy.deviceAccessDetailDeviceSectionLabel
                  : copy.deviceAccessDetailLoginSectionLabel)
              .toUpperCase(),
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: ApColorTokens.teal),
        ),
        const SizedBox(height: 2),
        Text(name, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 2),
        Text(
          copy.deviceAccessDetailActiveStatus,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: ApColorTokens.softInk,
            fontSize: 12,
          ),
        ),
      ],
    );
    final Widget? currentPill = snapshot.isCurrentTarget
        ? _CurrentTargetPill(
            label: snapshot.isDeviceTarget
                ? copy.deviceAccessDetailCurrentDeviceLabel
                : copy.deviceAccessDetailCurrentLoginLabel,
          )
        : null;
    final bool largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.7;
    final bool compactHeader = MediaQuery.sizeOf(context).width <= 375;
    final bool reflowHeader = largeText || compactHeader;
    final Widget header = reflowHeader
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  icon,
                  const SizedBox(width: ApSpacing.cardSmall),
                  Expanded(child: details),
                ],
              ),
              if (currentPill != null) ...<Widget>[
                const SizedBox(height: ApSpacing.cardSmall),
                Padding(
                  padding: EdgeInsets.only(
                    left: compactHeader && !largeText
                        ? 52 + ApSpacing.cardSmall
                        : 0,
                  ),
                  child: currentPill,
                ),
              ],
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              icon,
              const SizedBox(width: ApSpacing.cardSmall),
              Expanded(child: details),
              if (currentPill != null) ...<Widget>[
                const SizedBox(width: 8),
                currentPill,
              ],
            ],
          );
    return Semantics(
      container: true,
      label:
          '$name. ${copy.deviceAccessDetailActiveStatus}. '
          '${copy.deviceAccessDetailLastActiveLabel}: $lastActive.',
      child: ExcludeSemantics(
        child: ApTrustIdentityFormSurface(
          padding: const EdgeInsets.all(ApSpacing.cardSmall),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              header,
              const Divider(height: ApSpacing.cardLarge),
              _DetailRow(
                label: copy.deviceAccessDetailLastActiveLabel,
                value: lastActive,
              ),
              if (snapshot.appVersion case final String version)
                _DetailRow(
                  label: copy.deviceAccessDetailAppVersionLabel,
                  value: copy.deviceAccessDetailAppVersionValue(version),
                ),
              _DetailRow(
                label: copy.deviceAccessDetailLocationLabel,
                value: copy.deviceAccessDetailLocationValue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _CurrentTargetPill extends StatelessWidget {
  const _CurrentTargetPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ApColorTokens.teal.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: ApColorTokens.teal,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

final class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: ApSpacing.cardSmall,
      runSpacing: 4,
      children: <Widget>[
        if (label.isNotEmpty)
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
          ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: ApColorTokens.ink,
          ),
        ),
      ],
    ),
  );
}

final class _DeviceAccessLoadingCard extends StatelessWidget {
  const _DeviceAccessLoadingCard();

  @override
  Widget build(BuildContext context) => ApTrustIdentityFormSurface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 52,
              height: 58,
              decoration: BoxDecoration(
                color: ApColorTokens.border,
                borderRadius: BorderRadius.circular(ApRadius.input),
              ),
            ),
            const SizedBox(width: ApSpacing.cardSmall),
            Expanded(child: _Skeleton(width: 176)),
          ],
        ),
        const SizedBox(height: ApSpacing.cardSmall),
        const _Skeleton(width: 240),
        const SizedBox(height: 10),
        const _Skeleton(width: 210),
        const SizedBox(height: 10),
        const _Skeleton(width: 260),
      ],
    ),
  );
}

final class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) => Container(
    height: 10,
    width: width,
    decoration: BoxDecoration(
      color: ApColorTokens.border,
      borderRadius: BorderRadius.circular(ApRadius.input),
    ),
  );
}

enum _NoticeTone { neutral, warning, success }

final class _DeviceAccessNotice extends StatelessWidget {
  const _DeviceAccessNotice({required this.message, required this.tone});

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
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
      liveRegion: tone != _NoticeTone.neutral,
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
                      : tone == _NoticeTone.warning
                      ? Icons.info_outline_rounded
                      : Icons.shield_outlined,
                  color: color,
                  size: 21,
                ),
                const SizedBox(width: 10),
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

final class _DeviceAccessActions extends StatelessWidget {
  const _DeviceAccessActions({
    required this.model,
    required this.visualState,
    required this.copy,
    required this.onBack,
    required this.onRetry,
    required this.onReviewImpact,
    required this.onContinue,
    required this.onCancel,
    required this.onConfirm,
    required this.onSignIn,
    required this.onRecentAuthentication,
    required this.onCompleted,
  });

  final DeviceAccessDetailModel model;
  final DeviceAccessDetailVisualState visualState;
  final AppLocalizations copy;
  final VoidCallback? onBack;
  final VoidCallback? onRetry;
  final VoidCallback? onReviewImpact;
  final VoidCallback? onContinue;
  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;
  final VoidCallback? onSignIn;
  final VoidCallback? onRecentAuthentication;
  final VoidCallback? onCompleted;

  @override
  Widget build(BuildContext context) {
    final bool busy = model.operation == DeviceAccessDetailOperation.revoke;
    final DeviceAccessDetailFailureReason? reason = model.failureReason;
    final bool currentTarget =
        model.receipt?.wasCurrentTarget ??
        model.lastKnown?.isCurrentTarget ??
        false;
    final Widget? primary = switch (visualState) {
      DeviceAccessDetailVisualState.defaultView ||
      DeviceAccessDetailVisualState.reducedMotion ||
      DeviceAccessDetailVisualState.largeText
          when model.lastKnown?.canRevoke == true =>
        _DestructiveOutlineButton(
          label: copy.deviceAccessDetailRevokeAction,
          onPressed: onReviewImpact,
        ),
      DeviceAccessDetailVisualState.confirmation => ApPrimaryButton(
        label: copy.deviceAccessDetailContinueAction,
        onPressed: onContinue,
      ),
      DeviceAccessDetailVisualState.destructiveConfirmation =>
        ApDestructiveButton(
          label: copy.deviceAccessDetailConfirmAction,
          onPressed: onConfirm,
          loading: busy,
          loadingSemanticLabel: copy.deviceAccessDetailWorkingLabel,
        ),
      DeviceAccessDetailVisualState.success => ApPrimaryButton(
        label: currentTarget
            ? copy.deviceAccessDetailSignInAction
            : copy.deviceAccessDetailViewDevicesAction,
        onPressed: currentTarget ? onSignIn : onCompleted,
      ),
      DeviceAccessDetailVisualState.recoverable
          when reason ==
              DeviceAccessDetailFailureReason.recentAuthenticationRequired =>
        ApPrimaryButton(
          label: copy.deviceAccessDetailVerifyAction,
          onPressed: onRecentAuthentication,
        ),
      DeviceAccessDetailVisualState.recoverable
          when reason == DeviceAccessDetailFailureReason.staleVersion =>
        ApPrimaryButton(
          label: copy.deviceAccessDetailReloadAction,
          onPressed: onRetry,
        ),
      DeviceAccessDetailVisualState.recoverable ||
      DeviceAccessDetailVisualState.offline => ApPrimaryButton(
        label: copy.deviceAccessDetailRetryAction,
        onPressed: onRetry,
      ),
      DeviceAccessDetailVisualState.sessionExpired => ApPrimaryButton(
        label: copy.deviceAccessDetailSignInAction,
        onPressed: onSignIn,
      ),
      DeviceAccessDetailVisualState.loading ||
      DeviceAccessDetailVisualState.blocking ||
      DeviceAccessDetailVisualState.permissionDenied ||
      DeviceAccessDetailVisualState.readOnly ||
      DeviceAccessDetailVisualState.defaultView ||
      DeviceAccessDetailVisualState.reducedMotion ||
      DeviceAccessDetailVisualState.largeText => null,
    };
    final bool cancellable =
        visualState == DeviceAccessDetailVisualState.confirmation ||
        visualState == DeviceAccessDetailVisualState.destructiveConfirmation;
    final String secondaryLabel = cancellable
        ? copy.deviceAccessDetailCancelAction
        : copy.deviceAccessDetailBackAction;
    final VoidCallback? secondaryAction = cancellable ? onCancel : onBack;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth >= 560 && primary != null) {
          return Row(
            children: <Widget>[
              Expanded(child: primary),
              const SizedBox(width: ApSpacing.cardSmall),
              Expanded(
                child: ApSecondaryButton(
                  label: secondaryLabel,
                  onPressed: secondaryAction,
                ),
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (primary != null) primary,
            if (primary != null) const SizedBox(height: ApSpacing.ctaGap),
            ApTertiaryButton(label: secondaryLabel, onPressed: secondaryAction),
          ],
        );
      },
    );
  }
}

final class _DestructiveOutlineButton extends StatelessWidget {
  const _DestructiveOutlineButton({required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final Color error = Theme.of(context).colorScheme.error;
    return Semantics(
      button: true,
      label: label,
      enabled: onPressed != null,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: ApComponentTokens.buttonMinHeight,
          ),
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: error,
              side: BorderSide(color: error),
            ),
            onPressed: onPressed,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Flexible(child: Text(label)),
                const SizedBox(width: 10),
                const Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

DeviceAccessDetailVisualState resolveDeviceAccessDetailVisualState(
  BuildContext context,
  DeviceAccessDetailModel model,
) {
  if (model.step == DeviceAccessDetailStep.success) {
    return DeviceAccessDetailVisualState.success;
  }
  if (model.step == DeviceAccessDetailStep.destructiveConfirmation) {
    return DeviceAccessDetailVisualState.destructiveConfirmation;
  }
  if (model.step == DeviceAccessDetailStep.impactConfirmation) {
    return DeviceAccessDetailVisualState.confirmation;
  }
  final DeviceAccessDetailVisualState state = switch (model.screenState) {
    ApScreenInitial<DeviceAccessDetailSnapshot>() ||
    ApScreenLoading<DeviceAccessDetailSnapshot>() =>
      DeviceAccessDetailVisualState.loading,
    ApScreenRecoverableError<DeviceAccessDetailSnapshot>() =>
      DeviceAccessDetailVisualState.recoverable,
    ApScreenBlockingError<DeviceAccessDetailSnapshot>() =>
      DeviceAccessDetailVisualState.blocking,
    ApScreenOfflineWithCache<DeviceAccessDetailSnapshot>() ||
    ApScreenOfflineWithoutCache<DeviceAccessDetailSnapshot>() =>
      DeviceAccessDetailVisualState.offline,
    ApScreenPermissionDenied<DeviceAccessDetailSnapshot>() =>
      DeviceAccessDetailVisualState.permissionDenied,
    ApScreenSessionExpired<DeviceAccessDetailSnapshot>() =>
      DeviceAccessDetailVisualState.sessionExpired,
    ApScreenReadOnly<DeviceAccessDetailSnapshot>() =>
      DeviceAccessDetailVisualState.readOnly,
    ApScreenContent<DeviceAccessDetailSnapshot>() =>
      DeviceAccessDetailVisualState.defaultView,
    ApScreenEmpty<DeviceAccessDetailSnapshot>() ||
    ApScreenPermissionRequired<DeviceAccessDetailSnapshot>() =>
      DeviceAccessDetailVisualState.blocking,
  };
  if (state != DeviceAccessDetailVisualState.defaultView) {
    return state;
  }
  if (MediaQuery.disableAnimationsOf(context)) {
    return DeviceAccessDetailVisualState.reducedMotion;
  }
  if (MediaQuery.textScalerOf(context).scale(1) >= 1.7) {
    return DeviceAccessDetailVisualState.largeText;
  }
  return state;
}

final class _DeviceAccessCopy {
  const _DeviceAccessCopy({
    required this.overline,
    required this.title,
    required this.message,
  });

  final String overline;
  final String title;
  final String message;
}

_DeviceAccessCopy _copyFor(
  AppLocalizations copy,
  DeviceAccessDetailModel model,
  DeviceAccessDetailVisualState state,
) {
  final bool loginTarget =
      model.context?.targetKind == DeviceAccessTargetKind.session;
  return switch (state) {
    DeviceAccessDetailVisualState.loading => _DeviceAccessCopy(
      overline: copy.deviceAccessDetailLoadingOverline,
      title: copy.deviceAccessDetailLoadingTitle,
      message: copy.deviceAccessDetailLoadingMessage,
    ),
    DeviceAccessDetailVisualState.success => _DeviceAccessCopy(
      overline: copy.deviceAccessDetailSuccessOverline,
      title:
          model.failureReason == DeviceAccessDetailFailureReason.alreadyRevoked
          ? copy.deviceAccessDetailAlreadyRevokedTitle
          : copy.deviceAccessDetailSuccessTitle,
      message: copy.deviceAccessDetailSuccessMessage,
    ),
    DeviceAccessDetailVisualState.recoverable => _DeviceAccessCopy(
      overline: copy.deviceAccessDetailRecoverableOverline,
      title:
          model.failureReason ==
              DeviceAccessDetailFailureReason.recentAuthenticationRequired
          ? copy.deviceAccessDetailRecentAuthTitle
          : model.failureReason == DeviceAccessDetailFailureReason.staleVersion
          ? copy.deviceAccessDetailStaleTitle
          : copy.deviceAccessDetailRecoverableTitle,
      message:
          model.failureReason ==
              DeviceAccessDetailFailureReason.recentAuthenticationRequired
          ? copy.deviceAccessDetailRecentAuthMessage
          : model.failureReason == DeviceAccessDetailFailureReason.staleVersion
          ? copy.deviceAccessDetailStaleMessage
          : copy.deviceAccessDetailRecoverableMessage,
    ),
    DeviceAccessDetailVisualState.blocking => _DeviceAccessCopy(
      overline: copy.deviceAccessDetailBlockingOverline,
      title: copy.deviceAccessDetailBlockingTitle,
      message: copy.deviceAccessDetailBlockingMessage,
    ),
    DeviceAccessDetailVisualState.offline => _DeviceAccessCopy(
      overline: copy.deviceAccessDetailOfflineOverline,
      title: copy.deviceAccessDetailOfflineTitle,
      message: copy.deviceAccessDetailOfflineMessage,
    ),
    DeviceAccessDetailVisualState.permissionDenied => _DeviceAccessCopy(
      overline: copy.deviceAccessDetailDeniedOverline,
      title: copy.deviceAccessDetailDeniedTitle,
      message: copy.deviceAccessDetailDeniedMessage,
    ),
    DeviceAccessDetailVisualState.sessionExpired => _DeviceAccessCopy(
      overline: copy.deviceAccessDetailExpiredOverline,
      title: copy.deviceAccessDetailExpiredTitle,
      message: copy.deviceAccessDetailExpiredMessage,
    ),
    DeviceAccessDetailVisualState.readOnly => _DeviceAccessCopy(
      overline: copy.deviceAccessDetailReadOnlyOverline,
      title: copy.deviceAccessDetailReadOnlyTitle,
      message: copy.deviceAccessDetailReadOnlyMessage,
    ),
    DeviceAccessDetailVisualState.confirmation => _DeviceAccessCopy(
      overline: copy.deviceAccessDetailConfirmationOverline,
      title: copy.deviceAccessDetailConfirmationTitle,
      message: copy.deviceAccessDetailConfirmationMessage,
    ),
    DeviceAccessDetailVisualState.destructiveConfirmation => _DeviceAccessCopy(
      overline: copy.deviceAccessDetailDestructiveOverline,
      title: copy.deviceAccessDetailDestructiveTitle,
      message: copy.deviceAccessDetailDestructiveMessage,
    ),
    DeviceAccessDetailVisualState.reducedMotion => _DeviceAccessCopy(
      overline: loginTarget
          ? copy.deviceAccessDetailLoginOverline
          : copy.deviceAccessDetailOverline,
      title: loginTarget
          ? copy.deviceAccessDetailLoginTitle
          : copy.deviceAccessDetailTitle,
      message: copy.deviceAccessDetailReducedMotionMessage,
    ),
    DeviceAccessDetailVisualState.largeText => _DeviceAccessCopy(
      overline: loginTarget
          ? copy.deviceAccessDetailLoginOverline
          : copy.deviceAccessDetailOverline,
      title: loginTarget
          ? copy.deviceAccessDetailLoginTitle
          : copy.deviceAccessDetailTitle,
      message: copy.deviceAccessDetailLargeTextMessage,
    ),
    DeviceAccessDetailVisualState.defaultView => _DeviceAccessCopy(
      overline: loginTarget
          ? copy.deviceAccessDetailLoginOverline
          : copy.deviceAccessDetailOverline,
      title: loginTarget
          ? copy.deviceAccessDetailLoginTitle
          : copy.deviceAccessDetailTitle,
      message: copy.deviceAccessDetailMessage,
    ),
  };
}

String _notice(
  AppLocalizations copy,
  DeviceAccessDetailVisualState state,
) => switch (state) {
  DeviceAccessDetailVisualState.success => copy.deviceAccessDetailSuccessNotice,
  DeviceAccessDetailVisualState.offline => copy.deviceAccessDetailOfflineNotice,
  DeviceAccessDetailVisualState.blocking ||
  DeviceAccessDetailVisualState.permissionDenied ||
  DeviceAccessDetailVisualState.sessionExpired =>
    copy.deviceAccessDetailProtectedNotice,
  DeviceAccessDetailVisualState.confirmation ||
  DeviceAccessDetailVisualState.destructiveConfirmation =>
    copy.deviceAccessDetailConfirmationNotice,
  DeviceAccessDetailVisualState.loading ||
  DeviceAccessDetailVisualState.defaultView ||
  DeviceAccessDetailVisualState.recoverable ||
  DeviceAccessDetailVisualState.readOnly ||
  DeviceAccessDetailVisualState.reducedMotion ||
  DeviceAccessDetailVisualState.largeText =>
    copy.deviceAccessDetailNoChangeNotice,
};

String _deviceName(AppLocalizations copy, DeviceAccessDetailSnapshot snapshot) {
  final String? name = snapshot.displayName?.trim();
  if (name != null && name.isNotEmpty) {
    return name;
  }
  return switch (snapshot.platform) {
    AdultDevicePlatform.android => copy.deviceListUnnamedAndroid,
    AdultDevicePlatform.ios => copy.deviceListUnnamedIos,
    AdultDevicePlatform.web => copy.deviceListUnnamedWeb,
    null =>
      snapshot.isDeviceTarget
          ? copy.deviceAccessDetailTitle
          : copy.deviceAccessDetailLoginTitle,
  };
}

String _formatDeviceDate(
  BuildContext context,
  AppLocalizations copy,
  DateTime utc,
  DateTime updatedAtUtc,
) {
  final DateTime local = utc.toLocal();
  final DateTime updatedLocal = updatedAtUtc.toLocal();
  final MaterialLocalizations material = MaterialLocalizations.of(context);
  if (local.year == updatedLocal.year &&
      local.month == updatedLocal.month &&
      local.day == updatedLocal.day) {
    return copy.deviceAccessDetailTodayValue(
      material.formatTimeOfDay(TimeOfDay.fromDateTime(local)),
    );
  }
  return '${material.formatMediumDate(local)}, '
      '${material.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
}
