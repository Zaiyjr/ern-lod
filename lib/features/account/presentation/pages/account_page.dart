import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_flavor.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/account_settings.dart';
import '../bloc/account_bloc.dart';
import 'edit_profile_page.dart';
import 'safety_page.dart';
import 'saved_places_page.dart';
import 'settings_page.dart';

/// Full-page Account view (no map, no bottom sheet) styled as native iOS
/// Settings inset-grouped sections, backed by [AccountBloc] (`design.md` v4.0).
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(
      CupertinoPageRoute<void>(builder: (_) => page),
    );
  }

  void _pickPaymentMethod(BuildContext context, String current) {
    final bloc = AccountBloc.maybeOf(context);
    const options = ['Cash', 'BCEL OnePay', 'Card'];
    showCupertinoModalPopup<void>(
      context: context,
      builder: (sheetContext) => CupertinoActionSheet(
        title: const Text('Default payment method'),
        actions: [
          for (final option in options)
            CupertinoActionSheetAction(
              onPressed: () {
                bloc?.add(AccountPaymentMethodUpdated(option));
                Navigator.of(sheetContext).pop();
              },
              child: Text(option == current ? '$option ✓' : option),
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
    final authUser = authState is AuthAuthenticated ? authState.user : null;
    final accountData = AccountBloc.watchData(context);

    final displayName = (accountData?.profile.displayName.isNotEmpty ?? false)
        ? accountData!.profile.displayName
        : (authUser?.displayName?.trim().isNotEmpty ?? false)
            ? authUser!.displayName!.trim()
            : 'GoGoDriving Rider';
    final subtitle = (accountData?.profile.phone.isNotEmpty ?? false)
        ? accountData!.profile.phone
        : (authUser?.email ?? 'Not signed in');
    final initial = displayName.substring(0, 1).toUpperCase();

    final paymentMethod = accountData?.paymentMethod ?? 'Cash';
    final savedPlacesSummary = accountData == null
        ? 'Home, Work'
        : accountData.savedPlaces.take(2).map((p) => p.label).join(', ');
    final appearanceLabel =
        (accountData?.appearance ?? AppAppearance.system).label;
    final languageLabel = (accountData?.language ?? AppLanguage.english).label;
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
                // Profile card (taps to EditProfilePage)
                _GroupedCard(
                  child: CupertinoButton(
                    key: const Key('account_profile_card'),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    onPressed: () => _push(context, const EditProfilePage()),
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
                                subtitle,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: colors.textSecondary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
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
                            const SizedBox(width: 8),
                            Icon(
                              CupertinoIcons.chevron_forward,
                              size: 15,
                              color: colors.textMuted,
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
                    trailingText: paymentMethod,
                    onTap: () => _pickPaymentMethod(context, paymentMethod),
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
                        trailingText: savedPlacesSummary,
                        onTap: () => _push(context, const SavedPlacesPage()),
                      ),
                      _rowDivider(colors),
                      _AccountRow(
                        icon: CupertinoIcons.gear_solid,
                        iconColor: colors.textSecondary,
                        title: 'Settings',
                        trailingText: '$appearanceLabel · $languageLabel',
                        onTap: () => _push(context, const SettingsPage()),
                      ),
                      _rowDivider(colors),
                      _AccountRow(
                        icon: CupertinoIcons.shield_fill,
                        iconColor: colors.warning,
                        title: 'Help & safety',
                        onTap: () => _push(context, const SafetyPage()),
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
                      AppTouchTarget.min,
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
            Flexible(
              child: Text(
                trailingText!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  color: colors.textSecondary,
                ),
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
      minimumSize: const Size(AppTouchTarget.min, 50),
      onPressed: onTap,
      child: rowContent,
    );
  }
}
