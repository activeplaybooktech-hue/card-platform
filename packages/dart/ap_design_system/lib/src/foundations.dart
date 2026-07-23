import 'package:flutter/material.dart';

import 'tokens.dart';

abstract final class ApIcons {
  static const IconData close = Icons.close_rounded;
  static const IconData back = Icons.arrow_back_rounded;
  static const IconData information = Icons.info_outline_rounded;
  static const IconData offline = Icons.cloud_off_rounded;
  static const IconData permission = Icons.lock_outline_rounded;
  static const IconData search = Icons.search_rounded;
  static const IconData scan = Icons.document_scanner_outlined;
  static const IconData warning = Icons.warning_amber_rounded;
}

final class ApText extends StatelessWidget {
  const ApText(this.data, {this.style, this.textAlign, super.key});

  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) =>
      Text(data, style: style, textAlign: textAlign);
}

enum ApLogoVariant { mark, horizontalLockup, verticalLockup }

final class ApLogo extends StatelessWidget {
  const ApLogo({
    required this.variant,
    required this.semanticLabel,
    this.height,
    super.key,
  });

  final ApLogoVariant variant;
  final String semanticLabel;
  final double? height;

  String get _assetPath => switch (variant) {
    ApLogoVariant.mark => 'design/brand/active-playbook-mark.png',
    ApLogoVariant.horizontalLockup =>
      'design/brand/active-playbook-lockup-horizontal.png',
    ApLogoVariant.verticalLockup =>
      'design/brand/active-playbook-lockup-vertical.png',
  };

  @override
  Widget build(BuildContext context) => Image.asset(
    _assetPath,
    semanticLabel: semanticLabel,
    fit: BoxFit.contain,
    height: height,
  );
}

final class ApIcon extends StatelessWidget {
  const ApIcon(this.icon, {required this.semanticLabel, super.key});

  final IconData icon;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) =>
      Icon(icon, semanticLabel: semanticLabel);
}

final class ApSurface extends StatelessWidget {
  const ApSurface({required this.child, this.padding, super.key});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Material(
    color: ApColorTokens.surface,
    borderRadius: BorderRadius.circular(ApRadius.card),
    elevation: ApElevation.surface,
    child: Padding(
      padding: padding ?? const EdgeInsets.all(ApSpacing.cardLarge),
      child: child,
    ),
  );
}

final class ApDivider extends StatelessWidget {
  const ApDivider({super.key});

  @override
  Widget build(BuildContext context) => Divider(color: ApColorTokens.border);
}
