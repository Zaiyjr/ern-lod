import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ride_booking/core/l10n/app_strings.dart';
import 'package:ride_booking/features/account/data/repositories/in_memory_account_repository.dart';
import 'package:ride_booking/features/account/domain/entities/account_settings.dart';
import 'package:ride_booking/features/account/presentation/bloc/account_bloc.dart';

void main() {
  testWidgets('defaults to English and switches live to Lao via AccountBloc',
      (tester) async {
    final accountBloc = AccountBloc(repository: InMemoryAccountRepository());

    await tester.pumpWidget(
      BlocProvider.value(
        value: accountBloc,
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              final s = AppStrings.of(context);
              return Column(
                children: [
                  Text(s.whereTo),
                  Text(s.chooseARide),
                  Text(s.payDriverDirectly),
                  Text(s.navHistory),
                  Text(s.navAccount),
                  Text(s.planYourRide),
                  Text(s.chooseOnMap),
                  Text(s.emergencyHotlines),
                  Text(s.editProfile),
                ],
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('Where to?'), findsOneWidget);
    expect(find.text('Choose a ride'), findsOneWidget);
    expect(find.text('Pay driver directly · Cash or QR'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Plan your ride'), findsOneWidget);
    expect(find.text('Choose on map'), findsOneWidget);
    expect(find.text('EMERGENCY HOTLINES (LAOS)'), findsOneWidget);
    expect(find.text('Edit profile'), findsOneWidget);

    accountBloc.add(const AccountLanguageUpdated(AppLanguage.lao));
    await tester.pumpAndSettle();

    expect(find.text('ໄປໃສດີ?'), findsOneWidget);
    expect(find.text('ເລືອກປະເພດລົດ'), findsOneWidget);
    expect(find.text('ຈ່າຍກັບຄົນຂັບໂດຍຕົງ · ເງິນສົດ ຫຼື QR'), findsOneWidget);
    expect(find.text('ປະຫວັດ'), findsOneWidget);
    expect(find.text('ບັນຊີ'), findsOneWidget);
    expect(find.text('ວາງແຜນການເດີນທາງ'), findsOneWidget);
    expect(find.text('ເລືອກເທິງແຜນທີ່'), findsOneWidget);
    expect(find.text('ສາຍດ່ວນສຸກເສີນ (ລາວ)'), findsOneWidget);
    expect(find.text('ແກ້ໄຂໂປຣໄຟລ໌'), findsOneWidget);
  });

  testWidgets('falls back cleanly to English when AccountBloc is absent',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            final s = AppStrings.of(context);
            return Text(s.whereTo);
          },
        ),
      ),
    );

    expect(find.text('Where to?'), findsOneWidget);
  });
}
