import 'package:equatable/equatable.dart';

import '../../../auth/domain/entities/user.dart';
import '../../domain/entities/account_settings.dart';

sealed class AccountEvent extends Equatable {
  const AccountEvent();

  @override
  List<Object?> get props => [];
}

class AccountStarted extends AccountEvent {
  const AccountStarted();
}

class AccountSyncedWithUser extends AccountEvent {
  const AccountSyncedWithUser(this.user);

  final User user;

  @override
  List<Object?> get props => [user];
}

class AccountProfileUpdated extends AccountEvent {
  const AccountProfileUpdated({
    required this.displayName,
    required this.phone,
    required this.email,
  });

  final String displayName;
  final String phone;
  final String email;

  @override
  List<Object?> get props => [displayName, phone, email];
}

class AccountPaymentMethodUpdated extends AccountEvent {
  const AccountPaymentMethodUpdated(this.paymentMethod);

  final String paymentMethod;

  @override
  List<Object?> get props => [paymentMethod];
}

class AccountSavedPlaceUpserted extends AccountEvent {
  const AccountSavedPlaceUpserted(this.place);

  final SavedPlace place;

  @override
  List<Object?> get props => [place];
}

class AccountSavedPlaceRemoved extends AccountEvent {
  const AccountSavedPlaceRemoved(this.placeId);

  final String placeId;

  @override
  List<Object?> get props => [placeId];
}

class AccountAppearanceUpdated extends AccountEvent {
  const AccountAppearanceUpdated(this.appearance);

  final AppAppearance appearance;

  @override
  List<Object?> get props => [appearance];
}

class AccountLanguageUpdated extends AccountEvent {
  const AccountLanguageUpdated(this.language);

  final AppLanguage language;

  @override
  List<Object?> get props => [language];
}

class AccountNotificationsToggled extends AccountEvent {
  const AccountNotificationsToggled(this.enabled);

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

class AccountTrustedContactAdded extends AccountEvent {
  const AccountTrustedContactAdded({
    required this.name,
    required this.phone,
  });

  final String name;
  final String phone;

  @override
  List<Object?> get props => [name, phone];
}

class AccountTrustedContactRemoved extends AccountEvent {
  const AccountTrustedContactRemoved(this.contactId);

  final String contactId;

  @override
  List<Object?> get props => [contactId];
}

class AccountRoleUpdated extends AccountEvent {
  const AccountRoleUpdated(this.role);

  final AppRole role;

  @override
  List<Object?> get props => [role];
}

class AccountDriverApplicationSubmitted extends AccountEvent {
  const AccountDriverApplicationSubmitted(this.profile);

  final DriverProfile profile;

  @override
  List<Object?> get props => [profile];
}

class AccountDriverApplicationApproved extends AccountEvent {
  const AccountDriverApplicationApproved();
}

class AccountDeleted extends AccountEvent {
  const AccountDeleted();
}
