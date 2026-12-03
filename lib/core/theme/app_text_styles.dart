import 'package:flutter/material.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_palette.dart';

/// Typography scale (Inter). Built from a palette so it follows light/dark.
class AppTextStyles {
  const AppTextStyles(this.p);

  final AppPalette p;

  TextStyle _style(
    double size,
    FontWeight weight, {
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: size,
      fontWeight: weight,
      color: color ?? p.textPrimary,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  TextStyle get display => _style(32, FontWeight.w700, height: 1.12, letterSpacing: -0.5);
  TextStyle get screenTitle => _style(26, FontWeight.w700, height: 1.2, letterSpacing: -0.3);
  TextStyle get headline => _style(27, FontWeight.w600, height: 1.2, letterSpacing: -0.3);
  TextStyle get question => _style(28, FontWeight.w600, height: 1.2, letterSpacing: -0.3);
  TextStyle get sectionTitle => _style(20, FontWeight.w600, height: 1.25);
  TextStyle get heading => _style(18, FontWeight.w600, height: 1.3);
  TextStyle get cardTitle => _style(22, FontWeight.w600, height: 1.2);
  TextStyle get itemTitle => _style(16, FontWeight.w600, height: 1.3);
  TextStyle get bodyLarge => _style(15, FontWeight.w400, height: 1.5);
  TextStyle get body => _style(14, FontWeight.w400, height: 1.5);
  TextStyle get bodyMedium => _style(14, FontWeight.w500, height: 1.4);
  TextStyle get small => _style(13, FontWeight.w400, color: p.textSecondary, height: 1.4);
  TextStyle get caption => _style(12, FontWeight.w400, color: p.textSecondary, height: 1.4);
  TextStyle get label => _style(11, FontWeight.w600, color: p.cyan, letterSpacing: 0.8);
  TextStyle get button => _style(15, FontWeight.w600, color: p.onAmber);
  TextStyle get navLabel => _style(12, FontWeight.w500, color: p.textSecondary);
}
