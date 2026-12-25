import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_glass.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

/// Full-page Account view (no map, no bottom sheet) following GoGoDriving
/// Design System v4.0 (iOS Liquid Glass + Red Theme).
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  void _confirmSignOut(BuildContext context) {
    final authBloc = context.read<AuthBloc>();
    showCupertinoModalPopup<void>(
      context: context,
      builder: (sheetContext) => CupertinoActionSheet(
        title: const Text('Sign out of GoGoDriving?'),
        message: const Text('You will need to sign in again to request a ride.'),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.of(sheetContext).pop();
              authBloc.add(const AuthSignOutRequested());
            },
            child: const Text('Sign out'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(sheetContext).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final authState = context.watch<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final displayName = (user?.displayName?.trim().isNotEmpty ?? false)
        ? user!.displayName!.trim()
        : 'GoGoDriving Rider';
    final email = user?.email ?? 'Not signed in';
    final initial = displayName.substring(0, 1).toUpperCase();

    return CupertinoPageScaffold(
      backgroundColor: colors.base,
      child: GlassAmbientBackdrop(
        glowAlignment: const Alignment(-0.7, -0.85),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            CupertinoSliverNavigationBar(
              largeTitle: Text(
                'Account',
                style: TextStyle(color: colors.textPrimary),
              ),
              backgroundColor: colors.surface.withValues(alpha: 0.78),
              border: Border(
                bottom: BorderSide(color: colors.line, width: 0.5),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                110,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Profile card
                  GlassSurface(
                    tier: GlassTier.regular,
                    borderRadius: BorderRadius.circular(16),
                    showShadow: true,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors.brand,
                          ),
                          child: Text(
                            initial,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                email,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          CupertinoIcons.chevron_forward,
                          size: 16,
                          color: colors.textMuted,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Payment section
                  GlassSurface(
                    tier: GlassTier.regular,
                    borderRadius: BorderRadius.circular(16),
                    showShadow: true,
                    child: _AccountRow(
                      icon: CupertinoIcons.money_dollar_circle,
                      iconColor: colors.success,
                      title: 'Payment',
                      trailingText: 'Cash (Default)',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Preferences section
                  GlassSurface(
                    tier: GlassTier.regular,
                    borderRadius: BorderRadius.circular(16),
                    showShadow: true,
                    child: Column(
                      children: [
                        _AccountRow(
                          icon: CupertinoIcons.bookmark_fill,
                          iconColor: colors.brand,
                          title: 'Saved places',
                        ),
                        _rowDivider(colors),
                        _AccountRow(
                          icon: CupertinoIcons.gear_solid,
                          iconColor: colors.textSecondary,
                          title: 'Settings',
                        ),
                        _rowDivider(colors),
                        _AccountRow(
                          icon: CupertinoIcons.shield_fill,
                          iconColor: colors.warning,
                          title: 'Help & safety',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Sign out destructive row
                  GlassSurface(
                    tier: GlassTier.regular,
                    borderRadius: BorderRadius.circular(16),
                    showShadow: true,
                    child: CupertinoButton(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm + 4,
                      ),
                      minimumSize: const Size(
                        double.infinity,
                        AppTouchTarget.min + 4,
                      ),
                      onPressed: () => _confirmSignOut(context),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: colors.dangerTint,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              CupertinoIcons.square_arrow_right,
                              size: 18,
                              color: colors.danger,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm + 4),
                          Text(
                            'Sign out',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: colors.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'GoGoDriving · Version 0.1.0',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.textMuted,
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rowDivider(AppColorPalette colors) {
    return Padding(
      padding: const EdgeInsets.only(left: 60),
      child: Container(height: 0.5, color: colors.line),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.trailingText,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 50),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 2,
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                size: 18,
                color: iconColor,
              ),
            ),
            const SizedBox(width: AppSpacing.sm + 4),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: colors.textPrimary,
                ),
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: TextStyle(
                  fontSize: 14,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(width: AppSpacing.xs + 2),
            ],
            Icon(
              CupertinoIcons.chevron_forward,
              size: 16,
              color: colors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
