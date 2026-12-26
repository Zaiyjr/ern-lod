import 'package:flutter/cupertino.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../bloc/account_bloc.dart';

/// iOS Settings-style sub-page for Emergency numbers (1191 / 1195) and
/// managing Trusted Safety Contacts.
class SafetyPage extends StatelessWidget {
  const SafetyPage({super.key});

  void _addContact(BuildContext context) {
    final bloc = AccountBloc.maybeOf(context);
    if (bloc == null) return;

    final nameController = TextEditingController();
    final phoneController = TextEditingController(text: '+856 20 ');

    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('Add trusted contact'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CupertinoTextField(
                controller: nameController,
                placeholder: 'Contact name',
              ),
              const SizedBox(height: 8),
              CupertinoTextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                placeholder: '+856 20 xxxx xxxx',
              ),
            ],
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              final name = nameController.text.trim();
              final phone = phoneController.text.trim();
              if (name.isEmpty || phone.isEmpty) return;
              bloc.add(AccountTrustedContactAdded(name: name, phone: phone));
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);
    final contacts = AccountBloc.watchData(context)?.trustedContacts ?? const [];

    return CupertinoPageScaffold(
      backgroundColor: colors.base,
      navigationBar: CupertinoNavigationBar(
        previousPageTitle: strings.accountTitle,
        middle: Text(
          strings.helpAndSafety,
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
            _sectionLabel(colors, strings.emergencyHotlines),
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.line, width: 0.5),
              ),
              child: Column(
                children: [
                  _EmergencyRow(
                    icon: LucideIcons.phone,
                    title: strings.policeEmergency,
                    number: '1191',
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 48),
                    child: Container(height: 0.5, color: colors.line),
                  ),
                  _EmergencyRow(
                    icon: LucideIcons.heartPulse,
                    title: strings.ambulanceRescue,
                    number: '1195',
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _sectionLabel(colors, strings.trustedContacts),
                CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(36, 32),
                  onPressed: () => _addContact(context),
                  child: Text(
                    '+ Add',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: colors.brand,
                    ),
                  ),
                ),
              ],
            ),
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.line, width: 0.5),
              ),
              child: contacts.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Text(
                        'No trusted contacts yet. Add someone to share your live trip status with.',
                        style: TextStyle(
                          fontSize: 14,
                          color: colors.textSecondary,
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < contacts.length; i++) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm + 2,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  LucideIcons.userRound,
                                  size: 19,
                                  color: colors.textPrimary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        contacts[i].name,
                                        style: TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w600,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        contacts[i].phone,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: colors.textSecondary,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                CupertinoButton(
                                  padding: const EdgeInsets.all(6),
                                  minimumSize: const Size(36, 36),
                                  onPressed: () =>
                                      AccountBloc.maybeOf(context)?.add(
                                    AccountTrustedContactRemoved(
                                      contacts[i].id,
                                    ),
                                  ),
                                  child: Icon(
                                    LucideIcons.trash2,
                                    size: 17,
                                    color: colors.danger,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (i < contacts.length - 1)
                            Padding(
                              padding: const EdgeInsets.only(left: 48),
                              child: Container(height: 0.5, color: colors.line),
                            ),
                        ],
                      ],
                    ),
            ),
            const SizedBox(height: AppSpacing.lg),

            _sectionLabel(colors, strings.supportSection),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.line, width: 0.5),
              ),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.mail,
                    size: 18,
                    color: colors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.sm + 4),
                  Expanded(
                    child: Text(
                      'support@gogodriving.la',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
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

class _EmergencyRow extends StatelessWidget {
  const _EmergencyRow({
    required this.icon,
    required this.title,
    required this.number,
  });

  final IconData icon;
  final String title;
  final String number;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 4,
      ),
      child: Row(
        children: [
          Icon(icon, size: 19, color: colors.textPrimary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w500,
                color: colors.textPrimary,
              ),
            ),
          ),
          Text(
            number,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: colors.brand,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
