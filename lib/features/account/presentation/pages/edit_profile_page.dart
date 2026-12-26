import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../bloc/account_bloc.dart';

/// iOS Settings-style sub-page for editing rider display name, phone, and email.
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    final profile = AccountBloc.maybeOf(context)?.state.data.profile;
    _nameController = TextEditingController(text: profile?.displayName ?? '');
    _phoneController = TextEditingController(text: profile?.phone ?? '');
    _emailController = TextEditingController(text: profile?.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    AccountBloc.maybeOf(context)?.add(
      AccountProfileUpdated(
        displayName: _nameController.text,
        phone: _phoneController.text,
        email: _emailController.text,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);
    final initial = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim().substring(0, 1).toUpperCase()
        : 'G';

    return CupertinoPageScaffold(
      backgroundColor: colors.base,
      navigationBar: CupertinoNavigationBar(
        previousPageTitle: strings.accountTitle,
        middle: Text(
          strings.editProfile,
          style: TextStyle(color: colors.textPrimary),
        ),
        backgroundColor: colors.surface.withValues(alpha: 0.90),
        border: Border(bottom: BorderSide(color: colors.line, width: 0.5)),
        trailing: CupertinoButton(
          key: const Key('edit_profile_save_button'),
          padding: EdgeInsets.zero,
          onPressed: _save,
          child: Text(
            strings.save,
            style: TextStyle(
              color: colors.brand,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ),
      ),
      child: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.xl,
            ),
            children: [
              Center(
                child: Container(
                  width: 76,
                  height: 76,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.brand,
                  ),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.line, width: 0.5),
                ),
                child: Column(
                  children: [
                    CupertinoTextFormFieldRow(
                      key: const Key('edit_profile_name_field'),
                      controller: _nameController,
                      prefix: SizedBox(
                        width: 84,
                        child: Text(
                          'Name',
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      placeholder: 'Your full name',
                      placeholderStyle: TextStyle(color: colors.textMuted),
                      style: TextStyle(color: colors.textPrimary, fontSize: 15),
                      onChanged: (_) => setState(() {}),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Name is required'
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Container(height: 0.5, color: colors.line),
                    ),
                    CupertinoTextFormFieldRow(
                      key: const Key('edit_profile_phone_field'),
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      prefix: SizedBox(
                        width: 84,
                        child: Text(
                          'Phone',
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      placeholder: '+856 20 xxxx xxxx',
                      placeholderStyle: TextStyle(color: colors.textMuted),
                      style: TextStyle(color: colors.textPrimary, fontSize: 15),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Container(height: 0.5, color: colors.line),
                    ),
                    CupertinoTextFormFieldRow(
                      key: const Key('edit_profile_email_field'),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      prefix: SizedBox(
                        width: 84,
                        child: Text(
                          'Email',
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      placeholder: 'you@example.com',
                      placeholderStyle: TextStyle(color: colors.textMuted),
                      style: TextStyle(color: colors.textPrimary, fontSize: 15),
                      validator: (v) {
                        final trimmed = v?.trim() ?? '';
                        if (trimmed.isNotEmpty && !trimmed.contains('@')) {
                          return 'Enter a valid email';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Text(
                  'Your name and phone number are shared with your driver only after a ride is matched.',
                  style: TextStyle(fontSize: 12.5, color: colors.textMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
