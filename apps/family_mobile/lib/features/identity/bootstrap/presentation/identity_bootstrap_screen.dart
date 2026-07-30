import 'dart:math' as math;

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/identity/bootstrap/application/identity_bootstrap_controller.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class IdentityBootstrapScreen extends ConsumerWidget {
  const IdentityBootstrapScreen({
    required this.onContinue,
    required this.onUseOffline,
    required this.onSafeExit,
    super.key,
  });

  final ValueChanged<IdentityBootstrapDestination> onContinue;
  final VoidCallback onUseOffline;
  final VoidCallback onSafeExit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ApScreenState<IdentityBootstrapReady> state = ref.watch(
      identityBootstrapControllerProvider,
    );
    return IdentityBootstrapView(
      state: state,
      onContinue: onContinue,
      onUseOffline: onUseOffline,
      onSafeExit: onSafeExit,
      onRetry: () =>
          ref.read(identityBootstrapControllerProvider.notifier).initialize(),
    );
  }
}

final class IdentityBootstrapView extends StatelessWidget {
  const IdentityBootstrapView({
    required this.state,
    required this.onContinue,
    required this.onUseOffline,
    required this.onSafeExit,
    required this.onRetry,
    super.key,
  });

  final ApScreenState<IdentityBootstrapReady> state;
  final ValueChanged<IdentityBootstrapDestination> onContinue;
  final VoidCallback onUseOffline;
  final VoidCallback onSafeExit;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => ApTrustLaunchShell(
    child: ApStateView<IdentityBootstrapReady>.custom(
      state: state,
      customBuilder:
          (
            BuildContext context,
            ApScreenState<IdentityBootstrapReady> resolvedState,
          ) {
            final AppLocalizations copy = AppLocalizations.of(context);
            final _BootstrapLaunchPresentation presentation = _presentationFor(
              context,
              copy,
              resolvedState,
            );
            return _BootstrapLaunchContent(
              presentation: presentation,
              onPrimary: _primaryActionFor(resolvedState, presentation),
              onSecondary: _secondaryActionFor(presentation),
            );
          },
    ),
  );

  VoidCallback? _primaryActionFor(
    ApScreenState<IdentityBootstrapReady> resolvedState,
    _BootstrapLaunchPresentation presentation,
  ) => switch (presentation.visualState) {
    _BootstrapVisualState.loading => null,
    _BootstrapVisualState.recoverable ||
    _BootstrapVisualState.blocking ||
    _BootstrapVisualState.offline => onRetry,
    _BootstrapVisualState.success => () {
      final IdentityBootstrapReady value =
          (resolvedState as ApScreenContent<IdentityBootstrapReady>).value;
      onContinue(value.destination);
    },
    _BootstrapVisualState.readOnly => () {
      final IdentityBootstrapReady? value =
          (resolvedState as ApScreenReadOnly<IdentityBootstrapReady>).value;
      onContinue(
        value?.destination ?? IdentityBootstrapDestination.publicEntry,
      );
    },
    _BootstrapVisualState.sessionExpired ||
    _BootstrapVisualState.idle ||
    _BootstrapVisualState.reducedMotion ||
    _BootstrapVisualState.largeText => () => onContinue(
      IdentityBootstrapDestination.publicEntry,
    ),
  };

  VoidCallback _secondaryActionFor(_BootstrapLaunchPresentation presentation) =>
      switch (presentation.visualState) {
        _BootstrapVisualState.idle ||
        _BootstrapVisualState.success ||
        _BootstrapVisualState.recoverable ||
        _BootstrapVisualState.offline ||
        _BootstrapVisualState.reducedMotion ||
        _BootstrapVisualState.largeText => onUseOffline,
        _BootstrapVisualState.loading ||
        _BootstrapVisualState.blocking ||
        _BootstrapVisualState.sessionExpired ||
        _BootstrapVisualState.readOnly => onSafeExit,
      };
}

final class _BootstrapLaunchContent extends StatelessWidget {
  const _BootstrapLaunchContent({
    required this.presentation,
    required this.onPrimary,
    required this.onSecondary,
  });

  final _BootstrapLaunchPresentation presentation;
  final VoidCallback? onPrimary;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final Widget content = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size window = MediaQuery.sizeOf(context);
        final bool useSideBySideLayout =
            constraints.maxWidth >=
                ApBreakpoints.medium -
                    (2 * ApLayoutTokens.expandedHorizontalPadding) &&
            constraints.minHeight <= ApBreakpoints.medium;
        final bool spaciousPortal = ApAdaptiveLayout.fromWidth(
          window.width,
        ).isAtLeastMedium;
        final Widget portal = _BootstrapPortal(
          semanticLabel: copy.bootstrapIllustrationLabel,
          visualState: presentation.visualState,
          expanded: spaciousPortal,
        );
        final Widget details = _BootstrapLaunchDetails(
          presentation: presentation,
          safeStopNote: copy.bootstrapSafeStopNote,
          onPrimary: onPrimary,
          onSecondary: onSecondary,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ApTrustLaunchHeader(
              brandLabel: copy.bootstrapBrandKicker,
              statusLabel: copy.bootstrapSafeStartLabel,
            ),
            const SizedBox(height: 8),
            if (useSideBySideLayout)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(child: portal),
                  const SizedBox(width: ApSpacing.groupLarge),
                  Expanded(child: details),
                ],
              )
            else ...<Widget>[portal, details],
          ],
        );
      },
    );
    if (presentation.visualState != _BootstrapVisualState.largeText) {
      return content;
    }
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: content,
    );
  }
}

final class _BootstrapLaunchDetails extends StatelessWidget {
  const _BootstrapLaunchDetails({
    required this.presentation,
    required this.safeStopNote,
    required this.onPrimary,
    required this.onSecondary,
  });

  final _BootstrapLaunchPresentation presentation;
  final String safeStopNote;
  final VoidCallback? onPrimary;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      ApStateTransition(
        duration: ApMotionTokens.component,
        child: ApTrustLaunchCopy(
          key: ValueKey<_BootstrapVisualState>(presentation.visualState),
          overline: AppLocalizations.of(context).bootstrapBrandOverline,
          title: presentation.title,
          message: presentation.message,
          largeText:
              presentation.visualState == _BootstrapVisualState.largeText,
        ),
      ),
      const SizedBox(height: 18),
      Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ApLayoutTokens.readableMaxWidth,
          ),
          child: ApStateTransition(
            duration: ApMotionTokens.component,
            child: ApTrustStatusCard(
              key: ValueKey<_BootstrapVisualState>(presentation.visualState),
              title: presentation.statusTitle,
              detail: presentation.statusDetail,
              tone: presentation.tone,
              semanticLabel:
                  '${presentation.statusTitle}. ${presentation.statusDetail}',
              icon: presentation.statusIcon,
              largeText:
                  presentation.visualState == _BootstrapVisualState.largeText,
            ),
          ),
        ),
      ),
      const SizedBox(height: 16),
      Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ApLayoutTokens.readableMaxWidth,
          ),
          child: ApTrustLaunchActions(
            primaryLabel: presentation.primaryLabel,
            secondaryLabel: presentation.secondaryLabel,
            onPrimary: onPrimary,
            onSecondary: onSecondary,
          ),
        ),
      ),
      const SizedBox(height: 4),
      ApTrustLaunchFootnote(message: safeStopNote),
    ],
  );
}

enum _BootstrapVisualState {
  idle,
  loading,
  success,
  recoverable,
  blocking,
  offline,
  sessionExpired,
  readOnly,
  reducedMotion,
  largeText,
}

final class _BootstrapLaunchPresentation {
  const _BootstrapLaunchPresentation({
    required this.visualState,
    required this.title,
    required this.message,
    required this.statusTitle,
    required this.statusDetail,
    required this.tone,
    required this.statusIcon,
    required this.primaryLabel,
    required this.secondaryLabel,
  });

  final _BootstrapVisualState visualState;
  final String title;
  final String message;
  final String statusTitle;
  final String statusDetail;
  final ApTrustStatusTone tone;
  final IconData? statusIcon;
  final String primaryLabel;
  final String secondaryLabel;
}

_BootstrapLaunchPresentation _presentationFor(
  BuildContext context,
  AppLocalizations copy,
  ApScreenState<IdentityBootstrapReady> state,
) {
  final bool largeText = MediaQuery.textScalerOf(context).scale(1) >= 2;
  if (largeText) {
    return _BootstrapLaunchPresentation(
      visualState: _BootstrapVisualState.largeText,
      title: copy.bootstrapDefaultTitle,
      message: copy.bootstrapDefaultMessage,
      statusTitle: copy.bootstrapLargeTextLabel,
      statusDetail: copy.bootstrapLargeTextDetail,
      tone: ApTrustStatusTone.success,
      statusIcon: Icons.check_rounded,
      primaryLabel: copy.bootstrapContinueAction,
      secondaryLabel: copy.bootstrapUseOfflineAction,
    );
  }
  if (MediaQuery.disableAnimationsOf(context) &&
      state is ApScreenInitial<IdentityBootstrapReady>) {
    return _BootstrapLaunchPresentation(
      visualState: _BootstrapVisualState.reducedMotion,
      title: copy.bootstrapDefaultTitle,
      message: copy.bootstrapReducedMotionMessage,
      statusTitle: copy.bootstrapReducedMotionLabel,
      statusDetail: copy.bootstrapReducedMotionDetail,
      tone: ApTrustStatusTone.success,
      statusIcon: Icons.check_rounded,
      primaryLabel: copy.bootstrapContinueAction,
      secondaryLabel: copy.bootstrapUseOfflineAction,
    );
  }

  return switch (state) {
    ApScreenInitial<IdentityBootstrapReady>() => _BootstrapLaunchPresentation(
      visualState: _BootstrapVisualState.idle,
      title: copy.bootstrapDefaultTitle,
      message: copy.bootstrapDefaultMessage,
      statusTitle: copy.bootstrapReadyLabel,
      statusDetail: copy.bootstrapReadyDetail,
      tone: ApTrustStatusTone.success,
      statusIcon: Icons.check_rounded,
      primaryLabel: copy.bootstrapContinueAction,
      secondaryLabel: copy.bootstrapUseOfflineAction,
    ),
    ApScreenLoading<IdentityBootstrapReady>() => _BootstrapLaunchPresentation(
      visualState: _BootstrapVisualState.loading,
      title: copy.bootstrapLoadingTitle,
      message: copy.bootstrapLoadingMessage,
      statusTitle: copy.bootstrapLoadingLabel,
      statusDetail: copy.bootstrapLoadingDetail,
      tone: ApTrustStatusTone.loading,
      statusIcon: null,
      primaryLabel: copy.bootstrapLoadingAction,
      secondaryLabel: copy.bootstrapStopAction,
    ),
    ApScreenContent<IdentityBootstrapReady>() => _BootstrapLaunchPresentation(
      visualState: _BootstrapVisualState.success,
      title: copy.bootstrapSuccessTitle,
      message: copy.bootstrapSuccessMessage,
      statusTitle: copy.bootstrapCompleteLabel,
      statusDetail: copy.bootstrapCompleteDetail,
      tone: ApTrustStatusTone.success,
      statusIcon: Icons.check_rounded,
      primaryLabel: copy.bootstrapContinueAction,
      secondaryLabel: copy.bootstrapUseOfflineAction,
    ),
    ApScreenRecoverableError<IdentityBootstrapReady>() =>
      _BootstrapLaunchPresentation(
        visualState: _BootstrapVisualState.recoverable,
        title: copy.bootstrapRecoverableTitle,
        message: copy.bootstrapRecoverableMessage,
        statusTitle: copy.bootstrapRecoverableLabel,
        statusDetail: copy.bootstrapNoChangeDetail,
        tone: ApTrustStatusTone.warning,
        statusIcon: Icons.refresh_rounded,
        primaryLabel: copy.retryAction,
        secondaryLabel: copy.bootstrapUseOfflineShortAction,
      ),
    ApScreenBlockingError<IdentityBootstrapReady>() ||
    ApScreenPermissionRequired<IdentityBootstrapReady>() ||
    ApScreenPermissionDenied<IdentityBootstrapReady>() =>
      _BootstrapLaunchPresentation(
        visualState: _BootstrapVisualState.blocking,
        title: copy.bootstrapBlockingTitle,
        message: copy.bootstrapBlockingMessage,
        statusTitle: copy.bootstrapBlockingLabel,
        statusDetail: copy.bootstrapNoChangeDetail,
        tone: ApTrustStatusTone.error,
        statusIcon: Icons.priority_high_rounded,
        primaryLabel: copy.retryAction,
        secondaryLabel: copy.backAction,
      ),
    ApScreenOfflineWithCache<IdentityBootstrapReady>() ||
    ApScreenOfflineWithoutCache<IdentityBootstrapReady>() =>
      _BootstrapLaunchPresentation(
        visualState: _BootstrapVisualState.offline,
        title: copy.bootstrapOfflineTitle,
        message: copy.bootstrapOfflineMessage,
        statusTitle: copy.bootstrapOfflineLabel,
        statusDetail: copy.bootstrapOfflineUnsentDetail,
        tone: ApTrustStatusTone.warning,
        statusIcon: Icons.bolt_rounded,
        primaryLabel: copy.bootstrapReconnectAction,
        secondaryLabel: copy.bootstrapUseOfflineAction,
      ),
    ApScreenSessionExpired<IdentityBootstrapReady>() =>
      _BootstrapLaunchPresentation(
        visualState: _BootstrapVisualState.sessionExpired,
        title: copy.bootstrapSignedOutTitle,
        message: copy.bootstrapSignedOutMessage,
        statusTitle: copy.bootstrapSignedOutLabel,
        statusDetail: copy.bootstrapUnsentDetail,
        tone: ApTrustStatusTone.error,
        statusIcon: Icons.priority_high_rounded,
        primaryLabel: copy.signInAgainAction,
        secondaryLabel: copy.backAction,
      ),
    ApScreenReadOnly<IdentityBootstrapReady>() => _BootstrapLaunchPresentation(
      visualState: _BootstrapVisualState.readOnly,
      title: copy.bootstrapReadOnlyTitle,
      message: copy.bootstrapReadOnlyMessage,
      statusTitle: copy.bootstrapReadOnlyLabel,
      statusDetail: copy.bootstrapReadOnlyDetail,
      tone: ApTrustStatusTone.neutral,
      statusIcon: Icons.info_rounded,
      primaryLabel: copy.bootstrapContinueViewingAction,
      secondaryLabel: copy.backAction,
    ),
    ApScreenEmpty<IdentityBootstrapReady>() => _BootstrapLaunchPresentation(
      visualState: _BootstrapVisualState.idle,
      title: copy.bootstrapDefaultTitle,
      message: copy.bootstrapDefaultMessage,
      statusTitle: copy.bootstrapReadyLabel,
      statusDetail: copy.bootstrapReadyDetail,
      tone: ApTrustStatusTone.success,
      statusIcon: Icons.check_rounded,
      primaryLabel: copy.bootstrapContinueAction,
      secondaryLabel: copy.bootstrapUseOfflineAction,
    ),
  };
}

final class _BootstrapPortal extends StatelessWidget {
  const _BootstrapPortal({
    required this.semanticLabel,
    required this.visualState,
    required this.expanded,
  });

  final String semanticLabel;
  final _BootstrapVisualState visualState;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final _PortalGeometry geometry = _PortalGeometry(
      expanded: expanded,
      largeText: visualState == _BootstrapVisualState.largeText,
    );
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          height: geometry.stageHeight,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) =>
                OverflowBox(
                  minWidth: constraints.maxWidth + 40,
                  maxWidth: constraints.maxWidth + 40,
                  minHeight: geometry.stageHeight,
                  maxHeight: geometry.stageHeight,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      _PortalGlow(geometry: geometry, visualState: visualState),
                      _PortalStageRing(
                        geometry: geometry,
                        visualState: visualState,
                      ),
                      _PortalCards(
                        geometry: geometry,
                        visualState: visualState,
                        semanticLabel: semanticLabel,
                      ),
                      _PortalOrbit(
                        geometry: geometry,
                        visualState: visualState,
                      ),
                      _PortalSparks(
                        stageWidth: constraints.maxWidth + 40,
                        geometry: geometry,
                        visualState: visualState,
                      ),
                      if (_badgeIconFor(visualState) case final IconData icon)
                        Transform.translate(
                          offset: Offset(
                            geometry.cardWidth * 0.76,
                            geometry.cardHeight * 0.56,
                          ),
                          child: _PortalStateBadge(
                            icon: icon,
                            visualState: visualState,
                          ),
                        ),
                    ],
                  ),
                ),
          ),
        ),
      ),
    );
  }
}

final class _PortalGeometry {
  const _PortalGeometry({required this.expanded, required this.largeText});

  final bool expanded;
  final bool largeText;

  double get stageHeight =>
      largeText ? (expanded ? 270 : 202) : (expanded ? 330 : 244);
  double get cardWidth =>
      largeText ? (expanded ? 136 : 106) : (expanded ? 156 : 126);
  double get cardHeight =>
      largeText ? (expanded ? 170 : 134) : (expanded ? 196 : 158);
  double get logoWidth =>
      largeText ? (expanded ? 90 : 72) : (expanded ? 104 : 84);
  double get glowSize =>
      largeText ? (expanded ? 270 : 198) : (expanded ? 310 : 238);
  double get ringSize =>
      largeText ? (expanded ? 210 : 154) : (expanded ? 230 : 184);
  Size get orbitSize => largeText
      ? Size(expanded ? 240 : 190, expanded ? 124 : 98)
      : Size(expanded ? 290 : 224, expanded ? 150 : 116);
}

final class _PortalGlow extends StatelessWidget {
  const _PortalGlow({required this.geometry, required this.visualState});

  final _PortalGeometry geometry;
  final _BootstrapVisualState visualState;

  @override
  Widget build(BuildContext context) {
    final Color halo = switch (visualState) {
      _BootstrapVisualState.recoverable ||
      _BootstrapVisualState.offline => ApColorTokens.orange,
      _BootstrapVisualState.sessionExpired => ApColorTokens.blue,
      _ => ApColorTokens.teal,
    };
    return SizedBox.square(
      dimension: geometry.glowSize,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(0, -0.16),
            colors: <Color>[
              ApColorTokens.surface,
              ApColorTokens.surface,
              halo.withValues(alpha: 0.12),
              halo.withValues(alpha: 0),
            ],
            stops: const <double>[0, 0.36, 0.49, 0.7],
          ),
        ),
      ),
    );
  }
}

final class _PortalStageRing extends StatelessWidget {
  const _PortalStageRing({required this.geometry, required this.visualState});

  final _PortalGeometry geometry;
  final _BootstrapVisualState visualState;

  @override
  Widget build(BuildContext context) {
    final bool success = visualState == _BootstrapVisualState.success;
    return SizedBox.square(
      dimension: geometry.ringSize,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: ApColorTokens.teal.withValues(alpha: success ? 0.38 : 0.24),
            width: success ? 2 : 1,
          ),
          boxShadow: success
              ? <BoxShadow>[
                  BoxShadow(
                    color: ApColorTokens.teal.withValues(alpha: 0.06),
                    spreadRadius: 16,
                  ),
                ]
              : const <BoxShadow>[],
        ),
      ),
    );
  }
}

final class _PortalCards extends StatelessWidget {
  const _PortalCards({
    required this.geometry,
    required this.visualState,
    required this.semanticLabel,
  });

  final _PortalGeometry geometry;
  final _BootstrapVisualState visualState;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final _CardTransform back = _backTransformFor(visualState);
    final _CardTransform middle = _middleTransformFor(visualState);
    final double saturation = switch (visualState) {
      _BootstrapVisualState.blocking => 0.45,
      _BootstrapVisualState.sessionExpired => 0.58,
      _BootstrapVisualState.readOnly => 0.62,
      _ => 1,
    };
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        _PortalCard(
          geometry: geometry,
          transform: back,
          saturation: saturation,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              ApColorTokens.navy,
              Color.alphaBlend(
                ApColorTokens.blue.withValues(alpha: 0.28),
                ApColorTokens.navy,
              ),
            ],
          ),
        ),
        _PortalCard(
          geometry: geometry,
          transform: middle,
          saturation: saturation,
          shadowBlurRadius: 36,
          shadowOffset: const Offset(0, 18),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[ApColorTokens.teal, ApColorTokens.blue],
          ),
        ),
        _PortalCard(
          geometry: geometry,
          transform: _CardTransform(
            offset: Offset(
              0,
              visualState == _BootstrapVisualState.loading ? -10 : 0,
            ),
            angleDegrees: 0,
          ),
          saturation: switch (visualState) {
            _BootstrapVisualState.blocking => 0.72,
            _BootstrapVisualState.sessionExpired => 0.58,
            _ => 1,
          },
          color: ApColorTokens.surface,
          border: Border.all(
            color: ApColorTokens.border.withValues(alpha: 0.9),
          ),
          shadowColor: visualState == _BootstrapVisualState.success
              ? ApColorTokens.teal.withValues(alpha: 0.28)
              : visualState == _BootstrapVisualState.blocking
              ? ApColorTokens.ink.withValues(alpha: 0.14)
              : ApColorTokens.ink.withValues(alpha: 0.18),
          shadowBlurRadius: switch (visualState) {
            _BootstrapVisualState.success => 62,
            _BootstrapVisualState.blocking => 40,
            _ => 50,
          },
          shadowOffset: switch (visualState) {
            _BootstrapVisualState.success => const Offset(0, 24),
            _BootstrapVisualState.blocking => const Offset(0, 18),
            _ => const Offset(0, 22),
          },
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              SizedBox(
                width: geometry.logoWidth,
                child: ApLogo(
                  variant: ApLogoVariant.verticalLockup,
                  semanticLabel: semanticLabel,
                ),
              ),
              if (visualState == _BootstrapVisualState.readOnly)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[
                          ApColorTokens.surface.withValues(alpha: 0.08),
                          ApColorTokens.navy.withValues(alpha: 0.08),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

final class _CardTransform {
  const _CardTransform({required this.offset, required this.angleDegrees});

  final Offset offset;
  final double angleDegrees;
}

_CardTransform _backTransformFor(_BootstrapVisualState state) =>
    switch (state) {
      _BootstrapVisualState.loading => const _CardTransform(
        offset: Offset(-52, 8),
        angleDegrees: -13,
      ),
      _BootstrapVisualState.success || _BootstrapVisualState.reducedMotion =>
        const _CardTransform(offset: Offset(-18, 5), angleDegrees: -5),
      _BootstrapVisualState.blocking => const _CardTransform(
        offset: Offset(-14, 8),
        angleDegrees: -3,
      ),
      _BootstrapVisualState.offline => const _CardTransform(
        offset: Offset(-38, 7),
        angleDegrees: -10,
      ),
      _ => const _CardTransform(offset: Offset(-26, 2), angleDegrees: -9),
    };

_CardTransform _middleTransformFor(_BootstrapVisualState state) =>
    switch (state) {
      _BootstrapVisualState.loading => const _CardTransform(
        offset: Offset(52, 8),
        angleDegrees: 12,
      ),
      _BootstrapVisualState.success || _BootstrapVisualState.reducedMotion =>
        const _CardTransform(offset: Offset(18, 5), angleDegrees: 5),
      _BootstrapVisualState.recoverable => const _CardTransform(
        offset: Offset(44, 15),
        angleDegrees: 14,
      ),
      _BootstrapVisualState.blocking => const _CardTransform(
        offset: Offset(14, 8),
        angleDegrees: 3,
      ),
      _BootstrapVisualState.offline => const _CardTransform(
        offset: Offset(38, 7),
        angleDegrees: 10,
      ),
      _ => const _CardTransform(offset: Offset(25, 4), angleDegrees: 8),
    };

final class _PortalCard extends StatelessWidget {
  const _PortalCard({
    required this.geometry,
    required this.transform,
    required this.saturation,
    this.gradient,
    this.color,
    this.border,
    this.shadowColor,
    this.shadowBlurRadius = 48,
    this.shadowOffset = const Offset(0, 24),
    this.child,
  });

  final _PortalGeometry geometry;
  final _CardTransform transform;
  final double saturation;
  final Gradient? gradient;
  final Color? color;
  final BoxBorder? border;
  final Color? shadowColor;
  final double shadowBlurRadius;
  final Offset shadowOffset;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    Widget card = Container(
      width: geometry.cardWidth,
      height: geometry.cardHeight,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color,
        gradient: gradient,
        border: border,
        borderRadius: BorderRadius.circular(25),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: shadowColor ?? ApColorTokens.navy.withValues(alpha: 0.18),
            blurRadius: shadowBlurRadius,
            offset: shadowOffset,
          ),
        ],
      ),
      child: child,
    );
    if (saturation < 1) {
      card = ColorFiltered(
        colorFilter: ColorFilter.matrix(_saturationMatrix(saturation)),
        child: card,
      );
    }
    return ApMotionTransform(
      offset: Offset(
        transform.offset.dx / geometry.cardWidth,
        transform.offset.dy / geometry.cardHeight,
      ),
      turns: transform.angleDegrees / 360,
      duration: ApMotionTokens.component,
      child: card,
    );
  }
}

List<double> _saturationMatrix(double saturation) {
  final double inverse = 1 - saturation;
  final double red = 0.213 * inverse;
  final double green = 0.715 * inverse;
  final double blue = 0.072 * inverse;
  return <double>[
    red + saturation,
    green,
    blue,
    0,
    0,
    red,
    green + saturation,
    blue,
    0,
    0,
    red,
    green,
    blue + saturation,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];
}

final class _PortalOrbit extends StatelessWidget {
  const _PortalOrbit({required this.geometry, required this.visualState});

  final _PortalGeometry geometry;
  final _BootstrapVisualState visualState;

  @override
  Widget build(BuildContext context) {
    if (visualState == _BootstrapVisualState.blocking) {
      return Transform.rotate(
        angle: math.pi / 4,
        child: Container(
          width: 190,
          height: 190,
          decoration: BoxDecoration(
            border: Border.all(
              color: ApColorTokens.coral.withValues(alpha: 0.25),
              width: 2,
            ),
            borderRadius: BorderRadius.circular(32),
          ),
        ),
      );
    }
    final Size size = visualState == _BootstrapVisualState.sessionExpired
        ? const Size(196, 196)
        : geometry.orbitSize;
    final bool dashed =
        visualState == _BootstrapVisualState.loading ||
        visualState == _BootstrapVisualState.recoverable ||
        visualState == _BootstrapVisualState.offline ||
        visualState == _BootstrapVisualState.readOnly;
    final Color color = switch (visualState) {
      _BootstrapVisualState.loading => ApColorTokens.teal.withValues(
        alpha: 0.48,
      ),
      _BootstrapVisualState.recoverable || _BootstrapVisualState.offline =>
        ApColorTokens.orange.withValues(alpha: 0.5),
      _BootstrapVisualState.sessionExpired => ApColorTokens.navy.withValues(
        alpha: 0.2,
      ),
      _BootstrapVisualState.readOnly => ApColorTokens.navy.withValues(
        alpha: 0.16,
      ),
      _ => ApColorTokens.navy.withValues(alpha: 0.12),
    };
    Widget orbit = CustomPaint(
      size: size,
      painter: _EllipseBorderPainter(
        color: color,
        strokeWidth:
            visualState == _BootstrapVisualState.offline ||
                visualState == _BootstrapVisualState.readOnly ||
                visualState == _BootstrapVisualState.sessionExpired
            ? 2
            : 1,
        dashed: dashed,
        dotted: visualState == _BootstrapVisualState.readOnly,
      ),
    );
    if (visualState != _BootstrapVisualState.reducedMotion &&
        visualState != _BootstrapVisualState.sessionExpired) {
      orbit = Transform.rotate(angle: -8 * math.pi / 180, child: orbit);
    }
    return orbit;
  }
}

final class _EllipseBorderPainter extends CustomPainter {
  const _EllipseBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.dashed,
    required this.dotted,
  });

  final Color color;
  final double strokeWidth;
  final bool dashed;
  final bool dotted;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = dotted ? StrokeCap.round : StrokeCap.butt;
    final Rect rect = Offset.zero & size;
    if (!dashed) {
      canvas.drawOval(rect.deflate(strokeWidth / 2), paint);
      return;
    }
    final Path path = Path()..addOval(rect.deflate(strokeWidth / 2));
    final double segment = dotted ? 1 : 8;
    final double gap = dotted ? 5 : 5;
    for (final metric in path.computeMetrics()) {
      double start = 0;
      while (start < metric.length) {
        canvas.drawPath(
          metric.extractPath(start, math.min(start + segment, metric.length)),
          paint,
        );
        start += segment + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_EllipseBorderPainter oldDelegate) =>
      color != oldDelegate.color ||
      strokeWidth != oldDelegate.strokeWidth ||
      dashed != oldDelegate.dashed ||
      dotted != oldDelegate.dotted;
}

final class _PortalSparks extends StatelessWidget {
  const _PortalSparks({
    required this.stageWidth,
    required this.geometry,
    required this.visualState,
  });

  final double stageWidth;
  final _PortalGeometry geometry;
  final _BootstrapVisualState visualState;

  @override
  Widget build(BuildContext context) {
    final double opacity =
        visualState == _BootstrapVisualState.blocking ||
            visualState == _BootstrapVisualState.sessionExpired
        ? 0.18
        : visualState == _BootstrapVisualState.reducedMotion
        ? 0.45
        : 1;
    return SizedBox(
      width: stageWidth,
      height: geometry.stageHeight,
      child: Stack(
        children: <Widget>[
          Positioned(
            top: 44,
            right: 78,
            child: _PortalSpark(
              size: 9,
              color: ApColorTokens.orange,
              opacity: opacity,
            ),
          ),
          Positioned(
            bottom: 48,
            left: 76,
            child: _PortalSpark(
              size: 7,
              color: ApColorTokens.coral,
              opacity: opacity,
            ),
          ),
          Positioned(
            top: 82,
            left: 64,
            child: _PortalSpark(
              size: 6,
              color: ApColorTokens.purple,
              opacity: opacity,
            ),
          ),
        ],
      ),
    );
  }
}

final class _PortalSpark extends StatelessWidget {
  const _PortalSpark({
    required this.size,
    required this.color,
    required this.opacity,
  });

  final double size;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: opacity,
    child: Transform.rotate(
      angle: math.pi / 4,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    ),
  );
}

IconData? _badgeIconFor(_BootstrapVisualState state) => switch (state) {
  _BootstrapVisualState.success => Icons.check_rounded,
  _BootstrapVisualState.recoverable => Icons.refresh_rounded,
  _BootstrapVisualState.blocking => Icons.priority_high_rounded,
  _BootstrapVisualState.offline => Icons.bolt_rounded,
  _BootstrapVisualState.sessionExpired => Icons.schedule_rounded,
  _BootstrapVisualState.readOnly => Icons.visibility_outlined,
  _BootstrapVisualState.idle ||
  _BootstrapVisualState.loading ||
  _BootstrapVisualState.reducedMotion ||
  _BootstrapVisualState.largeText => null,
};

final class _PortalStateBadge extends StatelessWidget {
  const _PortalStateBadge({required this.icon, required this.visualState});

  final IconData icon;
  final _BootstrapVisualState visualState;

  @override
  Widget build(BuildContext context) {
    final Color background = switch (visualState) {
      _BootstrapVisualState.recoverable ||
      _BootstrapVisualState.offline => ApColorTokens.orange,
      _BootstrapVisualState.blocking ||
      _BootstrapVisualState.sessionExpired => ApColorTokens.coral,
      _BootstrapVisualState.readOnly => ApColorTokens.navy,
      _ => ApColorTokens.teal,
    };
    final Color foreground =
        visualState == _BootstrapVisualState.recoverable ||
            visualState == _BootstrapVisualState.offline
        ? ApColorTokens.navy
        : ApColorTokens.surface;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: Border.all(color: ApColorTokens.surface, width: 5),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ApColorTokens.ink.withValues(alpha: 0.16),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Icon(icon, color: foreground, size: 20),
    );
  }
}
