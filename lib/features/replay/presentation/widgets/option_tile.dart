import 'package:flutter/material.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';

/// Selectable answer on the Decision screen.
class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      child: AppCard(
        onTap: onTap,
        radius: AppRadius.button,
        color: selected ? p.elevated : p.card,
        borderColor: selected ? p.amber : p.border,
        borderWidth: selected ? 1.5 : 1,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Row(
          children: [
            AppRadioDot(selected: selected),
            const SizedBox(width: 14),
            Expanded(child: Text(text, style: context.text.bodyMedium)),
          ],
        ),
      ),
    );
  }
}
