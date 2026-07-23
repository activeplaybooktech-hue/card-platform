import 'package:flutter/material.dart';

import 'actions.dart';
import 'layout.dart';
import 'tokens.dart';

class _ApHeader extends StatelessWidget implements PreferredSizeWidget {
  const _ApHeader({
    required this.title,
    this.leading,
    this.actions = const <Widget>[],
    this.centerTitle = false,
    super.key,
  });

  final String title;
  final Widget? leading;
  final List<Widget> actions;
  final bool centerTitle;

  @override
  Size get preferredSize =>
      const Size.fromHeight(ApComponentTokens.buttonMinHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    leading: leading,
    title: Text(title),
    actions: actions,
    centerTitle: centerTitle,
  );
}

final class ApBrandHeader extends _ApHeader {
  const ApBrandHeader({
    required super.title,
    super.leading,
    super.actions,
    super.key,
  });
}

final class ApParentAppBar extends _ApHeader {
  const ApParentAppBar({
    required super.title,
    super.leading,
    super.actions,
    super.key,
  });
}

final class ApPlayHeader extends _ApHeader {
  ApPlayHeader({
    required super.title,
    required String backLabel,
    VoidCallback? onBack,
    super.key,
  }) : super(
         centerTitle: true,
         leading: ApBackButton(semanticLabel: backLabel, onPressed: onBack),
       );
}

final class ApScanOverlayHeader extends _ApHeader {
  ApScanOverlayHeader({
    required super.title,
    required String closeLabel,
    VoidCallback? onClose,
    super.key,
  }) : super(
         centerTitle: true,
         leading: ApCloseButton(semanticLabel: closeLabel, onPressed: onClose),
       );
}

final class ApModalHeader extends _ApHeader {
  ApModalHeader({
    required super.title,
    required String closeLabel,
    VoidCallback? onClose,
    super.key,
  }) : super(
         leading: ApCloseButton(semanticLabel: closeLabel, onPressed: onClose),
       );
}

final class ApTrustCenterHeader extends _ApHeader {
  const ApTrustCenterHeader({
    required super.title,
    super.leading,
    super.actions,
    super.key,
  });
}

final class ApParentShell extends StatelessWidget {
  const ApParentShell({
    required this.title,
    required this.body,
    this.leading,
    this.actions = const <Widget>[],
    super.key,
  });

  final String title;
  final Widget body;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => ApPageScaffold(
    header: ApParentAppBar(title: title, leading: leading, actions: actions),
    body: ApResponsiveContainer(child: body),
  );
}

final class ApPlayShell extends StatelessWidget {
  const ApPlayShell({
    required this.title,
    required this.backLabel,
    required this.body,
    this.onBack,
    super.key,
  });

  final String title;
  final String backLabel;
  final Widget body;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => ApPageScaffold(
    backgroundColor: ApColorTokens.warmCanvas,
    header: ApPlayHeader(title: title, backLabel: backLabel, onBack: onBack),
    body: ApResponsiveContainer(child: body),
  );
}

final class ApScanShell extends StatelessWidget {
  const ApScanShell({
    required this.title,
    required this.closeLabel,
    required this.body,
    this.onClose,
    super.key,
  });

  final String title;
  final String closeLabel;
  final Widget body;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => ApPageScaffold(
    header: ApScanOverlayHeader(
      title: title,
      closeLabel: closeLabel,
      onClose: onClose,
    ),
    body: body,
  );
}

final class ApOnboardingShell extends StatelessWidget {
  const ApOnboardingShell({required this.title, required this.body, super.key});

  final String title;
  final Widget body;

  @override
  Widget build(BuildContext context) => ApPageScaffold(
    header: ApBrandHeader(title: title),
    body: ApSafeScrollView(child: body),
  );
}

final class ApModalShell extends StatelessWidget {
  const ApModalShell({
    required this.title,
    required this.closeLabel,
    required this.body,
    this.onClose,
    super.key,
  });

  final String title;
  final String closeLabel;
  final Widget body;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => ApPageScaffold(
    header: ApModalHeader(
      title: title,
      closeLabel: closeLabel,
      onClose: onClose,
    ),
    body: ApResponsiveContainer(child: body),
  );
}
