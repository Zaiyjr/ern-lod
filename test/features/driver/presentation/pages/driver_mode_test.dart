import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ride_booking/features/account/data/repositories/in_memory_account_repository.dart';
import 'package:ride_booking/features/account/domain/entities/account_settings.dart';
import 'package:ride_booking/features/account/presentation/bloc/account_bloc.dart';
import 'package:ride_booking/features/auth/domain/entities/user.dart';
import 'package:ride_booking/features/auth/domain/usecases/check_auth_status.dart';
import 'package:ride_booking/features/auth/domain/usecases/google_sign_in.dart';
import 'package:ride_booking/features/auth/domain/usecases/register.dart';
import 'package:ride_booking/features/auth/domain/usecases/sign_in.dart';
import 'package:ride_booking/features/auth/domain/usecases/sign_out.dart';
import 'package:ride_booking/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:ride_booking/features/driver/presentation/bloc/driver_bloc.dart';
import 'package:ride_booking/features/driver/presentation/pages/driver_drive_page.dart';
import 'package:ride_booking/features/driver/presentation/pages/driver_shell_page.dart';

import '../../../auth/helpers/fakes.dart';

void main() {
  const user = User(
    id: '1',
    email: 'driver@example.com',
    displayName: 'Somchai Driver',
  );

  AuthBloc createAuthBloc() {
    final repo = FakeAuthRepository(user: user);
    final bloc = AuthBloc(
      signIn: SignIn(repo),
      googleSignIn: GoogleSignIn(repo),
      register: Register(repo),
      checkAuthStatus: CheckAuthStatus(repo),
      signOut: SignOut(repo),
    );
    bloc.emit(const AuthAuthenticated(user));
    return bloc;
  }

  testWidgets('DriverShellPage runs 2-tab Drive/Account flow and switches to Rider',
      (tester) async {
    final authBloc = createAuthBloc();
    final accountBloc = AccountBloc(repository: InMemoryAccountRepository())
      ..add(const AccountRoleUpdated(AppRole.driver));
    final driverBloc = DriverBloc(
      incomingDelay: const Duration(milliseconds: 20),
    );
    addTearDown(authBloc.close);
    addTearDown(accountBloc.close);
    addTearDown(driverBloc.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: authBloc),
          BlocProvider.value(value: accountBloc),
          BlocProvider.value(value: driverBloc),
        ],
        child: MaterialApp(
          home: DriverShellPage(driverBloc: driverBloc),
        ),
      ),
    );

    // 2 tabs: Drive & Account
    expect(find.text('Drive'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Go Online'), findsOneWidget);

    await tester.tap(find.byKey(const Key('driver_go_online_cta')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));

    expect(find.text('New ride request'), findsOneWidget);
    await tester.tap(find.byKey(const Key('driver_accept_cta')));
    await tester.pump();

    expect(find.text('Arrived at pickup'), findsWidgets);
    await tester.tap(find.byKey(const Key('driver_arrived_cta')));
    await tester.pump();

    await tester.tap(find.byKey(const Key('driver_start_trip_cta')));
    await tester.pump();

    await tester.tap(find.byKey(const Key('driver_complete_trip_cta')));
    await tester.pump();

    expect(find.text('Collect from rider · Cash or QR'), findsOneWidget);

    // Dismiss completed summary and go offline so the floating tab bar stays visible
    await tester.tap(find.byKey(const Key('driver_back_online_cta')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('driver_go_offline_cta')));
    await tester.pumpAndSettle();

    // Switch to Account tab and check earnings + mode switch
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();

    expect(find.text('EARNINGS'), findsOneWidget);
    expect(find.text('Switch to Rider mode'), findsOneWidget);

    await tester.tap(find.byKey(const Key('driver_switch_to_rider')));
    await tester.pump();
    expect(accountBloc.state.data.role, AppRole.rider);
  });

  testWidgets('DriverDrivePage launches Navigate and cancels pickup with reason',
      (tester) async {
    final driverBloc = DriverBloc(
      incomingDelay: const Duration(seconds: 5),
    );
    addTearDown(driverBloc.close);

    String? navigatedLabel;
    await tester.pumpWidget(
      MaterialApp(
        home: DriverDrivePage(
          driverBloc: driverBloc,
          onNavigate: (_, label) async => navigatedLabel = label,
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('driver_go_online_cta')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 6));

    await tester.tap(find.byKey(const Key('driver_accept_cta')));
    await tester.pump();

    await tester.tap(find.byKey(const Key('driver_navigate_pickup_cta')));
    await tester.pump();
    expect(navigatedLabel, isNotNull);

    await tester.tap(find.byKey(const Key('driver_cancel_pickup_cta')));
    await tester.pumpAndSettle();
    expect(find.text('Cancel this pickup?'), findsOneWidget);
    await tester.tap(find.text('Rider no-show'));
    await tester.pumpAndSettle();

    expect(driverBloc.state, isA<DriverOnlineIdle>());
    driverBloc.add(const DriverGoOfflineRequested());
    await tester.pump();
  });
}
