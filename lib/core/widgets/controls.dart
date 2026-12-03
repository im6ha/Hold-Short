import 'package:flutter/material.dart';
import 'package:hold_short/core/theme/app_theme.dart';

/// Circular radio indicator (selection is handled by the parent row).
class AppRadioDot extends StatelessWidget {
  const AppRadioDot({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: selected ? p.amber : p.textSecondary, width: 2),
      ),
      child: selected
          ? Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(shape: BoxShape.circle, color: p.amber),
            )
          : null,
    );
  }
}

/// Square checkbox indicator (selection is handled by the parent row).
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({super.key, required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: checked ? p.amber : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: checked ? p.amber : p.textSecondary, width: 2),
      ),
      child: checked ? Icon(Icons.check, size: 16, color: p.onAmber) : null,
    );
  }
}

/// Amber on/off switch matching the Settings screenshot.
class AppToggle extends StatelessWidget {
  const AppToggle({super.key, required this.value, required this.onChanged, this.label});

  final bool value;
  final ValueChanged<bool> onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      toggled: value,
      label: label,
      onTap: () => onChanged(!value),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 52,
          height: 30,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: value ? p.amber : p.track,
            borderRadius: BorderRadius.circular(15),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 180),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: value ? p.onAmber : p.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
