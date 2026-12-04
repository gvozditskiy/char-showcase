import 'package:flutter/widgets.dart';

abstract final class CommonUiDimens {
  static const double buttonHeightXxl = 84;
  static const double buttonHeightXl = 64;
  static const double buttonHeightL = 64;
  static const double buttonHeightM = 54;
  static const double buttonHeightS = 44;
  static const double buttonHeightXs = 34;
  static const double buttonContentPaddingLarge = 20;
  static const double buttonContentPaddingMedium = 15;
  static const double buttonContentPaddingSmall = 12;
  static const double buttonIconSizeLarge = 24;
  static const double buttonIconSizeSmall = 16;
  static const double buttonIconGapLarge = 10;
  static const double buttonIconGapSmall = 8;
  static const double buttonIconGapTiny = 3;
  static const double buttonLoaderSize = 32;
  static const double buttonShimmerWidthFraction = .2;

  static const double pageBottomPadding = 15;
  static const double pageIosFooterPadding = 5;
  static const double dotsIndicatorHalfSpacing = 6;
  static const double dotsIndicatorActiveSize = 12;
  static const double dotsIndicatorInactiveSize = 8;
  static const double toggleSwitchThumbSize = 20;
  static const double toggleSwitchThumbPadding = 5;
  static const double toggleSwitchTrackWidth = 54;
  static const double toggleSwitchTrackHeight = 30;
  static const Duration progressBarDefaultDuration = Duration(milliseconds: 300);
  static const double backButtonSize = 34;
  static const double iconButtonShadowBlur = 50;
  static const double sectionTitleGap = 10;
  static const double sliderWhiteThumbInset = 2;

  static const EdgeInsets pageFooterPadding = EdgeInsets.symmetric(horizontal: 20);
  static const EdgeInsets toolbarTrailingPadding = EdgeInsets.only(right: 20);
  static const EdgeInsets toolbarLeadingPadding = EdgeInsets.only(left: 20);
  static const EdgeInsets toolbarBottomSheetTrailingPadding = EdgeInsets.only(right: 10);
  static const EdgeInsets toolbarBottomSheetLeadingPadding = EdgeInsets.only(left: 10);
  static const EdgeInsets freeInputScrollPadding = EdgeInsets.only(bottom: 120);
  static const double closeButtonSize = 34;
  static const double closeButtonIconSize = 24;
  static const double backButtonIconSize = 24;
  static const double iconButtonSmallIconSize = 24;
  static const double iconButtonIconSize = 30;
  static const double sliderDefaultHeight = 34;
  static const double sliderAccentThumbBlurRadius = 4.5;
  static const double sliderAccentThumbShadowOffsetY = 1.5;
  static const int sliderAccentThumbShadowAlphaPercent = 15;
  static const double toolbarDefaultHeight = 64;
  static const double toolbarBottomSheetDefaultHeight = 54;
}
