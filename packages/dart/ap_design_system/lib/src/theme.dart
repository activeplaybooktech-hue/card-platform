import 'package:flutter/material.dart';

import 'generated/ap_tokens.g.dart';
import 'tokens.dart';

abstract final class ApTypography {
  static const String canonicalFamily = ApTokens.typographyFamily;
  static const String family = canonicalFamily;
  static const String package = 'ap_design_system';
  static const String resolvedFamily = 'packages/$package/$family';

  static TextTheme theme(Color color) => TextTheme(
    displaySmall: TextStyle(
      color: color,
      fontFamily: family,
      package: package,
      fontSize: ApTokens.typographyDisplay,
      fontWeight: FontWeight.w700,
      height: ApTokens.typographyDisplayLineHeight,
    ),
    headlineSmall: TextStyle(
      color: color,
      fontFamily: family,
      package: package,
      fontSize: ApTokens.typographyHeadline,
      fontWeight: FontWeight.w700,
    ),
    titleLarge: TextStyle(
      color: color,
      fontFamily: family,
      package: package,
      fontSize: ApTokens.typographyBodyMax,
      fontWeight: FontWeight.w700,
      height: ApTokens.typographyBodyLineHeight,
    ),
    titleMedium: TextStyle(
      color: color,
      fontFamily: family,
      package: package,
      fontSize: ApTokens.typographyLabelMax,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(
      color: color,
      fontFamily: family,
      package: package,
      fontSize: ApTokens.typographyBodyMax,
      height: ApTokens.typographyBodyLineHeight,
    ),
    bodyMedium: TextStyle(
      color: color,
      fontFamily: family,
      package: package,
      fontSize: ApTokens.typographyBodyMin,
      height: ApTokens.typographyBodyLineHeight,
    ),
    bodySmall: TextStyle(
      color: color,
      fontFamily: family,
      package: package,
      fontSize: ApTokens.typographyLabelMin,
      height: ApTokens.typographyBodyLineHeight,
    ),
    labelLarge: TextStyle(
      color: color,
      fontFamily: family,
      package: package,
      fontSize: ApTokens.typographyLabelMax,
      fontWeight: FontWeight.w700,
    ),
    labelMedium: TextStyle(
      color: color,
      fontFamily: family,
      package: package,
      fontSize: ApTokens.typographyLabelMin,
      fontWeight: FontWeight.w600,
    ),
  );
}

abstract final class ApTheme {
  static ThemeData light({bool largeText = false}) {
    final ColorScheme colors = ColorScheme.fromSeed(
      seedColor: ApColorTokens.teal,
      primary: ApColorTokens.navy,
      surface: ApColorTokens.surface,
      error: ApColorTokens.coral,
      brightness: Brightness.light,
    );
    final TextTheme textTheme = ApTypography.theme(
      ApColorTokens.ink,
    ).apply(fontSizeFactor: largeText ? ApTokens.typographyLargeTextFactor : 1);
    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: ApColorTokens.canvas,
      textTheme: textTheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ApColorTokens.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ApRadius.input),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll<Size>(
            Size.fromHeight(ApComponentTokens.buttonMinHeight),
          ),
          shape: WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(ApRadius.button),
            ),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll<Size>(
            Size.fromHeight(ApComponentTokens.buttonMinHeight),
          ),
          backgroundColor: WidgetStateProperty.resolveWith<Color>((
            Set<WidgetState> states,
          ) {
            if (states.contains(WidgetState.disabled)) {
              return ApColorTokens.navy.withValues(alpha: 0.72);
            }
            return ApColorTokens.navy;
          }),
          foregroundColor: WidgetStatePropertyAll<Color>(ApColorTokens.surface),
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
