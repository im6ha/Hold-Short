import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/features/incidents/logic/incident_library_cubit.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// Search box. The text controller is local UI state; the query itself
/// lives in [IncidentLibraryCubit].
class IncidentSearchField extends StatefulWidget {
  const IncidentSearchField({super.key});

  @override
  State<IncidentSearchField> createState() => _IncidentSearchFieldState();
}

class _IncidentSearchFieldState extends State<IncidentSearchField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.button),
      borderSide: BorderSide(color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;

    return BlocListener<IncidentLibraryCubit, IncidentLibraryState>(
      // Keep the box in sync when filters are reset from elsewhere.
      listenWhen: (previous, current) =>
          previous.query != current.query && current.query != _controller.text,
      listener: (context, state) => _controller.text = state.query,
      child: TextField(
        controller: _controller,
        onChanged: (value) => context.read<IncidentLibraryCubit>().setQuery(value),
        textInputAction: TextInputAction.search,
        style: t.bodyLarge,
        decoration: InputDecoration(
          hintText: AppStrings.searchHint,
          hintStyle: t.bodyLarge.copyWith(color: p.textSecondary),
          prefixIcon: Icon(Icons.search, color: p.textSecondary),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return IconButton(
                icon: Icon(Icons.close, color: p.textSecondary),
                onPressed: () {
                  _controller.clear();
                  context.read<IncidentLibraryCubit>().setQuery('');
                },
              );
            },
          ),
          filled: true,
          fillColor: p.card,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
          border: _border(p.border),
          enabledBorder: _border(p.border),
          focusedBorder: _border(p.cyan),
        ),
      ),
    );
  }
}
