import 'package:flutter/material.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_palette.dart';
import 'package:hold_short/core/theme/app_text_styles.dart';

export 'package:hold_short/core/theme/app_palette.dart';
export 'package:hold_short/core/theme/app_text_styles.dart';

/// `context.palette` and `context.text` give widgets theme-aware tokens.
extension AppThemeContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;

  AppTextStyles get text => AppTextStyles(palette);
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark => _build(AppPalette.dark, Brightness.dark);
  static ThemeData get light => _build(AppPalette.light, Brightness.light);

  static ThemeData _build(AppPalette p, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.amber,
      onPrimary: p.onAmber,
      secondary: p.cyan,
      onSecondary: p.onAmber,
      error: const Color(0xFFE5645C),
      onError: Colors.white,
      surface: p.card,
      onSurface: p.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      canvasColor: p.background,
      fontFamily: AppConstants.fontFamily,
      splashFactory: InkRipple.splashFactory,
      dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.amber,
        selectionColor: p.amberTint,
        selectionHandleColor: p.amber,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.elevated,
        behavior: SnackBarBehavior.floating,
        contentTextStyle: TextStyle(
          fontFamily: AppConstants.fontFamily,
          color: p.textPrimary,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.tile)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.card,
        modalBackgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
        ),
      ),
    );
  }
}
