import 'package:ap_foundation/ap_foundation.dart';
import 'package:flutter/material.dart';

import 'foundations.dart';
import 'tokens.dart';

enum _ApButtonKind { primary, secondary, tertiary, destructive }

final class _ApButton extends StatelessWidget {
  const _ApButton({
    required this.label,
    required this.kind,
    this.onPressed,
    this.loading = false,
    this.loadingSemanticLabel,
    this.trailingIcon,
    this.minimumHeight = ApComponentTokens.buttonMinHeight,
  });

  final String label;
  final _ApButtonKind kind;
  final VoidCallback? onPressed;
  final bool loading;
  final String? loadingSemanticLabel;
  final IconData? trailingIcon;
  final double minimumHeight;

  @override
  Widget build(BuildContext context) {
    final Widget child = loading
        ? SizedBox.square(
            dimension: ApComponentTokens.progressSize,
            child: CircularProgressIndicator(
              strokeWidth: ApComponentTokens.progressStroke,
            ),
          )
        : trailingIcon == null
        ? Text(label)
        : Row(
            children: <Widget>[
              SizedBox(
                width:
                    ApComponentTokens.progressSize + (ApSpacing.cardSmall / 2),
              ),
              Expanded(child: Text(label, textAlign: TextAlign.center)),
              SizedBox(width: ApSpacing.cardSmall / 2),
              Icon(trailingIcon, size: ApComponentTokens.progressSize),
            ],
          );
    final VoidCallback? action = loading ? null : onPressed;
    final Widget button = switch (kind) {
      _ApButtonKind.primary => FilledButton(onPressed: action, child: child),
      _ApButtonKind.secondary => OutlinedButton(
        onPressed: action,
        child: child,
      ),
      _ApButtonKind.tertiary => TextButton(onPressed: action, child: child),
      _ApButtonKind.destructive => ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.error,
          foregroundColor: Theme.of(context).colorScheme.onError,
        ),
        onPressed: action,
        child: child,
      ),
    };
    return Semantics(
      button: true,
      liveRegion: loading,
      label: loading ? loadingSemanticLabel ?? label : label,
      enabled: action != null,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minimumHeight),
          child: button,
        ),
      ),
    );
  }
}

final class ApPrimaryButton extends StatelessWidget {
  const ApPrimaryButton({
    required this.label,
    this.onPressed,
    this.loading = false,
    this.loadingSemanticLabel,
    this.trailingIcon,
    this.minimumHeight = ApComponentTokens.buttonMinHeight,
    super.key,
  }) : assert(minimumHeight >= ApComponentTokens.buttonMinHeight);

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final String? loadingSemanticLabel;
  final IconData? trailingIcon;
  final double minimumHeight;

  @override
  Widget build(BuildContext context) => _ApButton(
    label: label,
    kind: _ApButtonKind.primary,
    onPressed: onPressed,
    loading: loading,
    loadingSemanticLabel: loadingSemanticLabel,
    trailingIcon: trailingIcon,
    minimumHeight: minimumHeight,
  );
}

final class ApSecondaryButton extends StatelessWidget {
  const ApSecondaryButton({
    required this.label,
    this.onPressed,
    this.loading = false,
    this.loadingSemanticLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final String? loadingSemanticLabel;

  @override
  Widget build(BuildContext context) => _ApButton(
    label: label,
    kind: _ApButtonKind.secondary,
    onPressed: onPressed,
    loading: loading,
    loadingSemanticLabel: loadingSemanticLabel,
  );
}

final class ApTertiaryButton extends StatelessWidget {
  const ApTertiaryButton({
    required this.label,
    this.onPressed,
    this.loading = false,
    this.loadingSemanticLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final String? loadingSemanticLabel;

  @override
  Widget build(BuildContext context) => _ApButton(
    label: label,
    kind: _ApButtonKind.tertiary,
    onPressed: onPressed,
    loading: loading,
    loadingSemanticLabel: loadingSemanticLabel,
  );
}

final class ApDestructiveButton extends StatelessWidget {
  const ApDestructiveButton({
    required this.label,
    this.onPressed,
    this.loading = false,
    this.loadingSemanticLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final String? loadingSemanticLabel;

  @override
  Widget build(BuildContext context) => _ApButton(
    label: label,
    kind: _ApButtonKind.destructive,
    onPressed: onPressed,
    loading: loading,
    loadingSemanticLabel: loadingSemanticLabel,
  );
}

final class ApIconButton extends StatelessWidget {
  const ApIconButton({
    required this.icon,
    required this.semanticLabel,
    this.onPressed,
    super.key,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: semanticLabel,
    onPressed: onPressed,
    icon: Icon(icon),
  );
}

final class ApBackButton extends StatelessWidget {
  const ApBackButton({required this.semanticLabel, this.onPressed, super.key});

  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => ApIconButton(
    icon: ApIcons.back,
    semanticLabel: semanticLabel,
    onPressed: onPressed,
  );
}

final class ApCloseButton extends StatelessWidget {
  const ApCloseButton({required this.semanticLabel, this.onPressed, super.key});

  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => ApIconButton(
    icon: ApIcons.close,
    semanticLabel: semanticLabel,
    onPressed: onPressed,
  );
}

final class ApScanButton extends StatelessWidget {
  const ApScanButton({required this.label, this.onPressed, super.key});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    enabled: onPressed != null,
    child: ExcludeSemantics(
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: const Icon(ApIcons.scan),
        label: Text(label),
      ),
    ),
  );
}

final class ApActionButton extends StatelessWidget {
  const ApActionButton({
    required this.label,
    required this.state,
    this.onPressed,
    this.loadingSemanticLabel,
    super.key,
  });

  final String label;
  final ApActionState state;
  final VoidCallback? onPressed;
  final String? loadingSemanticLabel;

  @override
  Widget build(BuildContext context) => ApPrimaryButton(
    label: label,
    loading: state is ApActionRunning,
    loadingSemanticLabel: loadingSemanticLabel,
    onPressed: state is ApActionRunning ? null : onPressed,
  );
}
