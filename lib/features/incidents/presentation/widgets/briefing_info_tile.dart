import 'package:flutter/material.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';

/// Label + value tile in the briefing's two-column grid.
class BriefingInfoTile extends StatelessWidget {
  const BriefingInfoTile({super.key, required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    return AppCard(
      radius: AppRadius.button,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: t.caption),
          const SizedBox(height: 6),
          Text(
            value,
            style: t.bodyLarge.copyWith(color: valueColor, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
