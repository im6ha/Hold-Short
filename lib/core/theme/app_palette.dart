import 'package:flutter/material.dart';

/// Colour tokens. The dark palette follows the UI specification exactly;
/// the light palette is a derived equivalent used by "Light Mode".
@immutable
class AppPalette {
  const AppPalette({
    required this.background,
    required this.card,
    required this.elevated,
    required this.border,
    required this.track,
    required this.amber,
    required this.onAmber,
    required this.amberText,
    required this.amberTint,
    required this.cyan,
    required this.cyanTint,
    required this.textPrimary,
    required this.textSecondary,
  });

  final Color background;
  final Color card;
  final Color elevated;
  final Color border;
  final Color track;
  final Color amber;
  final Color onAmber;
  final Color amberText;
  final Color amberTint;
  final Color cyan;
  final Color cyanTint;
  final Color textPrimary;
  final Color textSecondary;

  static const AppPalette dark = AppPalette(
    background: Color(0xFF081321), // Deep Navy
    card: Color(0xFF111F2F), // Card Navy
    elevated: Color(0xFF17283A), // Elevated Blue
    border: Color(0xFF22364B),
    track: Color(0xFF1E3044),
    amber: Color(0xFFF5B84D), // Aviation Amber
    onAmber: Color(0xFF081321),
    amberText: Color(0xFFF5B84D),
    amberTint: Color(0x59F5B84D),
    cyan: Color(0xFF65C8D0), // Aviation Cyan
    cyanTint: Color(0x4D65C8D0),
    textPrimary: Color(0xFFF4F7FA), // Off White
    textSecondary: Color(0xFF9AA9B8), // Muted Grey
  );

  static const AppPalette light = AppPalette(
    background: Color(0xFFF4F7FA),
    card: Color(0xFFFFFFFF),
    elevated: Color(0xFFE8EFF6),
    border: Color(0xFFD3DDE8),
    track: Color(0xFFDCE5EE),
    amber: Color(0xFFF5B84D),
    onAmber: Color(0xFF081321),
    amberText: Color(0xFFA86500),
    amberTint: Color(0x99F5B84D),
    cyan: Color(0xFF17808A),
    cyanTint: Color(0x6617808A),
    textPrimary: Color(0xFF081321),
    textSecondary: Color(0xFF5A6B7D),
  );
}
