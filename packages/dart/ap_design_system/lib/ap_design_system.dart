import 'package:flutter/material.dart';
import 'src/generated/ap_tokens.g.dart';

export 'src/generated/ap_tokens.g.dart';

Color _colorFromHex(String value) =>
    Color(int.parse(value.substring(1), radix: 16) | 0xFF000000);

abstract final class ApColors {
  static final Color canvas = _colorFromHex(ApTokens.colorCanvasHorizon);
  static final Color warmCanvas = _colorFromHex(ApTokens.colorCanvasWarm);
  static final Color surface = _colorFromHex(ApTokens.colorCanvasSurface);
  static final Color ink = _colorFromHex(ApTokens.colorInkPrimary);
  static final Color softInk = _colorFromHex(ApTokens.colorInkSoft);
  static final Color border = _colorFromHex(ApTokens.colorBorderDefault);
  static final Color navy = _colorFromHex(ApTokens.colorBrandNavy);
  static final Color teal = _colorFromHex(ApTokens.colorBrandTeal);
  static final Color coral = _colorFromHex(ApTokens.colorBrandCoral);
  static final Color orange = _colorFromHex(ApTokens.colorBrandOrange);
  static final Color blue = _colorFromHex(ApTokens.colorBrandBlue);
  static final Color purple = _colorFromHex(ApTokens.colorBrandPurple);
}

abstract final class ApSpacing {
  static const double mobileMargin = ApTokens.spaceMobileMargin;
  static const double cardSmall = ApTokens.spaceCardPaddingSm;
  static const double cardLarge = ApTokens.spaceCardPaddingLg;
  static const double groupSmall = ApTokens.spaceGroupGapSm;
  static const double groupLarge = ApTokens.spaceGroupGapLg;
  static const double ctaGap = ApTokens.spaceCtaGap;
}

abstract final class ApRadius {
  static const double button = ApTokens.radiusButton;
  static const double input = ApTokens.radiusInput;
  static const double card = ApTokens.radiusCard;
  static const double stage = ApTokens.radiusStage;
}

abstract final class ApElevation {
  static const double surface = 0;
  static const double dialog = 12;
}

abstract final class ApMotionTokens {
  static final Duration press = Duration(
    milliseconds: ApTokens.motionPressMs.round(),
  );
  static final Duration micro = Duration(
    milliseconds: ApTokens.motionMicroMs.round(),
  );
  static final Duration component = Duration(
    milliseconds: ApTokens.motionComponentMs.round(),
  );
  static final Duration page = Duration(
    milliseconds: ApTokens.motionPageMs.round(),
  );
  static final Duration cardPortal = Duration(
    milliseconds: ApTokens.motionCardPortalMs.round(),
  );
}

abstract final class ApTypography {
  static const String canonicalFamily = ApTokens.typographyFamily;
  static const String? family = null;

  static TextTheme theme(Color color) => TextTheme(
    displaySmall: TextStyle(
      color: color,
      fontFamily: family,
      fontSize: 42,
      fontWeight: FontWeight.w700,
      height: 1.08,
    ),
    headlineSmall: TextStyle(
      color: color,
      fontFamily: family,
      fontSize: 26,
      fontWeight: FontWeight.w700,
    ),
    bodyLarge: TextStyle(
      color: color,
      fontFamily: family,
      fontSize: ApTokens.typographyBodyMax,
      height: 1.5,
    ),
    bodyMedium: TextStyle(
      color: color,
      fontFamily: family,
      fontSize: ApTokens.typographyBodyMin,
      height: 1.5,
    ),
    labelLarge: TextStyle(
      color: color,
      fontFamily: family,
      fontSize: ApTokens.typographyLabelMax,
      fontWeight: FontWeight.w700,
    ),
  );
}

abstract final class ApTheme {
  static ThemeData light({bool largeText = false}) {
    final ColorScheme colors = ColorScheme.fromSeed(
      seedColor: ApColors.teal,
      primary: ApColors.navy,
      surface: ApColors.surface,
      error: ApColors.coral,
      brightness: Brightness.light,
    );
    final TextTheme textTheme = ApTypography.theme(
      ApColors.ink,
    ).apply(fontSizeFactor: largeText ? 1.25 : 1);
    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: ApColors.canvas,
      textTheme: textTheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ApColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ApRadius.input),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 48)),
          shape: WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(ApRadius.button),
            ),
          ),
        ),
      ),
    );
  }
}

abstract final class ApIcons {
  static const IconData close = Icons.close_rounded;
  static const IconData back = Icons.arrow_back_rounded;
  static const IconData information = Icons.info_outline_rounded;
  static const IconData offline = Icons.cloud_off_rounded;
  static const IconData permission = Icons.lock_outline_rounded;
}

final class ApLogo extends StatelessWidget {
  const ApLogo({required this.image, required this.semanticLabel, super.key});

  final ImageProvider<Object> image;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) =>
      Image(image: image, semanticLabel: semanticLabel, fit: BoxFit.contain);
}

final class ApScaffold extends StatelessWidget {
  const ApScaffold({
    required this.title,
    required this.body,
    this.actions,
    super.key,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: actions),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(ApSpacing.mobileMargin),
        child: body,
      ),
    ),
  );
}

class ApPrimaryButton extends StatelessWidget {
  const ApPrimaryButton({
    required this.label,
    this.onPressed,
    this.loading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onPressed != null && !loading,
    child: ElevatedButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(label),
    ),
  );
}

final class ApSecondaryButton extends StatelessWidget {
  const ApSecondaryButton({required this.label, this.onPressed, super.key});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) =>
      OutlinedButton(onPressed: onPressed, child: Text(label));
}

final class ApTextField extends StatelessWidget {
  const ApTextField({
    required this.label,
    this.controller,
    this.errorText,
    this.enabled = true,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    enabled: enabled,
    decoration: InputDecoration(labelText: label, errorText: errorText),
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
    title: Text(title),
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
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: ApSpacing.cardSmall),
          child,
        ],
      ),
    ),
  );
}

final class ApAsyncView extends StatelessWidget {
  const ApAsyncView({
    required this.loading,
    required this.child,
    this.error,
    super.key,
  });

  final bool loading;
  final Widget child;
  final String? error;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Đang tải'),
      );
    }
    if (error case final String message) {
      return ApRecoverableError(message: message);
    }
    return child;
  }
}

class _ApStatePanel extends StatelessWidget {
  const _ApStatePanel({
    required this.title,
    required this.message,
    this.icon,
    this.action,
    super.key,
  });

  final String title;
  final String message;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: ApColors.surface,
        border: Border.all(color: ApColors.border),
        borderRadius: BorderRadius.circular(ApRadius.card),
      ),
      child: Padding(
        padding: const EdgeInsets.all(ApSpacing.cardLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon case final IconData value) Icon(value, size: 40),
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: ApSpacing.cardSmall),
            Text(message, textAlign: TextAlign.center),
            if (action case final Widget value) ...<Widget>[
              const SizedBox(height: ApSpacing.ctaGap),
              value,
            ],
          ],
        ),
      ),
    ),
  );
}

final class ApEmptyState extends _ApStatePanel {
  const ApEmptyState({
    required super.title,
    required super.message,
    super.action,
    super.key,
  });
}

final class ApRecoverableError extends _ApStatePanel {
  const ApRecoverableError({required String message, Widget? action, super.key})
    : super(title: 'Có thể thử lại', message: message, action: action);
}

final class ApBlockingError extends _ApStatePanel {
  const ApBlockingError({required String message, super.key})
    : super(title: 'Chưa thể tiếp tục', message: message);
}

final class ApOfflineState extends _ApStatePanel {
  const ApOfflineState({required String message, Widget? action, super.key})
    : super(
        title: 'Đang ngoại tuyến',
        message: message,
        icon: ApIcons.offline,
        action: action,
      );
}

final class ApPermissionState extends _ApStatePanel {
  const ApPermissionState({required String message, Widget? action, super.key})
    : super(
        title: 'Cần quyền truy cập',
        message: message,
        icon: ApIcons.permission,
        action: action,
      );
}

final class ApTrustNotice extends StatelessWidget {
  const ApTrustNotice({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Thông tin tin cậy',
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: ApColors.surface,
        border: Border(left: BorderSide(color: ApColors.teal, width: 4)),
        borderRadius: BorderRadius.circular(ApRadius.input),
      ),
      child: Padding(
        padding: const EdgeInsets.all(ApSpacing.cardSmall),
        child: Text(message),
      ),
    ),
  );
}

final class ApParentGate extends StatelessWidget {
  const ApParentGate({
    required this.message,
    required this.onContinue,
    super.key,
  });

  final String message;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) => _ApStatePanel(
    title: 'Khu vực phụ huynh',
    message: message,
    icon: ApIcons.permission,
    action: ApPrimaryButton(
      label: 'Tiếp tục với phụ huynh',
      onPressed: onContinue,
    ),
  );
}
