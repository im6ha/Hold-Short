import 'package:flutter/material.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';

/// Amber call-to-action button with a trailing arrow.
/// Passing `onPressed: null` renders the disabled style from the spec.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.showArrow = true,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool showArrow;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final disabled = onPressed == null && !isLoading;
    final background = disabled ? p.elevated : p.amber;
    final foreground = disabled ? p.textSecondary : p.onAmber;

    Widget trailing = const SizedBox.shrink();
    if (isLoading) {
      trailing = SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
      );
    } else if (showArrow) {
      trailing = Icon(Icons.arrow_forward, size: 22, color: foreground);
    }

    return Semantics(
      button: true,
      enabled: !disabled,
      label: label,
      child: Material(
        color: background,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(AppRadius.button),
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          child: SizedBox(
            height: 52,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 48),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: context.text.button.copyWith(color: foreground),
                  ),
                ),
                Positioned(right: 20, child: trailing),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Outlined, low-emphasis button ("Continue with Free Version").
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
          side: BorderSide(color: p.border),
        ),
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            height: 52,
            width: double.infinity,
            child: Center(
              child: Text(label, style: context.text.button.copyWith(color: p.textPrimary)),
            ),
          ),
        ),
      ),
    );
  }
}
