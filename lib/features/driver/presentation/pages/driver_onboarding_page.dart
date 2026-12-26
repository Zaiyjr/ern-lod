import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../account/domain/entities/account_settings.dart';
import '../../../account/presentation/bloc/account_bloc.dart';

enum _KycDocType { nationalId, license, vehiclePhoto }

/// Online Driver KYC onboarding page (`Become a driver`) allowing riders to
/// submit vehicle details and real verification photos (Camera / Photo Library),
/// review `Pending` status, and test instant demo approval without a backend.
class DriverOnboardingPage extends StatefulWidget {
  const DriverOnboardingPage({
    super.key,
    this.onPickImage,
  });

  /// Injectable image picker callback for tests; defaults to [ImagePicker].
  final Future<String?> Function(ImageSource source)? onPickImage;

  @override
  State<DriverOnboardingPage> createState() => _DriverOnboardingPageState();
}

class _DriverOnboardingPageState extends State<DriverOnboardingPage> {
  final _picker = ImagePicker();
  final _modelController = TextEditingController();
  final _colorController = TextEditingController();
  final _plateController = TextEditingController();
  final _licenseController = TextEditingController();

  String? _nationalIdPath;
  String? _licensePath;
  String? _vehiclePhotoPath;
  String? _validationError;

  @override
  void dispose() {
    _modelController.dispose();
    _colorController.dispose();
    _plateController.dispose();
    _licenseController.dispose();
    super.dispose();
  }

  String? _pathFor(_KycDocType type) => switch (type) {
        _KycDocType.nationalId => _nationalIdPath,
        _KycDocType.license => _licensePath,
        _KycDocType.vehiclePhoto => _vehiclePhotoPath,
      };

  void _setPath(_KycDocType type, String? path) {
    setState(() {
      switch (type) {
        case _KycDocType.nationalId:
          _nationalIdPath = path;
        case _KycDocType.license:
          _licensePath = path;
        case _KycDocType.vehiclePhoto:
          _vehiclePhotoPath = path;
      }
      _validationError = null;
    });
  }

  Future<void> _openDocumentPicker(_KycDocType type, String title) async {
    final existingPath = _pathFor(type);

    final action = await showCupertinoModalPopup<_PickerAction>(
      context: context,
      builder: (sheetContext) => CupertinoActionSheet(
        title: Text(title),
        message: const Text('Take a clear photo or choose from your library.'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(sheetContext).pop(_PickerAction.camera),
            child: const Text('Take photo'),
          ),
          CupertinoActionSheetAction(
            onPressed: () =>
                Navigator.of(sheetContext).pop(_PickerAction.gallery),
            child: const Text('Choose from library'),
          ),
          if (existingPath != null)
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () =>
                  Navigator.of(sheetContext).pop(_PickerAction.remove),
              child: const Text('Remove photo'),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(sheetContext).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );

    if (action == null || !mounted) return;
    if (action == _PickerAction.remove) {
      _setPath(type, null);
      return;
    }

    final source = action == _PickerAction.camera
        ? ImageSource.camera
        : ImageSource.gallery;

    try {
      String? pickedPath;
      if (widget.onPickImage != null) {
        pickedPath = await widget.onPickImage!(source);
      } else {
        final file = await _picker.pickImage(
          source: source,
          imageQuality: 80,
          maxWidth: 1600,
        );
        pickedPath = file?.path;
      }
      if (!mounted || pickedPath == null || pickedPath.trim().isEmpty) return;
      _setPath(type, pickedPath);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _validationError =
            'Could not open ${action == _PickerAction.camera ? 'camera' : 'photo library'}. Please check app permissions.';
      });
    }
  }

  void _submitApplication() {
    final model = _modelController.text.trim();
    final color = _colorController.text.trim();
    final plate = _plateController.text.trim();
    final license = _licenseController.text.trim();

    if (model.isEmpty || plate.isEmpty || license.isEmpty) {
      setState(() {
        _validationError =
            'Please fill in vehicle model, plate number, and license number.';
      });
      return;
    }
    if (_nationalIdPath == null ||
        _licensePath == null ||
        _vehiclePhotoPath == null) {
      setState(() {
        _validationError = 'Please upload all 3 required verification documents.';
      });
      return;
    }

    setState(() => _validationError = null);
    AccountBloc.maybeOf(context)?.add(
      AccountDriverApplicationSubmitted(
        DriverProfile(
          vehicleModel: model,
          vehicleColor: color.isEmpty ? 'White' : color,
          plateNumber: plate,
          licenseNumber: license,
          nationalIdUploaded: true,
          licenseUploaded: true,
          vehiclePhotoUploaded: true,
          nationalIdPath: _nationalIdPath,
          licensePath: _licensePath,
          vehiclePhotoPath: _vehiclePhotoPath,
        ),
      ),
    );
  }

  void _approveForDemo() {
    AccountBloc.maybeOf(context)?.add(const AccountDriverApplicationApproved());
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);
    final accountData = AccountBloc.watchData(context);
    final status =
        accountData?.driverStatus ?? DriverApplicationStatus.notApplied;
    final submittedProfile = accountData?.driverProfile;

    return CupertinoPageScaffold(
      backgroundColor: colors.base,
      navigationBar: CupertinoNavigationBar(
        previousPageTitle: strings.accountTitle,
        middle: Text(
          strings.driverOnboardingTitle,
          style: TextStyle(color: colors.textPrimary),
        ),
        backgroundColor: colors.surface.withValues(alpha: 0.90),
        border: Border(bottom: BorderSide(color: colors.line, width: 0.5)),
      ),
      child: SafeArea(
        child: status == DriverApplicationStatus.pendingReview
            ? _PendingReviewBody(
                profile: submittedProfile,
                onApproveDemo: _approveForDemo,
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.xl,
                ),
                children: [
                  Text(
                    'VEHICLE DETAILS',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.line, width: 0.5),
                    ),
                    child: Column(
                      children: [
                        _InputRow(
                          fieldKey: const Key('onboarding_vehicle_model'),
                          controller: _modelController,
                          label: 'Vehicle',
                          placeholder: 'e.g. Toyota Vios',
                        ),
                        _divider(colors),
                        _InputRow(
                          fieldKey: const Key('onboarding_vehicle_color'),
                          controller: _colorController,
                          label: 'Color',
                          placeholder: 'e.g. White',
                        ),
                        _divider(colors),
                        _InputRow(
                          fieldKey: const Key('onboarding_plate_number'),
                          controller: _plateController,
                          label: 'Plate no.',
                          placeholder: 'e.g. LP 1234',
                        ),
                        _divider(colors),
                        _InputRow(
                          fieldKey: const Key('onboarding_license_number'),
                          controller: _licenseController,
                          label: 'License',
                          placeholder: 'Driver license number',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  Text(
                    'KYC DOCUMENTS',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.line, width: 0.5),
                    ),
                    child: Column(
                      children: [
                        _DocumentUploadRow(
                          tileKey: const Key('onboarding_upload_id'),
                          title: 'National ID / Passport',
                          imagePath: _nationalIdPath,
                          onTap: () => _openDocumentPicker(
                            _KycDocType.nationalId,
                            'National ID / Passport',
                          ),
                        ),
                        _divider(colors),
                        _DocumentUploadRow(
                          tileKey: const Key('onboarding_upload_license'),
                          title: "Driver's license",
                          imagePath: _licensePath,
                          onTap: () => _openDocumentPicker(
                            _KycDocType.license,
                            "Driver's license",
                          ),
                        ),
                        _divider(colors),
                        _DocumentUploadRow(
                          tileKey: const Key('onboarding_upload_vehicle'),
                          title: 'Vehicle registration & photos',
                          imagePath: _vehiclePhotoPath,
                          onTap: () => _openDocumentPicker(
                            _KycDocType.vehiclePhoto,
                            'Vehicle registration & photos',
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_validationError != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _validationError!,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: colors.danger,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    height: AppTouchTarget.primaryCta,
                    child: CupertinoButton(
                      key: const Key('driver_submit_application_cta'),
                      padding: EdgeInsets.zero,
                      color: colors.brand,
                      borderRadius: BorderRadius.circular(AppRadius.button),
                      onPressed: _submitApplication,
                      child: Text(
                        strings.submitApplication,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm + 2),
                  Text(
                    'Photos are stored locally on this device until backend upload is connected.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: colors.textMuted),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _divider(AppColorPalette colors) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.md),
      child: Container(height: 0.5, color: colors.line),
    );
  }
}

enum _PickerAction { camera, gallery, remove }

class _PendingReviewBody extends StatelessWidget {
  const _PendingReviewBody({
    required this.profile,
    required this.onApproveDemo,
  });

  final DriverProfile? profile;
  final VoidCallback onApproveDemo;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final strings = AppStrings.of(context);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.line, width: 0.5),
          ),
          child: Column(
            children: [
              Icon(LucideIcons.clock, size: 36, color: colors.warning),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Under review (1–24 hours)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Our team is verifying your driver license and vehicle documents.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: colors.textSecondary),
              ),
              if (profile != null) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.base,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    profile!.vehicleSummary,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          height: AppTouchTarget.primaryCta,
          child: CupertinoButton(
            key: const Key('driver_demo_approve_cta'),
            padding: EdgeInsets.zero,
            color: colors.brand,
            borderRadius: BorderRadius.circular(AppRadius.button),
            onPressed: onApproveDemo,
            child: Text(
              strings.approveDemoDriver,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Simulates admin approval so you can test Driver Mode immediately.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: colors.textMuted),
        ),
      ],
    );
  }
}

class _InputRow extends StatelessWidget {
  const _InputRow({
    required this.fieldKey,
    required this.controller,
    required this.label,
    required this.placeholder,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String label;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 4,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: colors.textPrimary,
              ),
            ),
          ),
          Expanded(
            child: CupertinoTextField(
              key: fieldKey,
              controller: controller,
              placeholder: placeholder,
              placeholderStyle: TextStyle(color: colors.textMuted),
              style: TextStyle(fontSize: 15, color: colors.textPrimary),
              decoration: null,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentUploadRow extends StatelessWidget {
  const _DocumentUploadRow({
    required this.tileKey,
    required this.title,
    required this.imagePath,
    required this.onTap,
  });

  final Key tileKey;
  final String title;
  final String? imagePath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final uploaded = imagePath != null;

    return CupertinoButton(
      key: tileKey,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      minimumSize: const Size(AppTouchTarget.min, 56),
      onPressed: onTap,
      child: Row(
        children: [
          if (uploaded)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(imagePath!),
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 40,
                  height: 40,
                  color: colors.successTint,
                  child: Icon(
                    LucideIcons.fileCheck,
                    size: 19,
                    color: colors.success,
                  ),
                ),
              ),
            )
          else
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colors.cardSubtle,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                LucideIcons.upload,
                size: 18,
                color: colors.textPrimary,
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: colors.textPrimary,
                  ),
                ),
                if (uploaded)
                  Text(
                    'Photo attached · tap to change',
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.success,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            uploaded ? 'Change' : 'Upload',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: uploaded ? colors.textSecondary : colors.brand,
            ),
          ),
        ],
      ),
    );
  }
}
