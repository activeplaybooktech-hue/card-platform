import 'package:flutter/material.dart';

import 'actions.dart';
import 'layout.dart';
import 'tokens.dart';

enum ApTrustStatusTone { success, loading, warning, error, neutral }

final class ApTrustLaunchShell extends StatelessWidget {
  const ApTrustLaunchShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ApColorTokens.canvas,
    body: DecoratedBox(
      key: const ValueKey<String>('ap-trust-launch-background'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const <double>[0, 0.62, 1],
          colors: <Color>[
            ApColorTokens.surface,
            Color.alphaBlend(
              ApColorTokens.blue.withValues(alpha: 0.018),
              ApColorTokens.surface,
            ),
            ApColorTokens.canvas,
          ],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints viewport) {
            final ApAdaptiveLayout layout = ApAdaptiveLayout.fromWidth(
              viewport.maxWidth,
            );
            final EdgeInsets padding = EdgeInsets.fromLTRB(
              layout.horizontalPadding,
              layout.verticalPadding,
              layout.horizontalPadding,
              layout.verticalPadding,
            );
            final double contentMinHeight =
                viewport.maxHeight - padding.vertical;
            return SizedBox(
              width: viewport.maxWidth,
              height: viewport.maxHeight,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: <Widget>[
                  Positioned(
                    top: 66,
                    right: -110,
                    child: _ApLaunchGlow(
                      size: 210,
                      color: ApColorTokens.teal,
                      opacity: 0.14,
                    ),
                  ),
                  Positioned(
                    top: 247,
                    left: -130,
                    child: _ApLaunchGlow(
                      size: 220,
                      color: ApColorTokens.blue,
                      opacity: 0.11,
                    ),
                  ),
                  SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: viewport.maxHeight,
                      ),
                      child: Padding(
                        padding: padding,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: ConstrainedBox(
                            key: const ValueKey<String>(
                              'ap-trust-launch-content-rail',
                            ),
                            constraints: BoxConstraints(
                              maxWidth: layout.trustContentMaxWidth,
                              minHeight: contentMinHeight < 0
                                  ? 0
                                  : contentMinHeight,
                            ),
                            child: child,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
}

final class _ApLaunchGlow extends StatelessWidget {
  const _ApLaunchGlow({
    required this.size,
    required this.color,
    required this.opacity,
  });

  final double size;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[
              color.withValues(alpha: opacity),
              color.withValues(alpha: 0),
            ],
            stops: const <double>[0, 0.7],
          ),
        ),
      ),
    ),
  );
}

final class ApTrustLaunchHeader extends StatelessWidget {
  const ApTrustLaunchHeader({
    required this.brandLabel,
    required this.statusLabel,
    super.key,
  });

  final String brandLabel;
  final String statusLabel;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Widget brand = Text(
          brandLabel,
          style: TextStyle(
            color: ApColorTokens.navy,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.44,
          ),
        );
        final bool stackItems =
            MediaQuery.textScalerOf(context).scale(12) >= 15.6 ||
            constraints.maxWidth < 300;
        final Widget statusText = Text(
          statusLabel,
          style: TextStyle(
            color: ApColorTokens.softInk,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        );
        final Widget layout = stackItems
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  brand,
                  const SizedBox(height: ApSpacing.cardSmall / 2),
                  Row(
                    children: <Widget>[
                      const _ApTrustStatusDot(),
                      const SizedBox(width: 7),
                      Expanded(child: statusText),
                    ],
                  ),
                ],
              )
            : Row(
                children: <Widget>[
                  Expanded(child: brand),
                  const SizedBox(width: ApSpacing.cardSmall),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const _ApTrustStatusDot(),
                      const SizedBox(width: 7),
                      statusText,
                    ],
                  ),
                ],
              );
        return Semantics(
          container: true,
          label: '$brandLabel. $statusLabel',
          child: ExcludeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: SizedBox(width: double.infinity, child: layout),
            ),
          ),
        );
      },
    );
  }
}

final class ApTrustLaunchCopy extends StatelessWidget {
  const ApTrustLaunchCopy({
    required this.overline,
    required this.title,
    required this.message,
    this.largeText = false,
    super.key,
  });

  final String overline;
  final String title;
  final String message;
  final bool largeText;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool spacious = constraints.maxWidth >= ApBreakpoints.compact;
        return Column(
          children: <Widget>[
            Text(
              overline,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ApColorTokens.teal,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.08,
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ApColorTokens.navy,
                  fontSize: largeText ? 34 : (spacious ? 36 : 27),
                  fontWeight: FontWeight.w800,
                  height: 1.18,
                  letterSpacing: largeText ? -0.85 : (spacious ? -0.9 : -0.68),
                ),
              ),
            ),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ApLayoutTokens.readableMaxWidth,
              ),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ApColorTokens.softInk,
                  fontSize: largeText ? 20 : 15,
                  height: 1.55,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

final class ApTrustLaunchFootnote extends StatelessWidget {
  const ApTrustLaunchFootnote({
    required this.message,
    this.largeText = false,
    super.key,
  });

  final String message;
  final bool largeText;

  @override
  Widget build(BuildContext context) => Text(
    message,
    textAlign: TextAlign.center,
    style: TextStyle(
      color: ApColorTokens.softInk,
      fontSize: largeText ? 16 : 12,
    ),
  );
}

final class _ApTrustStatusDot extends StatelessWidget {
  const _ApTrustStatusDot();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 18,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: ApColorTokens.teal.withValues(alpha: 0.11),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: SizedBox.square(
          dimension: 8,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: ApColorTokens.teal,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    ),
  );
}

final class ApTrustStatusCard extends StatelessWidget {
  const ApTrustStatusCard({
    required this.title,
    required this.detail,
    required this.tone,
    required this.semanticLabel,
    this.icon,
    this.largeText = false,
    super.key,
  });

  final String title;
  final String detail;
  final ApTrustStatusTone tone;
  final String semanticLabel;
  final IconData? icon;
  final bool largeText;

  @override
  Widget build(BuildContext context) {
    final _ApTrustToneStyle style = _ApTrustToneStyle.from(tone);
    return Semantics(
      container: true,
      liveRegion: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: style.background,
            border: Border.all(color: style.border),
            borderRadius: BorderRadius.circular(18),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: ApColorTokens.ink.withValues(alpha: 0.06),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: <Widget>[
                _ApTrustStatusIcon(tone: tone, icon: icon, style: style),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: TextStyle(
                          color: ApColorTokens.ink,
                          fontSize: largeText ? 18 : 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        detail,
                        style: TextStyle(
                          color: ApColorTokens.softInk,
                          fontSize: largeText ? 16 : 12,
                          height: 1.4,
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
}

final class _ApTrustStatusIcon extends StatelessWidget {
  const _ApTrustStatusIcon({
    required this.tone,
    required this.icon,
    required this.style,
  });

  final ApTrustStatusTone tone;
  final IconData? icon;
  final _ApTrustToneStyle style;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 38,
    child: tone == ApTrustStatusTone.loading
        ? CircularProgressIndicator(
            color: ApColorTokens.teal,
            backgroundColor: ApColorTokens.border,
            strokeWidth: 3,
          )
        : DecoratedBox(
            decoration: BoxDecoration(
              color: style.iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon ?? Icons.info_outline_rounded,
              color: style.iconForeground,
              size: 20,
            ),
          ),
  );
}

final class ApTrustLaunchActions extends StatelessWidget {
  const ApTrustLaunchActions({
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.onSecondary,
    this.onPrimary,
    super.key,
  });

  final String primaryLabel;
  final String secondaryLabel;
  final VoidCallback? onPrimary;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(ApRadius.button),
          boxShadow: onPrimary == null
              ? const <BoxShadow>[]
              : <BoxShadow>[
                  BoxShadow(
                    color: ApColorTokens.navy.withValues(alpha: 0.12),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: SizedBox(
          height: 54,
          child: ApPrimaryButton(label: primaryLabel, onPressed: onPrimary),
        ),
      ),
      const SizedBox(height: 10),
      SizedBox(
        height: 44,
        child: ApTertiaryButton(label: secondaryLabel, onPressed: onSecondary),
      ),
    ],
  );
}

final class _ApTrustToneStyle {
  const _ApTrustToneStyle({
    required this.background,
    required this.border,
    required this.iconBackground,
    required this.iconForeground,
  });

  factory _ApTrustToneStyle.from(ApTrustStatusTone tone) => switch (tone) {
    ApTrustStatusTone.success || ApTrustStatusTone.loading => _ApTrustToneStyle(
      background: ApColorTokens.surface.withValues(alpha: 0.96),
      border: ApColorTokens.teal.withValues(alpha: 0.28),
      iconBackground: ApColorTokens.teal.withValues(alpha: 0.1),
      iconForeground: const Color(0xFF007D79),
    ),
    ApTrustStatusTone.warning => _ApTrustToneStyle(
      background: Color.alphaBlend(
        ApColorTokens.orange.withValues(alpha: 0.065),
        ApColorTokens.surface,
      ),
      border: ApColorTokens.orange.withValues(alpha: 0.42),
      iconBackground: ApColorTokens.orange.withValues(alpha: 0.12),
      iconForeground: const Color(0xFF8A5A00),
    ),
    ApTrustStatusTone.error => _ApTrustToneStyle(
      background: Color.alphaBlend(
        ApColorTokens.coral.withValues(alpha: 0.045),
        ApColorTokens.surface,
      ),
      border: ApColorTokens.coral.withValues(alpha: 0.38),
      iconBackground: ApColorTokens.coral.withValues(alpha: 0.09),
      iconForeground: const Color(0xFFB8322C),
    ),
    ApTrustStatusTone.neutral => _ApTrustToneStyle(
      background: ApColorTokens.surface.withValues(alpha: 0.96),
      border: ApColorTokens.border,
      iconBackground: ApColorTokens.blue.withValues(alpha: 0.08),
      iconForeground: ApColorTokens.navy,
    ),
  };

  final Color background;
  final Color border;
  final Color iconBackground;
  final Color iconForeground;
}
