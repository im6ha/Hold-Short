import 'package:flutter/material.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// Centered loading spinner used while dummy data "loads".
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: CircularProgressIndicator(color: context.palette.cyan, strokeWidth: 3),
      ),
    );
  }
}

/// Error message with a retry action.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, this.message, required this.onRetry});

  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, size: 40, color: p.textSecondary),
            const SizedBox(height: 12),
            Text(
              message ?? AppStrings.errorGeneric,
              textAlign: TextAlign.center,
              style: context.text.body.copyWith(color: p.textSecondary),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(foregroundColor: p.cyan),
              child: const Text(AppStrings.retry),
            ),
          ],
        ),
      ),
    );
  }
}
