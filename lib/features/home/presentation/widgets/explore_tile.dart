import 'package:flutter/material.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';

/// Shortcut tile in the Home "Explore" section.
class ExploreTile extends StatelessWidget {
  const ExploreTile({super.key, required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AppCard(
      radius: AppRadius.button,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 22, color: p.cyan),
              const Spacer(),
              Icon(Icons.chevron_right, size: 22, color: p.textSecondary),
            ],
          ),
          const SizedBox(height: 14),
          Text(label, style: context.text.bodyMedium),
        ],
      ),
    );
  }
}
