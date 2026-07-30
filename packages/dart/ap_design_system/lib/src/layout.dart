import 'package:flutter/material.dart';

import 'tokens.dart';

enum ApWindowWidthClass { compact, medium, expanded, large }

@immutable
final class ApAdaptiveLayout {
  const ApAdaptiveLayout._({
    required this.widthClass,
    required this.horizontalPadding,
    required this.verticalPadding,
  });

  factory ApAdaptiveLayout.fromWidth(double width) {
    if (width >= ApBreakpoints.expanded) {
      return const ApAdaptiveLayout._(
        widthClass: ApWindowWidthClass.large,
        horizontalPadding: ApLayoutTokens.largeHorizontalPadding,
        verticalPadding: ApLayoutTokens.largeVerticalPadding,
      );
    }
    if (width >= ApBreakpoints.medium) {
      return const ApAdaptiveLayout._(
        widthClass: ApWindowWidthClass.expanded,
        horizontalPadding: ApLayoutTokens.expandedHorizontalPadding,
        verticalPadding: ApLayoutTokens.expandedVerticalPadding,
      );
    }
    if (width >= ApBreakpoints.compact) {
      return const ApAdaptiveLayout._(
        widthClass: ApWindowWidthClass.medium,
        horizontalPadding: ApLayoutTokens.mediumHorizontalPadding,
        verticalPadding: ApLayoutTokens.mediumVerticalPadding,
      );
    }
    return const ApAdaptiveLayout._(
      widthClass: ApWindowWidthClass.compact,
      horizontalPadding: ApLayoutTokens.compactHorizontalPadding,
      verticalPadding: ApLayoutTokens.compactVerticalPadding,
    );
  }

  final ApWindowWidthClass widthClass;
  final double horizontalPadding;
  final double verticalPadding;

  double get contentMaxWidth => ApLayoutTokens.contentMaxWidth;
  double get trustContentMaxWidth => ApLayoutTokens.trustContentMaxWidth;
  double get readableMaxWidth => ApLayoutTokens.readableMaxWidth;

  bool get isCompact => widthClass == ApWindowWidthClass.compact;
  bool get isAtLeastMedium => !isCompact;
  bool get isAtLeastExpanded =>
      widthClass == ApWindowWidthClass.expanded ||
      widthClass == ApWindowWidthClass.large;
}

final class ApPageScaffold extends StatelessWidget {
  const ApPageScaffold({
    required this.body,
    this.header,
    this.bottomAction,
    this.backgroundColor,
    super.key,
  });

  final Widget body;
  final PreferredSizeWidget? header;
  final Widget? bottomAction;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: header,
    backgroundColor: backgroundColor,
    body: SafeArea(child: body),
    bottomNavigationBar: bottomAction,
  );
}

final class ApResponsiveContainer extends StatelessWidget {
  const ApResponsiveContainer({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final ApAdaptiveLayout layout = ApAdaptiveLayout.fromWidth(
        constraints.maxWidth,
      );
      return Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: layout.contentMaxWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: layout.horizontalPadding,
              vertical: ApSpacing.mobileMargin,
            ),
            child: child,
          ),
        ),
      );
    },
  );
}

final class ApSafeScrollView extends StatelessWidget {
  const ApSafeScrollView({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(child: ApResponsiveContainer(child: child)),
  );
}

final class ApSection extends StatelessWidget {
  const ApSection({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
        ),
        const SizedBox(height: ApSpacing.cardSmall),
        child,
      ],
    ),
  );
}

final class ApCard extends StatelessWidget {
  const ApCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    elevation: ApElevation.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(ApRadius.card),
    ),
    child: Padding(
      padding: const EdgeInsets.all(ApSpacing.cardLarge),
      child: child,
    ),
  );
}

final class ApBottomActionArea extends StatelessWidget {
  const ApBottomActionArea({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.all(ApSpacing.mobileMargin),
      child: child,
    ),
  );
}

final class ApDialog extends StatelessWidget {
  const ApDialog({
    required this.title,
    required this.description,
    required this.actions,
    super.key,
  });

  final String title;
  final String description;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Semantics(header: true, child: Text(title)),
    content: Text(description),
    actions: actions,
  );
}

final class ApBottomSheet extends StatelessWidget {
  const ApBottomSheet({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(ApSpacing.cardLarge),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          child,
        ],
      ),
    ),
  );
}
