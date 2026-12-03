import 'package:flutter/material.dart';
import 'package:hold_short/core/theme/app_theme.dart';

/// Vertical 01 / 02 / 03 list of the learner's choices (Debrief).
class DecisionTimeline extends StatelessWidget {
  const DecisionTimeline({super.key, required this.texts});

  final List<String> texts;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final last = texts.length - 1;

    return Column(
      children: [
        for (var i = 0; i < texts.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 30,
                  child: Column(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: p.elevated, shape: BoxShape.circle),
                        child: Text(
                          (i + 1).toString().padLeft(2, '0'),
                          style: t.caption.copyWith(
                            color: p.amberText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (i < last)
                        Expanded(child: Container(width: 1.5, color: p.border)),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: 5, bottom: i < last ? 22 : 0),
                    child: Text(texts[i], style: t.body),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
