import 'package:flutter/material.dart';

import 'generated/ap_tokens.g.dart';

Color _colorFromHex(String value) =>
    Color(int.parse(value.substring(1), radix: 16) | 0xFF000000);

abstract final class ApColorTokens {
  static final Color canvas = _colorFromHex(ApTokens.colorCanvasHorizon);
  static final Color warmCanvas = _colorFromHex(ApTokens.colorCanvasWarm);
  static final Color surface = _colorFromHex(ApTokens.colorCanvasSurface);
  static final Color night = _colorFromHex(ApTokens.colorCanvasNight);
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
  static const double surface = ApTokens.elevationSurface;
  static const double dialog = ApTokens.elevationDialog;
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

abstract final class ApBreakpoints {
  static const double compact = ApTokens.breakpointCompact;
  static const double medium = ApTokens.breakpointMedium;
  static const double expanded = ApTokens.breakpointExpanded;
}

abstract final class ApLayoutTokens {
  static const double contentMaxWidth = ApTokens.layoutContentMaxWidth;
  static const double trustContentMaxWidth =
      ApTokens.layoutTrustContentMaxWidth;
  static const double readableMaxWidth = ApTokens.layoutReadableMaxWidth;
  static const double compactHorizontalPadding =
      ApTokens.layoutCompactHorizontalPadding;
  static const double mediumHorizontalPadding =
      ApTokens.layoutMediumHorizontalPadding;
  static const double expandedHorizontalPadding =
      ApTokens.layoutExpandedHorizontalPadding;
  static const double largeHorizontalPadding =
      ApTokens.layoutLargeHorizontalPadding;
  static const double compactVerticalPadding =
      ApTokens.layoutCompactVerticalPadding;
  static const double mediumVerticalPadding =
      ApTokens.layoutMediumVerticalPadding;
  static const double expandedVerticalPadding =
      ApTokens.layoutExpandedVerticalPadding;
  static const double largeVerticalPadding =
      ApTokens.layoutLargeVerticalPadding;
}

abstract final class ApComponentTokens {
  static const double buttonMinHeight = ApTokens.componentButtonMinHeight;
  static const double progressSize = ApTokens.componentProgressSize;
  static const double progressStroke = ApTokens.componentProgressStroke;
  static const double stateIconSize = ApTokens.componentStateIconSize;
  static const double noticeBorderWidth = ApTokens.componentNoticeBorderWidth;
}
