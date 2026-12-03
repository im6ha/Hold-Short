import 'package:flutter/material.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';

/// Section label + rounded card whose rows are separated by dividers.
class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) rows.add(const Divider(indent: 56, endIndent: 16));
      rows.add(children[i]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(title),
        const SizedBox(height: 12),
        AppCard(
          padding: EdgeInsets.zero,
          radius: AppRadius.card + 4,
          child: Column(children: rows),
        ),
      ],
    );
  }
}
