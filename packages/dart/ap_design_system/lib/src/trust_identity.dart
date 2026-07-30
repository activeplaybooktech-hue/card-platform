import 'package:flutter/material.dart';

import 'actions.dart';
import 'foundations.dart';
import 'layout.dart';
import 'tokens.dart';

/// Full-window Trust Layer shell for the authenticated Parent Home.
///
/// The ambient background belongs to the viewport while the readable rail
/// remains adaptive. Feature content must not create a centered phone canvas.
final class ApParentHomeShell extends StatelessWidget {
  const ApParentHomeShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ApColorTokens.canvas,
    body: DecoratedBox(
      key: const ValueKey<String>('ap-parent-home-background'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            ApColorTokens.warmCanvas,
            Color.alphaBlend(
              ApColorTokens.teal.withValues(alpha: 0.045),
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
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: viewport.maxHeight),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: layout.horizontalPadding,
                    vertical: layout.verticalPadding,
                  ),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      key: const ValueKey<String>(
                        'ap-parent-home-content-rail',
                      ),
                      constraints: BoxConstraints(
                        maxWidth: layout.contentMaxWidth,
                      ),
                      child: child,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

/// Explicit authenticated Parent Home header.
///
/// It has no back affordance because Parent Home is a root destination. The
/// supplied horizontal lockup and help action reflow naturally with text size.
final class ApParentHomeHeader extends StatelessWidget {
  const ApParentHomeHeader({
    required this.logoSemanticLabel,
    required this.helpLabel,
    this.onHelp,
    super.key,
  });

  final String logoSemanticLabel;
  final String helpLabel;
  final VoidCallback? onHelp;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final double actionSize = ApComponentTokens.buttonMinHeight;
      final bool reflow =
          constraints.maxWidth < ApLayoutTokens.mediumHorizontalPadding * 9 ||
          (constraints.maxWidth < ApBreakpoints.compact &&
              MediaQuery.textScalerOf(context).scale(1) >= 1.7);
      final Widget brand = Semantics(
        container: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: ApColorTokens.surface,
            borderRadius: BorderRadius.circular(ApRadius.button),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: ApColorTokens.ink.withValues(alpha: 0.05),
                blurRadius: ApSpacing.mobileMargin,
                offset: Offset(0, ApSpacing.cardSmall / 2),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ApSpacing.cardSmall / 2,
              vertical: ApSpacing.cardSmall / 4,
            ),
            child: SizedBox(
              height: ApComponentTokens.stateIconSize,
              width: ApLayoutTokens.readableMaxWidth / 4,
              child: ApLogo(
                variant: ApLogoVariant.horizontalLockup,
                semanticLabel: logoSemanticLabel,
              ),
            ),
          ),
        ),
      );
      final Widget help = ConstrainedBox(
        constraints: BoxConstraints(minHeight: actionSize),
        child: ApTertiaryButton(label: helpLabel, onPressed: onHelp),
      );
      if (reflow) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Align(alignment: Alignment.centerLeft, child: brand),
            const SizedBox(height: ApSpacing.cardSmall),
            Align(alignment: Alignment.centerRight, child: help),
          ],
        );
      }
      return Row(
        children: <Widget>[
          brand,
          const Spacer(),
          const SizedBox(width: ApSpacing.cardSmall),
          help,
        ],
      );
    },
  );
}

/// Full-window Trust Layer shell for adult identity entry and verification.
///
/// The viewport owns the background. Only the content rail is constrained so
/// tablet, web, and resizable windows never expose a fixed phone canvas.
final class ApTrustIdentityShell extends StatelessWidget {
  const ApTrustIdentityShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ApColorTokens.canvas,
    body: DecoratedBox(
      key: const ValueKey<String>('ap-trust-identity-background'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            ApColorTokens.surface,
            ApColorTokens.surface,
            ApColorTokens.canvas,
          ],
          stops: const <double>[0, 0.42, 1],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final ApAdaptiveLayout layout = ApAdaptiveLayout.fromWidth(
              constraints.maxWidth,
            );
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.symmetric(
                horizontal: layout.horizontalPadding,
                vertical: layout.verticalPadding,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  key: const ValueKey<String>('ap-trust-identity-content-rail'),
                  constraints: BoxConstraints(
                    minHeight:
                        constraints.maxHeight > layout.verticalPadding * 2
                        ? constraints.maxHeight - (layout.verticalPadding * 2)
                        : 0,
                    maxWidth: layout.trustContentMaxWidth,
                  ),
                  child: child,
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

/// Explicit adult identity header; it is not a universal configurable header.
final class ApTrustIdentityHeader extends StatelessWidget {
  const ApTrustIdentityHeader({
    required this.backSemanticLabel,
    required this.logoSemanticLabel,
    this.onBack,
    super.key,
  });

  final String backSemanticLabel;
  final String logoSemanticLabel;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final bool compact = constraints.maxWidth < ApBreakpoints.compact;
      final double actionSize = ApComponentTokens.buttonMinHeight;
      return SizedBox(
        height: actionSize,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Align(
              alignment: Alignment.centerLeft,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: ApColorTokens.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: ApColorTokens.border),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: ApColorTokens.ink.withValues(alpha: 0.06),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: SizedBox.square(
                  dimension: actionSize,
                  child: ApBackButton(
                    semanticLabel: backSemanticLabel,
                    onPressed: onBack,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: compact ? 146 : 168,
              child: ApLogo(
                variant: ApLogoVariant.horizontalLockup,
                semanticLabel: logoSemanticLabel,
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Explicit header for adult verification steps.
///
/// The mark remains centered independently of the flexible help label so the
/// header reflows without viewport-specific positioning.
final class ApTrustVerificationHeader extends StatelessWidget {
  const ApTrustVerificationHeader({
    required this.backSemanticLabel,
    required this.logoSemanticLabel,
    required this.helpLabel,
    this.onBack,
    this.onHelp,
    super.key,
  });

  final String backSemanticLabel;
  final String logoSemanticLabel;
  final String helpLabel;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;

  @override
  Widget build(BuildContext context) => _ApTrustMarkHeader(
    backSemanticLabel: backSemanticLabel,
    logoSemanticLabel: logoSemanticLabel,
    helpLabel: helpLabel,
    onBack: onBack,
    onHelp: onHelp,
  );
}

/// Explicit Trust Layer header for Household creation and setup.
///
/// It uses the supplied brand mark and the same adaptive action geometry as
/// verification without exposing verification semantics to Household callers.
final class ApTrustHouseholdHeader extends StatelessWidget {
  const ApTrustHouseholdHeader({
    required this.backSemanticLabel,
    required this.logoSemanticLabel,
    required this.helpLabel,
    this.onBack,
    this.onHelp,
    super.key,
  });

  final String backSemanticLabel;
  final String logoSemanticLabel;
  final String helpLabel;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;

  @override
  Widget build(BuildContext context) => _ApTrustMarkHeader(
    backSemanticLabel: backSemanticLabel,
    logoSemanticLabel: logoSemanticLabel,
    helpLabel: helpLabel,
    onBack: onBack,
    onHelp: onHelp,
  );
}

/// Explicit Trust Layer header for adult account and device security screens.
///
/// It shares the adaptive mark geometry while keeping the security surface
/// semantically distinct from Household setup and verification flows.
final class ApTrustSecurityHeader extends StatelessWidget {
  const ApTrustSecurityHeader({
    required this.backSemanticLabel,
    required this.logoSemanticLabel,
    required this.helpLabel,
    this.onBack,
    this.onHelp,
    super.key,
  });

  final String backSemanticLabel;
  final String logoSemanticLabel;
  final String helpLabel;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;

  @override
  Widget build(BuildContext context) => _ApTrustMarkHeader(
    backSemanticLabel: backSemanticLabel,
    logoSemanticLabel: logoSemanticLabel,
    helpLabel: helpLabel,
    onBack: onBack,
    onHelp: onHelp,
  );
}

/// Explicit Trust Layer header for adult application preferences.
///
/// Settings keep their own semantic boundary while reusing the approved,
/// adaptive brand-mark geometry. Product copy and preference behavior remain
/// owned by the calling feature.
final class ApTrustSettingsHeader extends StatelessWidget {
  const ApTrustSettingsHeader({
    required this.backSemanticLabel,
    required this.logoSemanticLabel,
    required this.helpLabel,
    this.onBack,
    this.onHelp,
    super.key,
  });

  final String backSemanticLabel;
  final String logoSemanticLabel;
  final String helpLabel;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;

  @override
  Widget build(BuildContext context) => _ApTrustMarkHeader(
    backSemanticLabel: backSemanticLabel,
    logoSemanticLabel: logoSemanticLabel,
    helpLabel: helpLabel,
    onBack: onBack,
    onHelp: onHelp,
  );
}

final class _ApTrustMarkHeader extends StatelessWidget {
  const _ApTrustMarkHeader({
    required this.backSemanticLabel,
    required this.logoSemanticLabel,
    required this.helpLabel,
    this.onBack,
    this.onHelp,
  });

  final String backSemanticLabel;
  final String logoSemanticLabel;
  final String helpLabel;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final double actionSize = ApComponentTokens.buttonMinHeight;
      final bool reflow =
          constraints.maxWidth < ApBreakpoints.compact &&
          MediaQuery.textScalerOf(context).scale(1) >= 1.7;
      final Widget back = DecoratedBox(
        decoration: BoxDecoration(
          color: ApColorTokens.surface,
          shape: BoxShape.circle,
          border: Border.all(color: ApColorTokens.border),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: ApColorTokens.ink.withValues(alpha: 0.06),
              blurRadius: ApSpacing.mobileMargin,
              offset: Offset(0, ApSpacing.cardSmall / 2),
            ),
          ],
        ),
        child: SizedBox.square(
          dimension: actionSize,
          child: ApBackButton(
            semanticLabel: backSemanticLabel,
            onPressed: onBack,
          ),
        ),
      );
      final Widget mark = ApLogo(
        variant: ApLogoVariant.mark,
        semanticLabel: logoSemanticLabel,
        height: ApComponentTokens.stateIconSize,
      );
      final Widget help = ConstrainedBox(
        constraints: BoxConstraints(minHeight: actionSize),
        child: ApTertiaryButton(label: helpLabel, onPressed: onHelp),
      );

      if (reflow) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                back,
                const SizedBox(width: ApSpacing.cardSmall),
                Expanded(
                  child: Align(alignment: Alignment.centerRight, child: help),
                ),
              ],
            ),
            const SizedBox(height: ApSpacing.cardSmall),
            Center(child: mark),
          ],
        );
      }

      return SizedBox(
        height: actionSize,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Align(alignment: Alignment.centerLeft, child: back),
            mark,
            Align(alignment: Alignment.centerRight, child: help),
          ],
        ),
      );
    },
  );
}

/// Explicit account-recovery header using the approved horizontal lockup.
///
/// At large text sizes the actions and lockup reflow to separate rows instead
/// of colliding. This remains a Trust Layer header, not a universal app bar.
final class ApTrustRecoveryHeader extends StatelessWidget {
  const ApTrustRecoveryHeader({
    required this.backSemanticLabel,
    required this.logoSemanticLabel,
    required this.helpLabel,
    this.onBack,
    this.onHelp,
    super.key,
  });

  final String backSemanticLabel;
  final String logoSemanticLabel;
  final String helpLabel;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;

  @override
  Widget build(BuildContext context) => _ApTrustHorizontalHeader(
    backSemanticLabel: backSemanticLabel,
    logoSemanticLabel: logoSemanticLabel,
    helpLabel: helpLabel,
    onBack: onBack,
    onHelp: onHelp,
  );
}

/// Explicit Trust Layer header for data-use and consent explanations.
///
/// This shares only the approved horizontal-lockup layout primitive with the
/// recovery header. Product copy and screen behavior remain caller-owned.
final class ApTrustDataHeader extends StatelessWidget {
  const ApTrustDataHeader({
    required this.backSemanticLabel,
    required this.logoSemanticLabel,
    required this.helpLabel,
    this.onBack,
    this.onHelp,
    super.key,
  });

  final String backSemanticLabel;
  final String logoSemanticLabel;
  final String helpLabel;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;

  @override
  Widget build(BuildContext context) => _ApTrustHorizontalHeader(
    backSemanticLabel: backSemanticLabel,
    logoSemanticLabel: logoSemanticLabel,
    helpLabel: helpLabel,
    onBack: onBack,
    onHelp: onHelp,
  );
}

final class _ApTrustHorizontalHeader extends StatelessWidget {
  const _ApTrustHorizontalHeader({
    required this.backSemanticLabel,
    required this.logoSemanticLabel,
    required this.helpLabel,
    this.onBack,
    this.onHelp,
  });

  final String backSemanticLabel;
  final String logoSemanticLabel;
  final String helpLabel;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final double actionSize = ApComponentTokens.buttonMinHeight;
      final bool reflow =
          constraints.maxWidth < ApBreakpoints.compact &&
          MediaQuery.textScalerOf(context).scale(1) >= 1.7;
      final Widget back = DecoratedBox(
        decoration: BoxDecoration(
          color: ApColorTokens.surface,
          shape: BoxShape.circle,
          border: Border.all(color: ApColorTokens.border),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: ApColorTokens.ink.withValues(alpha: 0.06),
              blurRadius: ApSpacing.mobileMargin,
              offset: Offset(0, ApSpacing.cardSmall / 2),
            ),
          ],
        ),
        child: SizedBox.square(
          dimension: actionSize,
          child: ApBackButton(
            semanticLabel: backSemanticLabel,
            onPressed: onBack,
          ),
        ),
      );
      final Widget logo = ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 164),
        child: ApLogo(
          variant: ApLogoVariant.horizontalLockup,
          semanticLabel: logoSemanticLabel,
        ),
      );
      final Widget help = ConstrainedBox(
        constraints: BoxConstraints(minHeight: actionSize),
        child: ApTertiaryButton(label: helpLabel, onPressed: onHelp),
      );

      if (reflow) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                back,
                const SizedBox(width: ApSpacing.cardSmall),
                Expanded(
                  child: Align(alignment: Alignment.centerRight, child: help),
                ),
              ],
            ),
            const SizedBox(height: ApSpacing.cardSmall),
            Center(child: logo),
          ],
        );
      }

      return SizedBox(
        height: actionSize,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Align(alignment: Alignment.centerLeft, child: back),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: actionSize * 2),
              child: logo,
            ),
            Align(alignment: Alignment.centerRight, child: help),
          ],
        ),
      );
    },
  );
}

final class ApTrustIdentityCopy extends StatelessWidget {
  const ApTrustIdentityCopy({
    required this.overline,
    required this.title,
    required this.message,
    super.key,
  });

  final String overline;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: Column(
      children: <Widget>[
        Text(
          overline,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: ApColorTokens.teal,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: ApColorTokens.navy,
              fontSize: 30,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: ApColorTokens.softInk),
        ),
      ],
    ),
  );
}

final class ApTrustIdentityFormSurface extends StatelessWidget {
  const ApTrustIdentityFormSurface({
    required this.child,
    this.padding,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ApColorTokens.surface,
      borderRadius: BorderRadius.circular(ApRadius.card),
      border: Border.all(color: ApColorTokens.border),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: ApColorTokens.navy.withValues(alpha: 0.08),
          blurRadius: 32,
          offset: const Offset(0, 16),
        ),
      ],
    ),
    child: Padding(
      padding: padding ?? const EdgeInsets.all(ApSpacing.cardLarge),
      child: child,
    ),
  );
}
