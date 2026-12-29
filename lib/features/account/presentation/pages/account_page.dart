import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/config/app_flavor.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_glass.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../driver/presentation/pages/driver_onboarding_page.dart';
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
    final strings = AppStrings.of(context);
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
      child: GlassAmbientBackdrop(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            CupertinoSliverNavigationBar(
              transitionBetweenRoutes: false,
              largeTitle: Text(
                strings.accountTitle,
                style: TextStyle(color: colors.textPrimary),
              ),
              backgroundColor: colors.surface.withValues(alpha: 0.72),
              border: Border(
                bottom: BorderSide(color: colors.line, width: 0.5),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                116,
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
                              LucideIcons.star,
                              size: 13,
                              color: colors.textSecondary,
                            ),
                            const SizedBox(width: 4),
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
                              LucideIcons.chevronRight,
                              size: 16,
                              color: colors.textMuted,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Preferences section
                _SectionHeader(label: strings.preferencesSection),
                _GroupedCard(
                  child: Column(
                    children: [
                      _AccountRow(
                        icon: LucideIcons.bookmark,
                        title: strings.savedPlaces,
                        trailingText: savedPlacesSummary,
                        onTap: () => _push(context, const SavedPlacesPage()),
                      ),
                      _rowDivider(colors),
                      _AccountRow(
                        icon: LucideIcons.settings,
                        title: strings.settings,
                        trailingText: '$appearanceLabel · $languageLabel',
                        onTap: () => _push(context, const SettingsPage()),
                      ),
                      _rowDivider(colors),
                      _AccountRow(
                        icon: LucideIcons.shield,
                        title: strings.helpAndSafety,
                        onTap: () => _push(context, const SafetyPage()),
                      ),
                      _rowDivider(colors),
                      switch (accountData?.driverStatus ??
                          DriverApplicationStatus.notApplied) {
                        DriverApplicationStatus.approved => _AccountRow(
                            key: const Key('account_switch_to_driver'),
                            icon: LucideIcons.carFront,
                            title: strings.switchToDriverMode,
                            onTap: () => AccountBloc.maybeOf(context)
                                ?.add(const AccountRoleUpdated(AppRole.driver)),
                          ),
                        DriverApplicationStatus.pendingReview => _AccountRow(
                            key: const Key('account_driver_pending'),
                            icon: LucideIcons.clock,
                            title: strings.applicationPending,
                            onTap: () =>
                                _push(context, const DriverOnboardingPage()),
                          ),
                        DriverApplicationStatus.notApplied => _AccountRow(
                            key: const Key('account_become_driver'),
                            icon: LucideIcons.carFront,
                            title: strings.becomeADriver,
                            onTap: () =>
                                _push(context, const DriverOnboardingPage()),
                          ),
                      },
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
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors.dangerTint,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            LucideIcons.logOut,
                            size: 18,
                            color: colors.danger,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          strings.signOut,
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
      ),
    );
  }

  Widget _rowDivider(AppColorPalette colors) {
    return Padding(
      padding: const EdgeInsets.only(left: 64),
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
    return GlassSurface(
      tier: GlassTier.regular,
      borderRadius: BorderRadius.circular(22),
      showShadow: true,
      child: child,
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({
    super.key,
    required this.icon,
    required this.title,
    this.trailingText,
    this.onTap,
  });

  final IconData icon;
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
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.cardSubtle.withValues(alpha: 0.72),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 18,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(width: 12),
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
              LucideIcons.chevronRight,
              size: 16,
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
