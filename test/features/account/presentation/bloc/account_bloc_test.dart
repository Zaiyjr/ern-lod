import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';

import 'package:ride_booking/features/account/data/repositories/in_memory_account_repository.dart';
import 'package:ride_booking/features/account/domain/entities/account_settings.dart';
import 'package:ride_booking/features/account/presentation/bloc/account_bloc.dart';

void main() {
  late AccountBloc bloc;

  setUp(() {
    bloc = AccountBloc(repository: InMemoryAccountRepository());
  });

  tearDown(() => bloc.close());

  test('updates profile, payment method, and saved places', () async {
    bloc.add(
      const AccountProfileUpdated(
        displayName: 'May Vong',
        phone: '+856 20 7777 8888',
        email: 'may@example.com',
      ),
    );
    bloc.add(const AccountPaymentMethodUpdated('BCEL OnePay'));
    bloc.add(
      const AccountSavedPlaceUpserted(
        SavedPlace(
          id: 'home',
          label: 'Home',
          address: 'Sikhottabong Rd',
          etaMinutes: 10,
          isPreset: true,
        ),
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.data.profile.displayName, 'May Vong');
    expect(bloc.state.data.profile.phone, '+856 20 7777 8888');
    expect(bloc.state.data.paymentMethod, 'BCEL OnePay');
    expect(bloc.state.data.savedPlaces.first.address, 'Sikhottabong Rd');
  });

  test('updates appearance, language, notifications, and trusted contacts',
      () async {
    bloc.add(const AccountAppearanceUpdated(AppAppearance.dark));
    bloc.add(const AccountLanguageUpdated(AppLanguage.lao));
    bloc.add(const AccountNotificationsToggled(false));
    bloc.add(
      const AccountTrustedContactAdded(
        name: 'Sengchanh',
        phone: '+856 20 9999 0000',
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.themeMode, ThemeMode.dark);
    expect(bloc.state.data.language, AppLanguage.lao);
    expect(bloc.state.data.notificationsEnabled, isFalse);
    expect(
      bloc.state.data.trustedContacts.any((c) => c.name == 'Sengchanh'),
      isTrue,
    );
  });

  test('AccountDeleted resets repository back to defaults', () async {
    bloc.add(const AccountPaymentMethodUpdated('Card'));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.data.paymentMethod, 'Card');

    bloc.add(const AccountDeleted());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.data.paymentMethod, 'Cash');
  });
}
