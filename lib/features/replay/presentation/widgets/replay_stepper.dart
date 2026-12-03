import 'package:flutter/material.dart';
import 'package:hold_short/core/theme/app_theme.dart';

/// Numbered progress stepper: done / current steps are amber.
class ReplayStepper extends StatelessWidget {
  const ReplayStepper({super.key, required this.total, required this.current});

  final int total;

  /// Zero-based index of the current decision.
  final int current;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        for (var i = 0; i < total; i++) ...[
          _StepDot(number: i + 1, done: i < current, active: i == current),
          if (i < total - 1)
            Expanded(
              child: Container(height: 2, color: i < current ? p.amber : p.border),
            ),
        ],
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.number, required this.done, required this.active});

  final int number;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final filled = done || active;
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? p.amber : p.elevated,
        border: Border.all(color: filled ? p.amber : p.border),
      ),
      child: done
          ? Icon(Icons.check, size: 15, color: p.onAmber)
          : Text(
              '$number',
              style: context.text.caption.copyWith(
                fontWeight: FontWeight.w700,
                color: filled ? p.onAmber : p.textSecondary,
              ),
            ),
    );
  }
}
