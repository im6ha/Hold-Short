import 'package:flutter/material.dart';
import 'package:hold_short/core/theme/app_theme.dart';

/// Small caps label above a block of content ("FEATURED INCIDENT").
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: context.text.label.copyWith(color: color ?? context.palette.cyan),
    );
  }
}

/// Small rounded tag such as FREE or PRO.
class TagPill extends StatelessWidget {
  const TagPill({super.key, required this.label, this.color, this.background});

  final String label;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background ?? p.elevated,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: context.text.label.copyWith(color: color ?? p.cyan, letterSpacing: 0.6),
      ),
    );
  }
}
