import 'package:flutter/material.dart';
import 'package:hold_short/core/theme/app_theme.dart';

/// Pill-shaped filter chip (amber when selected).
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? p.amber : p.card,
        clipBehavior: Clip.antiAlias,
        shape: StadiumBorder(side: BorderSide(color: selected ? p.amber : p.border)),
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            alignment: Alignment.center,
            child: Text(
              label,
              style: context.text.bodyMedium.copyWith(
                color: selected ? p.onAmber : p.textSecondary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
