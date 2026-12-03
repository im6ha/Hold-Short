import 'package:flutter/material.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';

/// Rounded square icon tile in a screen header (filter button, Academy badge).
/// Tappable only when [onTap] is provided.
class HeaderIconTile extends StatelessWidget {
  const HeaderIconTile({super.key, required this.icon, this.onTap, this.tooltip, this.showDot = false});

  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;

  /// Small amber dot, e.g. to show that filters are active.
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final tile = Material(
      color: p.elevated,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 52,
          height: 52,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 26, color: p.cyan),
              if (showDot)
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: p.amber, shape: BoxShape.circle),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (tooltip == null) return tile;
    return Tooltip(message: tooltip!, child: tile);
  }
}
