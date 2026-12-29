import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_glass.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../account/domain/entities/account_settings.dart';
import '../../../account/presentation/bloc/account_bloc.dart';
import '../../../account/presentation/pages/edit_profile_page.dart';
import '../../../account/presentation/pages/safety_page.dart';
import '../../../account/presentation/pages/settings_page.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../history/domain/entities/trip_history_entry.dart';
import '../../domain/entities/driver_job.dart';
import '../bloc/driver_bloc.dart';

/// Driver Mode `Account` tab containing live Earnings summary, Vehicle info,
/// mode switcher back to Rider Mode, Settings, Safety, and Sign out.
class DriverAccountPage extends StatelessWidget {
  const DriverAccountPage({super.key, this.driverBloc});

  final DriverBloc? driverBloc;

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
    final accountData = AccountBloc.watchData(context);
    final displayName = (accountData?.profile.displayName.isNotEmpty ?? false)
        ? accountData!.profile.displayName
        : 'Somchai Driver';
    final initial = displayName.substring(0, 1).toUpperCase();

    final resolvedBloc = driverBloc ?? DriverBloc.maybeOf(context);
    final earnings =
        resolvedBloc?.state.earnings ?? DriverEarningsSummary.initialSeed;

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
                // Profile card
                _Card(
                  child: CupertinoButton(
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
                                strings.driverRoleLabel,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          LucideIcons.chevronRight,
                          size: 16,
                          color: colors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Earnings section (lives inside Driver Account tab)
                _SectionLabel(strings.earningsSection),
                _Card(
                  child: resolvedBloc != null
                      ? BlocBuilder<DriverBloc, DriverState>(
                          bloc: resolvedBloc,
                          builder: (_, s) => _EarningsRows(
                            earnings: s.earnings,
                          ),
                        )
                      : _EarningsRows(earnings: earnings),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Vehicle section
                _SectionLabel(strings.vehicleSection),
                _Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.carFront,
                          size: 20,
                          color: colors.textPrimary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            accountData?.driverProfile?.vehicleSummary ??
                                'Toyota Vios · White · LP 1234',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Mode Switcher
                _SectionLabel(strings.modeSection),
                _Card(
                  child: _ActionRow(
                    key: const Key('driver_switch_to_rider'),
                    icon: LucideIcons.repeat,
                    title: strings.switchToRiderMode,
                    onTap: () => AccountBloc.maybeOf(context)
                        ?.add(const AccountRoleUpdated(AppRole.rider)),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Preferences
                _SectionLabel(strings.preferencesSection),
                _Card(
                  child: Column(
                    children: [
                      _ActionRow(
                        icon: LucideIcons.settings,
                        title: strings.settings,
                        onTap: () => _push(context, const SettingsPage()),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 48),
                        child: Container(height: 0.5, color: colors.line),
                      ),
                      _ActionRow(
                        icon: LucideIcons.shield,
                        title: strings.helpAndSafety,
                        onTap: () => _push(context, const SafetyPage()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Sign out
                _Card(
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
              ]),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _EarningsRows extends StatelessWidget {
  const _EarningsRows({required this.earnings});

  final DriverEarningsSummary earnings;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.todayEarnings,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '₭ ${TripHistoryEntry.formatKip(earnings.todayFareKip)}',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${earnings.todayTrips} trips',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: colors.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.md),
          child: Container(height: 0.5, color: colors.line),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  strings.weekEarnings,
                  style: TextStyle(
                    fontSize: 14.5,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              Text(
                '₭ ${TripHistoryEntry.formatKip(earnings.weekFareKip)} · ${earnings.weekTrips} trips',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.xs,
        bottom: AppSpacing.sm - 2,
      ),
      child: Text(
        text,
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

class _Card extends StatelessWidget {
  const _Card({required this.child});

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

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return CupertinoButton(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      minimumSize: const Size(AppTouchTarget.min, 50),
      onPressed: onTap,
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
            child: Icon(icon, size: 18, color: colors.textPrimary),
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
          Icon(
            LucideIcons.chevronRight,
            size: 16,
            color: colors.textMuted,
          ),
        ],
      ),
    );
  }
}
