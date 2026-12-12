import 'package:flutter/material.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// Brand + flight path + title shared by the Login and Register screens.
class AuthHeader extends StatelessWidget {
  AuthHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.appNameUpper,
              style: t.screenTitle.copyWith(fontSize: 28, letterSpacing: 0.4),
            ),
            const AppLanguageSelector(),
          ],
        ),
        const SizedBox(height: 2),
        Text(AppStrings.tagline, style: t.bodyLarge.copyWith(color: p.textSecondary)),
        const SizedBox(height: 12),
        const FlightPathIllustration(height: 90),
        const SizedBox(height: 22),
        Text(title, style: t.display),
        const SizedBox(height: 10),
        Text(subtitle, style: t.bodyLarge.copyWith(color: p.textSecondary)),
      ],
    );
  }
}
