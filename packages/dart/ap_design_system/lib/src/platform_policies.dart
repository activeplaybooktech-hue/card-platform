import 'package:flutter/widgets.dart';

enum ApWindowClass { compact, medium, expanded }

final class ApBreakpointPolicy {
  const ApBreakpointPolicy({required this.medium, required this.expanded});
  final double medium;
  final double expanded;

  ApWindowClass classify(double width) {
    if (width >= expanded) return ApWindowClass.expanded;
    if (width >= medium) return ApWindowClass.medium;
    return ApWindowClass.compact;
  }
}

final class ApLayoutCapabilities {
  const ApLayoutCapabilities({
    required this.windowClass,
    required this.orientation,
    required this.keyboardVisible,
    required this.safeInsets,
  });
  final ApWindowClass windowClass;
  final Orientation orientation;
  final bool keyboardVisible;
  final EdgeInsets safeInsets;
}

enum ApAdaptiveScaffoldPolicy { singlePane, supportingPane }

enum ApInputCapabilities { touchOnly, pointerAndKeyboard }

enum ApOrientationPolicy { adaptive, portraitPreferred, landscapePreferred }

final class ApAccessibilityPreferences {
  const ApAccessibilityPreferences({
    required this.reduceMotion,
    required this.textScale,
    required this.screenReaderEnabled,
  });
  final bool reduceMotion;
  final double textScale;
  final bool screenReaderEnabled;
}

final class ApReducedMotionPolicy {
  const ApReducedMotionPolicy();
  Duration resolve(Duration requested, {required bool reduceMotion}) =>
      reduceMotion ? Duration.zero : requested;
}

final class ApTextScalePolicy {
  const ApTextScalePolicy();
  bool isSupported(double scale) => scale > 0 && scale <= 2;
}

final class ApSemanticsLabels {
  const ApSemanticsLabels({required this.loadingKey, required this.errorKey});
  final String loadingKey;
  final String errorKey;
}

final class ApFocusTraversalPolicy {
  const ApFocusTraversalPolicy();
  List<T> ordered<T>(Iterable<T> items) => List<T>.unmodifiable(items);
}

final class ApTouchTargetPolicy {
  const ApTouchTargetPolicy({this.minimum = 44, this.preferred = 48});
  final double minimum;
  final double preferred;
  bool accepts(Size size) => size.width >= minimum && size.height >= minimum;
}
