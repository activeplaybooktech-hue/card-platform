import 'package:flutter/material.dart';

import 'foundations.dart';
import 'tokens.dart';

enum ApMessageTone { neutral, trust, warning, destructive }

class ApInlineMessage extends StatelessWidget {
  const ApInlineMessage({
    required this.message,
    this.semanticLabel,
    this.tone = ApMessageTone.neutral,
    super.key,
  });

  final String message;
  final String? semanticLabel;
  final ApMessageTone tone;

  @override
  Widget build(BuildContext context) {
    final Color accent = switch (tone) {
      ApMessageTone.neutral => ApColorTokens.blue,
      ApMessageTone.trust => ApColorTokens.teal,
      ApMessageTone.warning => ApColorTokens.orange,
      ApMessageTone.destructive => ApColorTokens.coral,
    };
    final Widget content = DecoratedBox(
      decoration: BoxDecoration(
        color: ApColorTokens.surface,
        border: Border(
          left: BorderSide(
            color: accent,
            width: ApComponentTokens.noticeBorderWidth,
          ),
        ),
        borderRadius: BorderRadius.circular(ApRadius.input),
      ),
      child: Padding(
        padding: const EdgeInsets.all(ApSpacing.cardSmall),
        child: Text(message),
      ),
    );
    return Semantics(
      container: true,
      label: semanticLabel,
      child: semanticLabel == null ? content : ExcludeSemantics(child: content),
    );
  }
}

final class ApTrustNotice extends ApInlineMessage {
  const ApTrustNotice({required super.message, super.semanticLabel, super.key})
    : super(tone: ApMessageTone.trust);
}

final class ApPrivacyNotice extends ApInlineMessage {
  const ApPrivacyNotice({
    required super.message,
    super.semanticLabel,
    super.key,
  }) : super(tone: ApMessageTone.neutral);
}

class ApStatusBanner extends StatelessWidget {
  const ApStatusBanner({
    required this.message,
    required this.semanticLabel,
    this.icon = ApIcons.information,
    super.key,
  });

  final String message;
  final String semanticLabel;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: semanticLabel,
    child: ExcludeSemantics(
      child: MaterialBanner(
        content: Text(message),
        leading: Icon(icon),
        actions: const <Widget>[SizedBox.shrink()],
      ),
    ),
  );
}

final class ApOfflineBanner extends ApStatusBanner {
  const ApOfflineBanner({
    required super.message,
    required super.semanticLabel,
    super.key,
  }) : super(icon: ApIcons.offline);
}

abstract final class ApSnackbar {
  static void show(BuildContext context, {required String message}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Semantics(
          liveRegion: true,
          label: message,
          child: ExcludeSemantics(child: Text(message)),
        ),
      ),
    );
  }
}

final class ApProgressBar extends StatelessWidget {
  const ApProgressBar({required this.semanticLabel, this.value, super.key});

  final String semanticLabel;
  final double? value;

  @override
  Widget build(BuildContext context) =>
      LinearProgressIndicator(semanticsLabel: semanticLabel, value: value);
}

final class ApSkeletonBlock extends StatelessWidget {
  const ApSkeletonBlock({
    required this.semanticLabel,
    required this.height,
    super.key,
  });

  final String semanticLabel;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    child: ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: ApColorTokens.border,
            borderRadius: BorderRadius.circular(ApRadius.input),
          ),
        ),
      ),
    ),
  );
}

final class ApCircularProgress extends StatelessWidget {
  const ApCircularProgress({required this.semanticLabel, super.key});

  final String semanticLabel;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: ApComponentTokens.progressSize,
    child: CircularProgressIndicator(
      semanticsLabel: semanticLabel,
      strokeWidth: ApComponentTokens.progressStroke,
    ),
  );
}
