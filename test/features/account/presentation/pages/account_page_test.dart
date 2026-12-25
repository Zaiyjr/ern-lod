import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ride_booking/features/account/presentation/pages/account_page.dart';
import 'package:ride_booking/features/auth/domain/entities/user.dart';
import 'package:ride_booking/features/auth/domain/usecases/check_auth_status.dart';
import 'package:ride_booking/features/auth/domain/usecases/google_sign_in.dart';
import 'package:ride_booking/features/auth/domain/usecases/register.dart';
import 'package:ride_booking/features/auth/domain/usecases/sign_in.dart';
import 'package:ride_booking/features/auth/domain/usecases/sign_out.dart';
import 'package:ride_booking/features/auth/presentation/bloc/auth_bloc.dart';

import '../../../auth/helpers/fakes.dart';

void main() {
  const user = User(
    id: '1',
    email: 'alex@example.com',
    displayName: 'Alex Rider',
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

  Widget wrap(AuthBloc bloc) {
    return MaterialApp(
      home: BlocProvider.value(
        value: bloc,
        child: const AccountPage(),
      ),
    );
  }

  testWidgets('renders profile and grouped preference sections',
      (tester) async {
    final bloc = createAuthBloc();
    await tester.pumpWidget(wrap(bloc));

    expect(find.text('Account'), findsWidgets);
    expect(find.text('Alex Rider'), findsOneWidget);
    expect(find.text('alex@example.com'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('Payment method'), findsOneWidget);
    expect(find.text('Cash'), findsOneWidget);
    expect(find.text('Saved places'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Help & safety'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('updates default payment method from action sheet',
      (tester) async {
    final bloc = createAuthBloc();
    await tester.pumpWidget(wrap(bloc));

    await tester.tap(find.text('Payment method'));
    await tester.pumpAndSettle();

    expect(find.text('Default payment method'), findsOneWidget);
    await tester.tap(find.text('BCEL OnePay'));
    await tester.pumpAndSettle();

    expect(find.text('BCEL OnePay'), findsOneWidget);
  });

  testWidgets('confirms sign out via action sheet', (tester) async {
    final bloc = createAuthBloc();
    await tester.pumpWidget(wrap(bloc));

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign out of GoGoDriving?'), findsOneWidget);
    await tester.tap(find.text('Sign out').last);
    await tester.pumpAndSettle();

    expect(bloc.state, isA<AuthUnauthenticated>());
  });
}
