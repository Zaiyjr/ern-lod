import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/account_settings.dart';
import '../bloc/account_bloc.dart';

/// iOS Settings-style sub-page: Appearance (System/Light/Dark), Language,
/// Notifications, Legal (Privacy/Terms), and App Store-required Delete Account.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  void _pickLanguage(BuildContext context, AppLanguage current) {
    final bloc = AccountBloc.maybeOf(context);
    showCupertinoModalPopup<void>(
      context: context,
      builder: (sheetContext) => CupertinoActionSheet(
        title: const Text('App language'),
        actions: [
          for (final lang in AppLanguage.values)
            CupertinoActionSheetAction(
              onPressed: () {
                bloc?.add(AccountLanguageUpdated(lang));
                Navigator.of(sheetContext).pop();
              },
              child: Text(lang == current ? '${lang.label} ✓' : lang.label),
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

  void _showLegalModal(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(title),
        content: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(body),
        ),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAccount(BuildContext context) {
    final accountBloc = AccountBloc.maybeOf(context);
    final authBloc = context.read<AuthBloc>();

    showCupertinoModalPopup<void>(
      context: context,
      builder: (sheetContext) => CupertinoActionSheet(
        title: const Text('Delete GoGoDriving account?'),
        message: const Text(
          'This removes your profile, saved places, and trusted contacts from this device and signs you out. This action cannot be undone.',
        ),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.of(sheetContext).pop();
              accountBloc?.add(const AccountDeleted());
              authBloc.add(const AuthSignOutRequested());
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: const Text('Delete account'),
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
    final data = AccountBloc.watchData(context);
    final appearance = data?.appearance ?? AppAppearance.system;
    final language = data?.language ?? AppLanguage.english;
    final notifications = data?.notificationsEnabled ?? true;

    return CupertinoPageScaffold(
      backgroundColor: colors.base,
      navigationBar: CupertinoNavigationBar(
        previousPageTitle: strings.accountTitle,
        middle: Text(
          strings.settings,
          style: TextStyle(color: colors.textPrimary),
        ),
        backgroundColor: colors.surface.withValues(alpha: 0.90),
        border: Border(bottom: BorderSide(color: colors.line, width: 0.5)),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          children: [
            _sectionLabel(colors, strings.appearanceSection),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.line, width: 0.5),
              ),
              child: SizedBox(
                width: double.infinity,
                child: CupertinoSlidingSegmentedControl<AppAppearance>(
                  groupValue: appearance,
                  backgroundColor: colors.cardSubtle,
                  thumbColor: colors.surface,
                  onValueChanged: (value) {
                    if (value == null) return;
                    AccountBloc.maybeOf(context)
                        ?.add(AccountAppearanceUpdated(value));
                  },
                  children: {
                    for (final mode in AppAppearance.values)
                      mode: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          mode.label,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                  },
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            _sectionLabel(colors, strings.preferencesSection),
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.line, width: 0.5),
              ),
              child: Column(
                children: [
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm + 2,
                    ),
                    minimumSize: const Size(AppTouchTarget.min, 50),
                    onPressed: () => _pickLanguage(context, language),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            strings.languageSection,
                            style: TextStyle(
                              fontSize: 16,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          language.label,
                          style: TextStyle(
                            fontSize: 14.5,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          LucideIcons.chevronRight,
                          size: 16,
                          color: colors.textMuted,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: AppSpacing.md),
                    child: Container(height: 0.5, color: colors.line),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            strings.rideNotifications,
                            style: TextStyle(
                              fontSize: 16,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        CupertinoSwitch(
                          value: notifications,
                          activeTrackColor: colors.brand,
                          onChanged: (v) => AccountBloc.maybeOf(context)
                              ?.add(AccountNotificationsToggled(v)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            _sectionLabel(colors, 'LEGAL'),
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.line, width: 0.5),
              ),
              child: Column(
                children: [
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm + 2,
                    ),
                    minimumSize: const Size(AppTouchTarget.min, 50),
                    onPressed: () => _showLegalModal(
                      context,
                      title: 'Privacy Policy',
                      body:
                          'GoGoDriving uses your location only to match nearby drivers and display trip routes. We never sell personal data.',
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Privacy Policy',
                            style: TextStyle(
                              fontSize: 16,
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
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: AppSpacing.md),
                    child: Container(height: 0.5, color: colors.line),
                  ),
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm + 2,
                    ),
                    minimumSize: const Size(AppTouchTarget.min, 50),
                    onPressed: () => _showLegalModal(
                      context,
                      title: 'Terms of Service',
                      body:
                          'Estimated fares are displayed in Lao Kip (₭) prior to confirmation. Please confirm pickup details with your driver.',
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Terms of Service',
                            style: TextStyle(
                              fontSize: 16,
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
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Destructive Delete Account (Apple App Store 5.1.1(v))
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.line, width: 0.5),
              ),
              child: CupertinoButton(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm + 4,
                ),
                minimumSize: const Size(AppTouchTarget.min, 50),
                onPressed: () => _confirmDeleteAccount(context),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.trash2,
                      size: 18,
                      color: colors.danger,
                    ),
                    const SizedBox(width: AppSpacing.sm + 4),
                    Text(
                      'Delete account',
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
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(AppColorPalette colors, String text) {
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
