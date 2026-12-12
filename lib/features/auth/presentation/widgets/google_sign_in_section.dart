import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hold_short/core/constants/app_constants.dart';
import 'package:hold_short/core/theme/app_theme.dart';
import 'package:hold_short/features/auth/logic/google_sign_in_cubit.dart';
import 'package:hold_short/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:hold_short/l10n/app_strings.dart';

/// "---- or ----" + "Continue with Google". Renders nothing when Google
/// sign-in is not configured.
class GoogleSignInSection extends StatelessWidget {
  const GoogleSignInSection({super.key, this.enabled = true});

  /// False while the e-mail form is being submitted.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<GoogleSignInCubit>();
    if (!cubit.isAvailable) return const SizedBox.shrink();

    final p = context.palette;
    final t = context.text;

    return BlocBuilder<GoogleSignInCubit, GoogleSignInState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(AppStrings.orSeparator, style: t.small),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 24),
            if (state.errorMessage != null) ...[
              AuthErrorBanner(message: state.errorMessage!),
              const SizedBox(height: 16),
            ],
            Semantics(
              button: true,
              label: AppStrings.continueWithGoogle,
              child: Material(
                color: Colors.transparent,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.button),
                  side: BorderSide(color: p.border),
                ),
                child: InkWell(
                  onTap: enabled && !state.isSubmitting ? cubit.signIn : null,
                  child: SizedBox(
                    height: 52,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (state.isSubmitting)
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: p.cyan),
                          )
                        else
                          const _GoogleMark(),
                        const SizedBox(width: 12),
                        Text(
                          AppStrings.continueWithGoogle,
                          style: t.button.copyWith(color: p.textPrimary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Neutral stand-in for the Google "G". For a release build replace it with
/// the official asset (Google's sign-in branding guidelines require it).
class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      child: const Text(
        'G',
        style: TextStyle(
          color: Color(0xFF4285F4),
          fontWeight: FontWeight.w800,
          fontSize: 14,
          height: 1,
        ),
      ),
    );
  }
}
