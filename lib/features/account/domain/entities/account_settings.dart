import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart' show ThemeMode;

/// Active app role allowing dual-mode testing of Rider and Driver flows.
enum AppRole {
  rider,
  driver;

  String get label => switch (this) {
        AppRole.rider => 'Rider',
        AppRole.driver => 'Driver',
      };
}

/// Online Driver KYC application lifecycle status.
enum DriverApplicationStatus {
  notApplied,
  pendingReview,
  approved,
}

/// Vehicle and KYC document submission attached to a rider's Driver application.
class DriverProfile extends Equatable {
  const DriverProfile({
    required this.vehicleModel,
    required this.vehicleColor,
    required this.plateNumber,
    required this.licenseNumber,
    this.nationalIdUploaded = false,
    this.licenseUploaded = false,
    this.vehiclePhotoUploaded = false,
    this.nationalIdPath,
    this.licensePath,
    this.vehiclePhotoPath,
  });

  final String vehicleModel;
  final String vehicleColor;
  final String plateNumber;
  final String licenseNumber;
  final bool nationalIdUploaded;
  final bool licenseUploaded;
  final bool vehiclePhotoUploaded;
  final String? nationalIdPath;
  final String? licensePath;
  final String? vehiclePhotoPath;

  String get vehicleSummary => '$vehicleModel · $vehicleColor · $plateNumber';

  @override
  List<Object?> get props => [
        vehicleModel,
        vehicleColor,
        plateNumber,
        licenseNumber,
        nationalIdUploaded,
        licenseUploaded,
        vehiclePhotoUploaded,
        nationalIdPath,
        licensePath,
        vehiclePhotoPath,
      ];
}

/// App appearance preference controlled from Account → Settings.
enum AppAppearance {
  system,
  light,
  dark;

  String get label => switch (this) {
        AppAppearance.system => 'System',
        AppAppearance.light => 'Light',
        AppAppearance.dark => 'Dark',
      };

  ThemeMode get themeMode => switch (this) {
        AppAppearance.system => ThemeMode.system,
        AppAppearance.light => ThemeMode.light,
        AppAppearance.dark => ThemeMode.dark,
      };
}

/// App language preference (English-first, ready for Lao localization).
enum AppLanguage {
  english,
  lao;

  String get label => switch (this) {
        AppLanguage.english => 'English',
        AppLanguage.lao => 'ລາວ (Lao)',
      };
}

/// Rider profile fields editable from Account → Edit profile.
class AccountProfile extends Equatable {
  const AccountProfile({
    required this.displayName,
    required this.phone,
    required this.email,
  });

  final String displayName;
  final String phone;
  final String email;

  AccountProfile copyWith({
    String? displayName,
    String? phone,
    String? email,
  }) {
    return AccountProfile(
      displayName: displayName ?? this.displayName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
    );
  }

  @override
  List<Object?> get props => [displayName, phone, email];
}

/// Saved destination shown in Account → Saved places and synced with Home.
class SavedPlace extends Equatable {
  const SavedPlace({
    required this.id,
    required this.label,
    required this.address,
    this.etaMinutes = 15,
    this.isPreset = false,
  });

  final String id;
  final String label;
  final String address;
  final int etaMinutes;
  final bool isPreset;

  SavedPlace copyWith({
    String? id,
    String? label,
    String? address,
    int? etaMinutes,
    bool? isPreset,
  }) {
    return SavedPlace(
      id: id ?? this.id,
      label: label ?? this.label,
      address: address ?? this.address,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      isPreset: isPreset ?? this.isPreset,
    );
  }

  @override
  List<Object?> get props => [id, label, address, etaMinutes, isPreset];
}

/// Trusted safety contact for sharing trip status or emergencies.
class TrustedContact extends Equatable {
  const TrustedContact({
    required this.id,
    required this.name,
    required this.phone,
  });

  final String id;
  final String name;
  final String phone;

  @override
  List<Object?> get props => [id, name, phone];
}

/// Aggregate Account state shared across Account, Home, Ride Selection, and App.
class AccountData extends Equatable {
  const AccountData({
    required this.profile,
    required this.paymentMethod,
    required this.savedPlaces,
    required this.trustedContacts,
    required this.appearance,
    required this.language,
    required this.notificationsEnabled,
    this.role = AppRole.rider,
    this.driverStatus = DriverApplicationStatus.notApplied,
    this.driverProfile,
  });

  final AccountProfile profile;
  final String paymentMethod;
  final List<SavedPlace> savedPlaces;
  final List<TrustedContact> trustedContacts;
  final AppAppearance appearance;
  final AppLanguage language;
  final bool notificationsEnabled;
  final AppRole role;
  final DriverApplicationStatus driverStatus;
  final DriverProfile? driverProfile;

  AccountData copyWith({
    AccountProfile? profile,
    String? paymentMethod,
    List<SavedPlace>? savedPlaces,
    List<TrustedContact>? trustedContacts,
    AppAppearance? appearance,
    AppLanguage? language,
    bool? notificationsEnabled,
    AppRole? role,
    DriverApplicationStatus? driverStatus,
    DriverProfile? driverProfile,
  }) {
    return AccountData(
      profile: profile ?? this.profile,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      savedPlaces: savedPlaces ?? this.savedPlaces,
      trustedContacts: trustedContacts ?? this.trustedContacts,
      appearance: appearance ?? this.appearance,
      language: language ?? this.language,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      role: role ?? this.role,
      driverStatus: driverStatus ?? this.driverStatus,
      driverProfile: driverProfile ?? this.driverProfile,
    );
  }

  @override
  List<Object?> get props => [
        profile,
        paymentMethod,
        savedPlaces,
        trustedContacts,
        appearance,
        language,
        notificationsEnabled,
        role,
        driverStatus,
        driverProfile,
      ];
}
