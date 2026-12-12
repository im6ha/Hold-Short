import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/features/settings/logic/settings_cubit.dart';

/// Rebuilds a route's widget subtree when the selected app language changes.
/// Returning a new widget of the same type preserves its State and route-level
/// providers, unlike changing a key on the complete screen subtree.
class LocaleRebuilder extends StatelessWidget {
  const LocaleRebuilder({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (previous, current) => previous.locale != current.locale,
      builder: (context, state) => builder(context),
    );
  }
}
