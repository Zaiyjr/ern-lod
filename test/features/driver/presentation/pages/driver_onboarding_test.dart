import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ride_booking/features/account/data/repositories/in_memory_account_repository.dart';
import 'package:ride_booking/features/account/domain/entities/account_settings.dart';
import 'package:ride_booking/features/account/presentation/bloc/account_bloc.dart';
import 'package:ride_booking/features/driver/presentation/pages/driver_onboarding_page.dart';

void main() {
  testWidgets(
      'DriverOnboardingPage picks 3 KYC photos via action sheet, submits, and approves into Driver mode',
      (tester) async {
    final accountBloc = AccountBloc(repository: InMemoryAccountRepository());
    addTearDown(accountBloc.close);

    var pickCount = 0;
    await tester.pumpWidget(
      BlocProvider.value(
        value: accountBloc,
        child: MaterialApp(
          home: DriverOnboardingPage(
            onPickImage: (_) async => '/tmp/fake_doc_${++pickCount}.jpg',
          ),
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('onboarding_vehicle_model')),
      'Hyundai Accent',
    );
    await tester.enterText(
      find.byKey(const Key('onboarding_vehicle_color')),
      'Silver',
    );
    await tester.enterText(
      find.byKey(const Key('onboarding_plate_number')),
      'LP 5678',
    );
    await tester.enterText(
      find.byKey(const Key('onboarding_license_number')),
      'LA-998877',
    );

    for (final keyName in [
      'onboarding_upload_id',
      'onboarding_upload_license',
      'onboarding_upload_vehicle',
    ]) {
      await tester.tap(find.byKey(Key(keyName)));
      await tester.pumpAndSettle();
      expect(find.text('Take photo'), findsOneWidget);
      expect(find.text('Choose from library'), findsOneWidget);
      await tester.tap(find.text('Choose from library'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Photo attached · tap to change'), findsNWidgets(3));

    await tester.ensureVisible(
      find.byKey(const Key('driver_submit_application_cta')),
    );
    await tester.tap(find.byKey(const Key('driver_submit_application_cta')));
    await tester.pumpAndSettle();

    expect(
      accountBloc.state.data.driverStatus,
      DriverApplicationStatus.pendingReview,
    );
    expect(
      accountBloc.state.data.driverProfile?.nationalIdPath,
      '/tmp/fake_doc_1.jpg',
    );
    expect(
      accountBloc.state.data.driverProfile?.licensePath,
      '/tmp/fake_doc_2.jpg',
    );
    expect(
      accountBloc.state.data.driverProfile?.vehiclePhotoPath,
      '/tmp/fake_doc_3.jpg',
    );
    expect(find.text('Under review (1–24 hours)'), findsOneWidget);
    expect(find.text('Hyundai Accent · Silver · LP 5678'), findsOneWidget);

    await tester.tap(find.byKey(const Key('driver_demo_approve_cta')));
    await tester.pumpAndSettle();

    expect(
      accountBloc.state.data.driverStatus,
      DriverApplicationStatus.approved,
    );
    expect(accountBloc.state.data.role, AppRole.driver);
  });
}
