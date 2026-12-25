import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_flavor.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

/// Full-page Account view (no map, no bottom sheet) styled as native iOS
/// Settings inset-grouped sections (`design.md` v4.0).
class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  String _paymentMethod = 'Cash';

  void _pickPaymentMethod(BuildContext context) {
    final options = const ['Cash', 'BCEL OnePay', 'Card'];
    showCupertinoModalPopup<void>(
      context: context,
      builder: (sheetContext) => CupertinoActionSheet(
        title: const Text('Default payment method'),
        actions: [
          for (final option in options)
            CupertinoActionSheetAction(
              onPressed: () {
                setState(() => _paymentMethod = option);
                Navigator.of(sheetContext).pop();
              },
              child: Text(
                option == _paymentMethod ? '$option ✓' : option,
              ),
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

  void _showSavedPlaces(BuildContext context) {
    _showInfoSheet(
      context,
      title: 'Saved places',
      rows: const [
        _SheetInfoItem(
          icon: CupertinoIcons.house_fill,
          title: 'Home',
          subtitle: 'Maple St 24, Vientiane',
        ),
        _SheetInfoItem(
          icon: CupertinoIcons.briefcase_fill,
          title: 'Work',
          subtitle: '3rd Ave 88, Vientiane',
        ),
      ],
    );
  }

  void _showHelpAndSafety(BuildContext context) {
    _showInfoSheet(
      context,
      title: 'Help & safety',
      rows: const [
        _SheetInfoItem(
          icon: CupertinoIcons.phone_fill,
          title: 'Police emergency',
          subtitle: 'Call 1191',
        ),
        _SheetInfoItem(
          icon: CupertinoIcons.heart_fill,
          title: 'Ambulance / Rescue',
          subtitle: 'Call 1195',
        ),
        _SheetInfoItem(
          icon: CupertinoIcons.chat_bubble_2_fill,
          title: 'GoGoDriving Support',
          subtitle: 'support@gogodriving.la',
        ),
      ],
    );
  }

  void _showInfoSheet(
    BuildContext context, {
    required String title,
    required List<_SheetInfoItem> rows,
  }) {
    final colors = AppColors.of(context);
    showCupertinoModalPopup<void>(
      context: context,
      builder: (sheetContext) => Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: colors.line, width: 0.5)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm + 2,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.lineStrong,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  decoration: BoxDecoration(
                    color: colors.base,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.line, width: 0.5),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < rows.length; i++) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm + 4,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: colors.cardSubtle,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Icon(
                                  rows[i].icon,
                                  size: 17,
                                  color: colors.brand,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm + 4),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      rows[i].title,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      rows[i].subtitle,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (i < rows.length - 1)
                          Padding(
                            padding: const EdgeInsets.only(left: 58),
                            child: Container(height: 0.5, color: colors.line),
                          ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: AppTouchTarget.min,
                  child: CupertinoButton(
                    padding: EdgeInsets.zero,
                    color: colors.cardSubtle,
                    borderRadius: BorderRadius.circular(AppRadius.button),
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: Text(
                      'Done',
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    final authBloc = context.read<AuthBloc>();
    showCupertinoModalPopup<void>(
      context: context,
      builder: (sheetContext) => CupertinoActionSheet(
        title: const Text('Sign out of GoGoDriving?'),
        message: const Text(
          'You will need to sign in again to request a ride.',
        ),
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
    final versionLabel =
        'GoGoDriving · v0.1.0${AppConfig.current.isDev ? ' (Dev)' : ''}';

    return CupertinoPageScaffold(
      backgroundColor: colors.base,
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
            backgroundColor: colors.surface.withValues(alpha: 0.90),
            border: Border(
              bottom: BorderSide(color: colors.line, width: 0.5),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              100,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Profile card
                _GroupedCard(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors.brand,
                          ),
                          child: Text(
                            initial,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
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
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              CupertinoIcons.star_fill,
                              size: 13,
                              color: colors.warning,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '5.0',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Payment section
                const _SectionHeader(label: 'PAYMENT'),
                _GroupedCard(
                  child: _AccountRow(
                    icon: CupertinoIcons.money_dollar_circle,
                    iconColor: colors.success,
                    title: 'Payment method',
                    trailingText: _paymentMethod,
                    onTap: () => _pickPaymentMethod(context),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Preferences section
                const _SectionHeader(label: 'PREFERENCES'),
                _GroupedCard(
                  child: Column(
                    children: [
                      _AccountRow(
                        icon: CupertinoIcons.bookmark_fill,
                        iconColor: colors.brand,
                        title: 'Saved places',
                        trailingText: 'Home, Work',
                        onTap: () => _showSavedPlaces(context),
                      ),
                      _rowDivider(colors),
                      _AccountRow(
                        icon: CupertinoIcons.globe,
                        iconColor: colors.textSecondary,
                        title: 'Language',
                        trailingText: 'English',
                      ),
                      _rowDivider(colors),
                      _AccountRow(
                        icon: CupertinoIcons.shield_fill,
                        iconColor: colors.warning,
                        title: 'Help & safety',
                        onTap: () => _showHelpAndSafety(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Sign out destructive section
                _GroupedCard(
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
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: colors.dangerTint,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            CupertinoIcons.square_arrow_right,
                            size: 17,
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
                  versionLabel,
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
    );
  }

  Widget _rowDivider(AppColorPalette colors) {
    return Padding(
      padding: const EdgeInsets.only(left: 58),
      child: Container(height: 0.5, color: colors.line),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.xs,
        bottom: AppSpacing.sm - 2,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
          color: colors.textSecondary,
        ),
      ),
    );
  }
}

class _GroupedCard extends StatelessWidget {
  const _GroupedCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.line, width: 0.5),
      ),
      child: child,
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.trailingText,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? trailingText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final rowContent = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 17,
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
          if (onTap != null)
            Icon(
              CupertinoIcons.chevron_forward,
              size: 15,
              color: colors.textMuted,
            ),
        ],
      ),
    );

    if (onTap == null) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 50),
        child: rowContent,
      );
    }

    return CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: const Size(double.infinity, 50),
      onPressed: onTap,
      child: rowContent,
    );
  }
}

class _SheetInfoItem {
  const _SheetInfoItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;
}
