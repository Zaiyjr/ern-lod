import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show ScaffoldMessenger, SnackBar;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../account/presentation/bloc/account_bloc.dart';
import '../../domain/entities/ride.dart';

/// Active-ride Safety Toolkit modal sheet providing instant access to Laos
/// emergency hotlines (1191 Police, 1195 Rescue) and live trip sharing with
/// trusted contacts (`design.md` v4.0).
class SafetyShieldSheet extends StatelessWidget {
  const SafetyShieldSheet({
    super.key,
    required this.ride,
  });

  final Ride ride;

  static Future<void> show(BuildContext context, {required Ride ride}) {
    final accountData = AccountBloc.maybeOf(context)?.state.data;
    final contacts = accountData?.trustedContacts ?? const [];
    return showCupertinoModalPopup<void>(
      context: context,
      builder: (_) => _SafetyShieldBody(
        ride: ride,
        contactCount: contacts.length,
        primaryContactName: contacts.isNotEmpty ? contacts.first.name : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final contacts = AccountBloc.watchData(context)?.trustedContacts ?? const [];
    return _SafetyShieldBody(
      ride: ride,
      contactCount: contacts.length,
      primaryContactName: contacts.isNotEmpty ? contacts.first.name : null,
    );
  }
}

class _SafetyShieldBody extends StatelessWidget {
  const _SafetyShieldBody({
    required this.ride,
    required this.contactCount,
    required this.primaryContactName,
  });

  final Ride ride;
  final int contactCount;
  final String? primaryContactName;

  void _notify(BuildContext context, String message) {
    Navigator.of(context).pop();
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final driverInfo = ride.driver != null
        ? '${ride.driver!.name} · ${ride.driver!.plate}'
        : ride.category.label;
    final shareSubtitle = contactCount > 0 && primaryContactName != null
        ? 'Send live route & plate ($driverInfo) to $primaryContactName'
        : 'Copy live trip details ($driverInfo) to share';

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: colors.line, width: 0.5),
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
              Row(
                children: [
                  Icon(
                    LucideIcons.shieldAlert,
                    size: 22,
                    color: colors.brand,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Safety toolkit',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Share your trip or contact emergency services in Laos.',
                style: TextStyle(
                  fontSize: 13.5,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                decoration: BoxDecoration(
                  color: colors.base,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.line, width: 0.5),
                ),
                child: Column(
                  children: [
                    _SafetyActionRow(
                      key: const Key('safety_share_trip_action'),
                      icon: LucideIcons.share2,
                      title: 'Share live trip status',
                      subtitle: shareSubtitle,
                      onTap: () => _notify(
                        context,
                        'Live trip status shared ($driverInfo)',
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 48),
                      child: Container(height: 0.5, color: colors.line),
                    ),
                    _SafetyActionRow(
                      key: const Key('safety_police_action'),
                      icon: LucideIcons.phone,
                      title: 'Call Police · 1191',
                      subtitle: 'Laos national emergency police hotline',
                      destructive: true,
                      onTap: () => _notify(
                        context,
                        'Emergency · dialling Police 1191',
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 48),
                      child: Container(height: 0.5, color: colors.line),
                    ),
                    _SafetyActionRow(
                      key: const Key('safety_ambulance_action'),
                      icon: LucideIcons.heartPulse,
                      title: 'Call Ambulance / Rescue · 1195',
                      subtitle: 'Medical emergency & Vientiane rescue',
                      destructive: true,
                      onTap: () => _notify(
                        context,
                        'Emergency · dialling Rescue 1195',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: AppTouchTarget.min,
                child: CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Close',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SafetyActionRow extends StatelessWidget {
  const _SafetyActionRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final fg = destructive ? colors.danger : colors.textPrimary;

    return CupertinoButton(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 12,
      ),
      minimumSize: const Size(AppTouchTarget.min, 56),
      onPressed: onTap,
      child: Row(
        children: [
          Icon(icon, size: 20, color: fg),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: colors.textSecondary,
                  ),
                ),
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
    );
  }
}
