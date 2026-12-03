import 'package:flutter/material.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/app_card.dart';

/// Small bordered note with an info icon ("Educational reconstruction...").
class InfoNote extends StatelessWidget {
  const InfoNote({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AppCard(
      radius: AppRadius.button,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 20, color: p.cyan),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: context.text.caption)),
        ],
      ),
    );
  }
}
