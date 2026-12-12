import 'package:flutter/material.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';

/// Form-level error ("Incorrect email or password.", "Cannot reach the server...").
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return Semantics(
      liveRegion: true,
      child: AppCard(
        radius: AppRadius.button,
        borderColor: error,
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, size: 20, color: error),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: context.text.body)),
          ],
        ),
      ),
    );
  }
}
