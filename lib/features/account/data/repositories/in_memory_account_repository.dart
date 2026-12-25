import '../../domain/entities/account_settings.dart';
import '../../domain/repositories/account_repository.dart';

/// Local in-memory implementation of [AccountRepository] seeded with sensible
/// Vientiane defaults until backend profile/places endpoints are wired.
class InMemoryAccountRepository implements AccountRepository {
  static const defaultData = AccountData(
    profile: AccountProfile(
      displayName: 'Alex Rider',
      phone: '+856 20 5555 1234',
      email: 'alex@example.com',
    ),
    paymentMethod: 'Cash',
    savedPlaces: [
      SavedPlace(
        id: 'home',
        label: 'Home',
        address: 'Maple St 24',
        etaMinutes: 12,
        isPreset: true,
      ),
      SavedPlace(
        id: 'work',
        label: 'Work',
        address: '3rd Ave 88',
        etaMinutes: 24,
        isPreset: true,
      ),
    ],
    trustedContacts: [
      TrustedContact(
        id: 'tc-1',
        name: 'Noi Keo',
        phone: '+856 20 5222 8899',
      ),
    ],
    appearance: AppAppearance.system,
    language: AppLanguage.english,
    notificationsEnabled: true,
  );

  AccountData _data = defaultData;

  @override
  AccountData load() => _data;

  @override
  AccountData save(AccountData data) {
    _data = data;
    return _data;
  }

  @override
  void reset() {
    _data = defaultData;
  }
}
