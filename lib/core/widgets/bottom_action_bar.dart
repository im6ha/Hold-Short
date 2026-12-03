import 'package:flutter/material.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';

/// Fixed bar with a top divider that holds the main action of a screen.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: p.border))),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 16, AppSpacing.screen, 16),
        child: child,
      ),
    );
  }
}
