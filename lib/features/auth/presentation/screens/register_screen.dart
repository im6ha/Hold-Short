import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/router/app_routes.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/auth/logic/google_sign_in_cubit.dart';
import 'package:hold_short/features/auth/logic/register_cubit.dart';
import 'package:hold_short/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:hold_short/features/auth/presentation/widgets/auth_header.dart';
import 'package:hold_short/features/auth/presentation/widgets/google_sign_in_section.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// Registration. After success the router sends the new user to Home.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nickname = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  @override
  void dispose() {
    _nickname.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<RegisterCubit, RegisterState>(
          builder: (context, state) {
            final cubit = context.read<RegisterCubit>();
            final googleBusy = context.select((GoogleSignInCubit google) => google.state.isSubmitting);
            final busy = state.isSubmitting || googleBusy;
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 8, AppSpacing.screen, 24),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        tooltip: AppStrings.back,
                        onPressed: busy ? null : () => _goBack(context),
                        padding: EdgeInsets.zero,
                        alignment: Alignment.centerLeft,
                        icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: p.textPrimary),
                      ),
                    ),
                    const SizedBox(height: 4),
                    AuthHeader(
                      title: AppStrings.registerTitle,
                      subtitle: AppStrings.registerSubtitle,
                    ),
                    const SizedBox(height: 28),
                    if (state.formError != null) ...[
                      AuthErrorBanner(message: state.formError!),
                      const SizedBox(height: 16),
                    ],
                    AppTextField(
                      key: const Key('register-nickname'),
                      controller: _nickname,
                      label: AppStrings.nicknameLabel,
                      hint: AppStrings.nicknameHint,
                      helperText: AppStrings.nicknameHelper,
                      errorText: state.nicknameError,
                      onChanged: cubit.nicknameChanged,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.nickname],
                      enabled: !busy,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      key: const Key('register-email'),
                      controller: _email,
                      label: AppStrings.emailFieldLabel,
                      hint: AppStrings.emailHint,
                      errorText: state.emailError,
                      onChanged: cubit.emailChanged,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      enabled: !busy,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      key: const Key('register-password'),
                      controller: _password,
                      label: AppStrings.passwordLabel,
                      helperText:
                          AppStrings.passwordLengthHint(AppConstants.passwordMinLength),
                      errorText: state.passwordError,
                      onChanged: cubit.passwordChanged,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                      isPassword: true,
                      enabled: !busy,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      key: const Key('register-confirm'),
                      controller: _confirm,
                      label: AppStrings.confirmPasswordLabel,
                      errorText: state.confirmError,
                      onChanged: cubit.confirmPasswordChanged,
                      onSubmitted: (_) => cubit.submit(),
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.newPassword],
                      isPassword: true,
                      enabled: !busy,
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: AppStrings.createAccount,
                      isLoading: state.isSubmitting,
                      onPressed: busy ? null : cubit.submit,
                    ),
                    GoogleSignInSection(enabled: !state.isSubmitting),
                    const SizedBox(height: 16),
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(AppStrings.alreadyHaveAccount, style: t.small),
                          TextButton(
                            onPressed: busy ? null : () => _goBack(context),
                            style: TextButton.styleFrom(foregroundColor: p.cyan),
                            child: Text(AppStrings.signInLink),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
