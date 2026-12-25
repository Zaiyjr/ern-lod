import '../entities/account_settings.dart';

/// Domain repository contract for rider account preferences, saved places,
/// and trusted contacts.
abstract interface class AccountRepository {
  AccountData load();
  AccountData save(AccountData data);
  void reset();
}
