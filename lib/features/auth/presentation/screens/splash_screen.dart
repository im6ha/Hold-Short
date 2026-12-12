import 'package:flutter/material.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// Shown for a moment while the saved session is checked.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.text;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppStrings.appNameUpper,
                style: t.screenTitle.copyWith(fontSize: 28, letterSpacing: 0.4),
              ),
              const SizedBox(height: 4),
              Semantics(label: AppStrings.checkingSession, child: const LoadingView()),
            ],
          ),
        ),
      ),
    );
  }
}
