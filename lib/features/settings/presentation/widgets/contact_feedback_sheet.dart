import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/config/app_config.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/settings/logic/feedback_form_cubit.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// Opens the "Contact & Feedback" form. Sending is simulated.
Future<void> showContactFeedbackSheet(BuildContext context) {
  final messenger = ScaffoldMessenger.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => BlocProvider(
      create: (_) => FeedbackFormCubit(),
      child: ContactFeedbackSheet(
        onSent: () => messenger.showSnackBar(
          const SnackBar(content: Text(AppStrings.feedbackSent)),
        ),
      ),
    ),
  );
}

class ContactFeedbackSheet extends StatefulWidget {
  const ContactFeedbackSheet({super.key, required this.onSent});

  final VoidCallback onSent;

  @override
  State<ContactFeedbackSheet> createState() => _ContactFeedbackSheetState();
}

class _ContactFeedbackSheetState extends State<ContactFeedbackSheet> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _message = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _message.dispose();
    super.dispose();
  }

  InputDecoration _decoration(
    BuildContext context, {
    required String label,
    required String hint,
    String? error,
  }) {
    final p = context.palette;
    final t = context.text;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
          borderSide: BorderSide(color: color),
        );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      errorText: error,
      labelStyle: t.small,
      hintStyle: t.body.copyWith(color: p.textSecondary),
      floatingLabelStyle: t.small.copyWith(color: p.cyan),
      filled: true,
      fillColor: p.background,
      border: border(p.border),
      enabledBorder: border(p.border),
      focusedBorder: border(p.cyan),
      errorBorder: border(Theme.of(context).colorScheme.error),
      focusedErrorBorder: border(Theme.of(context).colorScheme.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;

    return BlocConsumer<FeedbackFormCubit, FeedbackFormState>(
      listenWhen: (previous, current) =>
          previous.status != FeedbackStatus.success && current.status == FeedbackStatus.success,
      listener: (context, state) {
        Navigator.of(context).pop();
        widget.onSent();
      },
      builder: (context, state) {
        final cubit = context.read<FeedbackFormCubit>();
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screen,
            24,
            AppSpacing.screen,
            24 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(AppStrings.contactFeedback, style: t.sectionTitle)),
                  IconButton(
                    tooltip: AppStrings.close,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close, color: p.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(AppStrings.feedbackIntro, style: t.small),
              const SizedBox(height: 20),
              TextField(
                controller: _email,
                onChanged: cubit.emailChanged,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                style: t.bodyLarge,
                decoration: _decoration(
                  context,
                  label: AppStrings.emailLabel,
                  hint: AppStrings.emailHint,
                  error: state.emailError,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _message,
                onChanged: cubit.messageChanged,
                keyboardType: TextInputType.multiline,
                minLines: 4,
                maxLines: 6,
                style: t.bodyLarge,
                decoration: _decoration(
                  context,
                  label: AppStrings.messageLabel,
                  hint: AppStrings.messageHint,
                  error: state.messageError,
                ),
              ),
              const SizedBox(height: 8),
              Text(AppConfig.contactEmail, style: t.caption),
              const SizedBox(height: 16),
              PrimaryButton(
                label: AppStrings.sendFeedback,
                showArrow: false,
                isLoading: state.isSubmitting,
                onPressed: cubit.submit,
              ),
            ],
          ),
        );
      },
    );
  }
}
