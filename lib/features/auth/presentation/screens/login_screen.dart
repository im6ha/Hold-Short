import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/router/app_routes.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/core/widgets/core_widgets.dart';
import 'package:hold_short/features/auth/logic/google_sign_in_cubit.dart';
import 'package:hold_short/features/auth/logic/login_cubit.dart';
import 'package:hold_short/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:hold_short/features/auth/presentation/widgets/auth_header.dart';
import 'package:hold_short/features/auth/presentation/widgets/google_sign_in_section.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// Login. After a successful sign-in the router sends the user to Home.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<LoginCubit, LoginState>(
          builder: (context, state) {
            final cubit = context.read<LoginCubit>();
            final googleBusy = context.select((GoogleSignInCubit google) => google.state.isSubmitting);
            final busy = state.isSubmitting || googleBusy;
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 24, AppSpacing.screen, 24),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AuthHeader(
                      title: AppStrings.authWelcomeBack,
                      subtitle: AppStrings.loginSubtitle,
                    ),
                    const SizedBox(height: 28),
                    if (state.formError != null) ...[
                      AuthErrorBanner(message: state.formError!),
                      const SizedBox(height: 16),
                    ],
                    AppTextField(
                      key: const Key('login-email'),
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
                      key: const Key('login-password'),
                      controller: _password,
                      label: AppStrings.passwordLabel,
                      errorText: state.passwordError,
                      onChanged: cubit.passwordChanged,
                      onSubmitted: (_) => cubit.submit(),
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      isPassword: true,
                      enabled: !busy,
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: AppStrings.signIn,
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
                          Text(AppStrings.newToHoldShort, style: t.small),
                          TextButton(
                            onPressed: busy
                                ? null
                                : () => context.push(AppRoutes.register),
                            style: TextButton.styleFrom(foregroundColor: p.cyan),
                            child: Text(AppStrings.createAccountLink),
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
