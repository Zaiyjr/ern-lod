import 'package:flutter/cupertino.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/entities/account_settings.dart';
import '../bloc/account_bloc.dart';

/// iOS Settings-style sub-page for editing Home/Work and managing custom
/// saved places (synced live with Home).
class SavedPlacesPage extends StatelessWidget {
  const SavedPlacesPage({super.key});

  void _openPlaceEditor(BuildContext context, {SavedPlace? existing}) {
    final bloc = AccountBloc.maybeOf(context);
    if (bloc == null) return;

    final labelController = TextEditingController(text: existing?.label ?? '');
    final addressController =
        TextEditingController(text: existing?.address ?? '');
    final isPreset = existing?.isPreset ?? false;

    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(existing == null ? 'Add saved place' : 'Edit ${existing.label}'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isPreset) ...[
                CupertinoTextField(
                  controller: labelController,
                  placeholder: 'Label (e.g. Gym, Airport)',
                ),
                const SizedBox(height: 8),
              ],
              CupertinoTextField(
                controller: addressController,
                placeholder: 'Address (e.g. Patuxai Blvd)',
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
              final label = isPreset
                  ? existing!.label
                  : labelController.text.trim();
              final address = addressController.text.trim();
              if (label.isEmpty || address.isEmpty) return;

              bloc.add(
                AccountSavedPlaceUpserted(
                  SavedPlace(
                    id: existing?.id ??
                        'place-${DateTime.now().microsecondsSinceEpoch}',
                    label: label,
                    address: address,
                    etaMinutes: existing?.etaMinutes ?? 15,
                    isPreset: isPreset,
                  ),
                ),
              );
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);
    final places = AccountBloc.watchData(context)?.savedPlaces ?? const [];

    return CupertinoPageScaffold(
      backgroundColor: colors.base,
      navigationBar: CupertinoNavigationBar(
        previousPageTitle: strings.accountTitle,
        middle: Text(
          strings.savedPlacesTitle,
          style: TextStyle(color: colors.textPrimary),
        ),
        backgroundColor: colors.surface.withValues(alpha: 0.90),
        border: Border(bottom: BorderSide(color: colors.line, width: 0.5)),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => _openPlaceEditor(context),
          child: Icon(LucideIcons.plus, color: colors.brand, size: 22),
        ),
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
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.line, width: 0.5),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < places.length; i++) ...[
                    _SavedPlaceTile(
                      place: places[i],
                      onTap: () =>
                          _openPlaceEditor(context, existing: places[i]),
                      onDelete: places[i].isPreset
                          ? null
                          : () => AccountBloc.maybeOf(context)?.add(
                                AccountSavedPlaceRemoved(places[i].id),
                              ),
                    ),
                    if (i < places.length - 1)
                      Padding(
                        padding: const EdgeInsets.only(left: 48),
                        child: Container(height: 0.5, color: colors.line),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm + 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Text(
                'Home and Work sync directly with your quick destinations on the Home screen.',
                style: TextStyle(fontSize: 12.5, color: colors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedPlaceTile extends StatelessWidget {
  const _SavedPlaceTile({
    required this.place,
    required this.onTap,
    this.onDelete,
  });

  final SavedPlace place;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  IconData get _icon => switch (place.id) {
        'home' => LucideIcons.house,
        'work' => LucideIcons.briefcase,
        _ => LucideIcons.mapPin,
      };

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return CupertinoButton(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      minimumSize: const Size(AppTouchTarget.min, 56),
      onPressed: onTap,
      child: Row(
        children: [
          Icon(_icon, size: 19, color: colors.textPrimary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  place.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (onDelete != null)
            CupertinoButton(
              padding: const EdgeInsets.all(6),
              minimumSize: const Size(36, 36),
              onPressed: onDelete,
              child: Icon(
                LucideIcons.trash2,
                size: 17,
                color: colors.danger,
              ),
            )
          else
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
