import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/features/settings/logic/settings_cubit.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// Bottom navigation: Home / Incidents / Academy / Logbook.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({super.key, required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (previous, current) => previous.locale != current.locale,
      builder: (context, state) {
        final items = <_NavItem>[
          _NavItem(AppStrings.navHome, Icons.home_outlined),
          _NavItem(AppStrings.navIncidents, Icons.slow_motion_video_outlined),
          _NavItem(AppStrings.navAcademy, Icons.headphones_outlined),
          _NavItem(AppStrings.navLogbook, Icons.menu_book_outlined),
        ];
        final p = context.palette;

        return DecoratedBox(
          decoration: BoxDecoration(border: Border(top: BorderSide(color: p.border))),
          child: Material(
            color: p.card,
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 68,
                child: Row(
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(
                        child: _NavButton(
                          item: items[i],
                          selected: i == currentIndex,
                          onTap: () => onTap(i),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavItem {
  const _NavItem(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.selected, required this.onTap});

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = selected ? p.amberText : p.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.icon, size: 26, color: color),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: context.text.navLabel.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
