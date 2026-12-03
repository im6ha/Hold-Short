import 'package:flutter/material.dart';
import 'package:hold_short/core/theme/app_theme.dart';

/// Thin rounded progress bar built from plain widgets.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({super.key, required this.value, this.color, this.height = 6});

  /// 0.0 - 1.0
  final double value;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fraction = value.clamp(0.0, 1.0).toDouble();
    return SizedBox(
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: p.track),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: fraction,
              child: ColoredBox(color: color ?? p.cyan),
            ),
          ],
        ),
      ),
    );
  }
}
