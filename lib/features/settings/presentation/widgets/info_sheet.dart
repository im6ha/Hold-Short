import 'package:flutter/material.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// Bottom sheet with a title and a few paragraphs of text
/// (About, Educational Disclaimer, Privacy Policy).
Future<void> showInfoSheet(
  BuildContext context, {
  required String title,
  required List<String> paragraphs,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _InfoSheet(title: title, paragraphs: paragraphs),
  );
}

class _InfoSheet extends StatelessWidget {
  const _InfoSheet({required this.title, required this.paragraphs});

  final String title;
  final List<String> paragraphs;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 24, AppSpacing.screen, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: t.sectionTitle),
          const SizedBox(height: 16),
          for (final paragraph in paragraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(paragraph, style: t.bodyLarge.copyWith(color: p.textSecondary)),
            ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: AppStrings.close,
            showArrow: false,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
