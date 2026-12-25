import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/demo_account.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_glass.dart';
import '../../../../core/theme/app_tokens.dart';
import '../bloc/auth_bloc.dart';

/// 6-digit OTP verification screen for phone sign-in.
///
/// Uses mock code `'123456'` while SMS OTP delivery is not yet connected.
class OtpPage extends StatefulWidget {
  const OtpPage({
    super.key,
    required this.phoneNumber,
    required this.onBack,
  });

  final String phoneNumber;
  final VoidCallback onBack;

  static const String mockOtp = '123456';

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  bool _resent = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _verify() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthBloc>().add(
          const AuthSignInRequested(
            email: DemoAccount.email,
            password: DemoAccount.password,
          ),
        );
  }

  void _resend() {
    setState(() {
      _resent = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return CupertinoPageScaffold(
      backgroundColor: colors.base,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: colors.surface.withAlpha(230),
        border: Border(bottom: BorderSide(color: colors.line, width: 0.5)),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: widget.onBack,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.chevronLeft,
                size: 21,
                color: colors.brand,
              ),
              Text(
                'Back',
                style: TextStyle(color: colors.brand, fontSize: 17),
              ),
            ],
          ),
        ),
        middle: Text(
          'Verify phone',
          style: TextStyle(
            color: colors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      child: GlassAmbientBackdrop(
        glowAlignment: const Alignment(0.7, -0.8),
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
                        Text(
                          'Verify your number',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs + 2),
                        Text(
                          'Enter the 6-digit code sent to ${widget.phoneNumber}',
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
                            key: const Key('otp_input_field'),
                            controller: _otpController,
                            keyboardType: TextInputType.number,
                            autofocus: true,
                            placeholder: '123456',
                            placeholderStyle: TextStyle(
                              color: colors.textMuted,
                            ),
                            style: TextStyle(
                              color: colors.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 4,
                            ),
                            textAlign: TextAlign.center,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: 14,
                            ),
                            validator: (value) {
                              final code = value?.trim() ?? '';
                              if (code.isEmpty) {
                                return 'Enter the 6-digit code';
                              }
                              if (code.length != 6) {
                                return 'Code must be 6 digits';
                              }
                              if (code != OtpPage.mockOtp) {
                                return 'Invalid code. Use 123456 for demo.';
                              }
                              return null;
                            },
                            onFieldSubmitted: (_) => _verify(),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Demo OTP: ${OtpPage.mockOtp}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.textMuted,
                            fontSize: 12,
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
                            key: const Key('otp_verify_button'),
                            padding: EdgeInsets.zero,
                            color: colors.brand,
                            disabledColor: colors.brand.withAlpha(77),
                            borderRadius:
                                BorderRadius.circular(AppRadius.button),
                            onPressed: loading ? null : _verify,
                            child: loading
                                ? const CupertinoActivityIndicator(
                                    color: Colors.white,
                                  )
                                : const Text(
                                    'Verify & continue',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Center(
                          child: CupertinoButton(
                            minimumSize: const Size(
                              AppTouchTarget.min,
                              AppTouchTarget.min,
                            ),
                            onPressed: loading ? null : _resend,
                            child: Text(
                              _resent ? 'Code resent' : 'Resend code',
                              style: TextStyle(
                                color: _resent
                                    ? colors.success
                                    : colors.brand,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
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
