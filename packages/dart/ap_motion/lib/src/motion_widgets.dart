import 'package:flutter/material.dart';

final class ApAnimatedVisibility extends StatelessWidget {
  const ApAnimatedVisibility({
    required this.visible,
    required this.duration,
    required this.child,
    super.key,
  });

  final bool visible;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: reduced ? Duration.zero : duration,
      child: IgnorePointer(ignoring: !visible, child: child),
    );
  }
}

final class ApStateTransition extends StatelessWidget {
  const ApStateTransition({
    required this.duration,
    required this.child,
    this.curve = Curves.easeOutCubic,
    super.key,
  });

  final Duration duration;
  final Widget child;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: reduced ? Duration.zero : duration,
      switchInCurve: curve,
      switchOutCurve: curve,
      child: child,
    );
  }
}

final class ApMotionTransform extends StatelessWidget {
  const ApMotionTransform({
    required this.offset,
    required this.turns,
    required this.duration,
    required this.child,
    this.curve = Curves.easeOutCubic,
    super.key,
  });

  final Offset offset;
  final double turns;
  final Duration duration;
  final Widget child;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final Duration effectiveDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : duration;
    return AnimatedSlide(
      offset: offset,
      duration: effectiveDuration,
      curve: curve,
      child: AnimatedRotation(
        turns: turns,
        duration: effectiveDuration,
        curve: curve,
        child: child,
      ),
    );
  }
}

final class ApPageTransition extends StatelessWidget {
  const ApPageTransition({
    required this.duration,
    required this.child,
    super.key,
  });

  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ApStateTransition(duration: duration, child: child);
}

final class ApMotionAsset extends StatelessWidget {
  const ApMotionAsset({
    required this.semanticLabel,
    required this.animated,
    required this.reduced,
    super.key,
  });

  final String semanticLabel;
  final Widget animated;
  final Widget reduced;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: semanticLabel,
    child: ExcludeSemantics(
      child: MediaQuery.disableAnimationsOf(context) ? reduced : animated,
    ),
  );
}

class _SignatureMotionShell extends StatelessWidget {
  const _SignatureMotionShell({
    required this.semanticLabel,
    required this.animated,
    required this.reduced,
    super.key,
  });

  final String semanticLabel;
  final Widget animated;
  final Widget reduced;

  @override
  Widget build(BuildContext context) => ApMotionAsset(
    semanticLabel: semanticLabel,
    animated: animated,
    reduced: reduced,
  );
}

final class ApCardPortal extends _SignatureMotionShell {
  const ApCardPortal({
    required super.semanticLabel,
    required super.animated,
    required super.reduced,
    super.key,
  });
}

final class ApObjectAlive extends _SignatureMotionShell {
  const ApObjectAlive({
    required super.semanticLabel,
    required super.animated,
    required super.reduced,
    super.key,
  });
}

final class ApJourneyConstellation extends _SignatureMotionShell {
  const ApJourneyConstellation({
    required super.semanticLabel,
    required super.animated,
    required super.reduced,
    super.key,
  });
}

final class ApScreenHandoffTransition extends StatelessWidget {
  const ApScreenHandoffTransition({
    required this.duration,
    required this.child,
    super.key,
  });

  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ApStateTransition(duration: duration, child: child);
}
