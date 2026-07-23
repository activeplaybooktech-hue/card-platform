import 'package:flutter/material.dart';

import 'generated/ap_tokens.g.dart';
import 'tokens.dart';

abstract final class ApTypography {
  static const String canonicalFamily = ApTokens.typographyFamily;
  static const String? family = null;

  static TextTheme theme(Color color) => TextTheme(
    displaySmall: TextStyle(
      color: color,
      fontFamily: family,
      fontSize: ApTokens.typographyDisplay,
      fontWeight: FontWeight.w700,
      height: ApTokens.typographyDisplayLineHeight,
    ),
    headlineSmall: TextStyle(
      color: color,
      fontFamily: family,
      fontSize: ApTokens.typographyHeadline,
      fontWeight: FontWeight.w700,
    ),
    bodyLarge: TextStyle(
      color: color,
      fontFamily: family,
      fontSize: ApTokens.typographyBodyMax,
      height: ApTokens.typographyBodyLineHeight,
    ),
    bodyMedium: TextStyle(
      color: color,
      fontFamily: family,
      fontSize: ApTokens.typographyBodyMin,
      height: ApTokens.typographyBodyLineHeight,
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
    );
  }
}
