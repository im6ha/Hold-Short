import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hold_short/core/theme/app_theme.dart';

// Shape of the dashed flight path: x/y as fractions of the available box.
double _pathX(double t) => 0.05 + 0.88 * t;
double _pathY(double t) => 0.1 + 0.75 * (0.5 - 0.34 * math.sin(2 * math.pi * 1.35 * t - 0.6));

Color _faint(AppPalette p) => Color.lerp(p.border, p.textSecondary, 0.35)!;

/// Dashed flight path with a plane, used on Onboarding, Briefing, Pro and
/// the Incident Library. Drawn with one very small [CustomPainter].
class FlightPathIllustration extends StatelessWidget {
  const FlightPathIllustration({
    super.key,
    this.color,
    this.height = 100,
    this.showBaseline = true,
    this.planeSize = 30,
  });

  final Color? color;
  final double height;
  final bool showBaseline;
  final double planeSize;

  static const double _planeT = 0.8;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final tint = color ?? p.cyan;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _FlightPathPainter(
                color: tint,
                faint: _faint(p),
                showBaseline: showBaseline,
              ),
            ),
          ),
          Align(
            alignment: Alignment(2 * _pathX(_planeT) - 1, 2 * _pathY(_planeT) - 1),
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Icon(Icons.flight, size: planeSize, color: tint),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlightPathPainter extends CustomPainter {
  const _FlightPathPainter({
    required this.color,
    required this.faint,
    required this.showBaseline,
  });

  final Color color;
  final Color faint;
  final bool showBaseline;

  @override
  void paint(Canvas canvas, Size size) {
    const steps = 90;
    const endT = 0.93;
    final path = Path();
    for (var i = 0; i <= steps; i++) {
      final t = endT * i / steps;
      final point = Offset(_pathX(t) * size.width, _pathY(t) * size.height);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }

    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    const dash = 5.0;
    const gap = 5.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), line);
        distance += dash + gap;
      }
    }

    final start = Offset(_pathX(0) * size.width, _pathY(0) * size.height);
    canvas.drawCircle(start, 4, line);

    final faintPaint = Paint()
      ..color = faint
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    if (showBaseline) {
      final y = size.height - 1;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), faintPaint);
    }

    void plus(double fx, double fy) {
      final c = Offset(size.width * fx, size.height * fy);
      canvas.drawLine(c.translate(-6, 0), c.translate(6, 0), faintPaint);
      canvas.drawLine(c.translate(0, -6), c.translate(0, 6), faintPaint);
    }

    plus(0.22, 0.16);
    plus(0.96, 0.62);
  }

  @override
  bool shouldRepaint(covariant _FlightPathPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.faint != faint ||
        oldDelegate.showBaseline != showBaseline;
  }
}

/// Small perspective runway drawing used on the Home featured card.
class RunwayIllustration extends StatelessWidget {
  const RunwayIllustration({super.key, this.color, this.size = 64});

  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _RunwayPainter(color ?? p.cyan)),
    );
  }
}

class _RunwayPainter extends CustomPainter {
  const _RunwayPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final line = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(w * 0.40, h * 0.08), Offset(w * 0.10, h * 0.92), line);
    canvas.drawLine(Offset(w * 0.60, h * 0.08), Offset(w * 0.90, h * 0.92), line);
    canvas.drawLine(Offset(w * 0.10, h * 0.92), Offset(w * 0.90, h * 0.92), line);

    for (var i = 0; i < 5; i++) {
      final y = h * (0.16 + i * 0.12);
      canvas.drawLine(Offset(w * 0.5, y), Offset(w * 0.5, y + h * 0.05), line);
    }
    for (var i = 0; i < 4; i++) {
      final x = w * (0.28 + i * 0.15);
      canvas.drawLine(Offset(x, h * 0.80), Offset(x - w * 0.03, h * 0.88), line);
    }
  }

  @override
  bool shouldRepaint(covariant _RunwayPainter oldDelegate) => oldDelegate.color != color;
}
