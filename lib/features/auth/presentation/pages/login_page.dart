import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/demo_account.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_glass.dart';
import '../../../../core/theme/app_tokens.dart';
import '../bloc/auth_bloc.dart';
import 'otp_page.dart';

/// Brand glyph color for the Google button (official Google brand mark).
const Color _googleBlue = Color(0xFF4285F4);

/// iOS-native Phone (`+856`) + Google sign-in page for **GoGoDriving**.
class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    this.onPhoneSubmitted,
  });

  final void Function(String formattedPhone)? onPhoneSubmitted;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _submitPhone() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    final formatted = '+856 $digits';
    final callback = widget.onPhoneSubmitted;
    if (callback != null) {
      callback(formatted);
    } else {
      Navigator.of(context).push(
        CupertinoPageRoute<void>(
          builder: (_) => OtpPage(
            phoneNumber: formatted,
            onBack: () => Navigator.of(context).pop(),
          ),
        ),
      );
    }
  }

  void _signInAsDemo() {
    context.read<AuthBloc>().add(
          const AuthSignInRequested(
            email: DemoAccount.email,
            password: DemoAccount.password,
          ),
        );
  }

  void _signInWithGoogle() {
    context.read<AuthBloc>().add(const AuthGoogleSignInRequested());
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return CupertinoPageScaffold(
      backgroundColor: colors.base,
      child: GlassAmbientBackdrop(
        child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.lg,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    final loading = state is AuthLoading;
                    final errorMessage = state is AuthUnauthenticated
                        ? state.message
                        : null;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: colors.brand,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              LucideIcons.carFront,
                              color: Colors.white,
                              size: 26,
                              semanticLabel: 'GoGoDriving logo',
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Sign in to GoGoDriving',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs + 2),
                        Text(
                          'Enter your phone number or continue with Google',
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        GlassSurface(
                          tier: GlassTier.regular,
                          borderRadius: BorderRadius.circular(16),
                          showShadow: true,
                          child: CupertinoTextFormFieldRow(
                            key: const Key('phone_input_field'),
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            autofillHints: const [
                              AutofillHints.telephoneNumber,
                            ],
                            prefix: Container(
                              padding: const EdgeInsets.only(right: 12),
                              decoration: BoxDecoration(
                                border: Border(
                                  right: BorderSide(
                                    color: colors.lineStrong,
                                    width: 0.8,
                                  ),
                                ),
                              ),
                              child: Text(
                                '+856',
                                style: TextStyle(
                                  color: colors.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            placeholder: '20 5555 1234',
                            placeholderStyle: TextStyle(
                              color: colors.textMuted,
                            ),
                            style: TextStyle(
                              color: colors.textPrimary,
                              fontSize: 16,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: 14,
                            ),
                            validator: (value) {
                              final digits = (value ?? '')
                                  .replaceAll(RegExp(r'\D'), '');
                              if (digits.isEmpty) {
                                return 'Phone number is required';
                              }
                              if (digits.length < 8 || digits.length > 10) {
                                return 'Enter a valid Laos phone number';
                              }
                              return null;
                            },
                            onFieldSubmitted: (_) => _submitPhone(),
                          ),
                        ),
                        if (errorMessage != null &&
                            errorMessage.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm + 4,
                              vertical: AppSpacing.sm + 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.dangerTint,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.chip),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  LucideIcons.circleAlert,
                                  size: 18,
                                  color: colors.danger,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    errorMessage,
                                    style: TextStyle(
                                      color: colors.danger,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        Container(
                          height: AppTouchTarget.primaryCta,
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(AppRadius.button),
                            boxShadow: [
                              BoxShadow(
                                color: colors.brand.withValues(alpha: 0.30),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: CupertinoButton(
                            key: const Key('login_continue_button'),
                            padding: EdgeInsets.zero,
                            color: colors.brand,
                            disabledColor: colors.brand.withAlpha(77),
                            borderRadius:
                                BorderRadius.circular(AppRadius.button),
                            onPressed: loading ? null : _submitPhone,
                            child: loading
                                ? const CupertinoActivityIndicator(
                                    color: Colors.white,
                                  )
                                : const Text(
                                    'Continue',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 0.5,
                                color: colors.line,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm + 4,
                              ),
                              child: Text(
                                'or',
                                style: TextStyle(
                                  color: colors.textMuted,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                height: 0.5,
                                color: colors.line,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        SizedBox(
                          height: 48,
                          child: CupertinoButton(
                            padding: EdgeInsets.zero,
                            onPressed: loading ? null : _signInWithGoogle,
                            child: GlassSurface(
                              tier: GlassTier.regular,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.button),
                              child: Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 20,
                                      height: 20,
                                      alignment: Alignment.center,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _googleBlue,
                                      ),
                                      child: const Text(
                                        'G',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Text(
                                      'Continue with Google',
                                      style: TextStyle(
                                        color: colors.textPrimary,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm + 4),
                        SizedBox(
                          height: AppTouchTarget.min,
                          child: CupertinoButton(
                            padding: EdgeInsets.zero,
                            color: colors.accentTint,
                            borderRadius:
                                BorderRadius.circular(AppRadius.button),
                            onPressed: loading ? null : _signInAsDemo,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  LucideIcons.userRound,
                                  size: 17,
                                  color: colors.brand,
                                ),
                                const SizedBox(width: AppSpacing.xs + 2),
                                Text(
                                  'Use demo account',
                                  style: TextStyle(
                                    color: colors.brand,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Demo: ${DemoAccount.email} · ${DemoAccount.password}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }
}
