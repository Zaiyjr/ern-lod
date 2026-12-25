import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ride_booking/features/auth/domain/entities/user.dart';
import 'package:ride_booking/features/auth/domain/usecases/check_auth_status.dart';
import 'package:ride_booking/features/auth/domain/usecases/google_sign_in.dart';
import 'package:ride_booking/features/auth/domain/usecases/register.dart';
import 'package:ride_booking/features/auth/domain/usecases/sign_in.dart';
import 'package:ride_booking/features/auth/domain/usecases/sign_out.dart';
import 'package:ride_booking/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:ride_booking/features/auth/presentation/pages/login_page.dart';

import '../../helpers/fakes.dart';

void main() {
  const user =
      User(id: '1', email: 'alex@example.com', displayName: 'Alex Rider');

  Widget wrap({void Function(String)? onPhoneSubmitted, User? user}) {
    final repository = FakeAuthRepository(user: user);
    final bloc = AuthBloc(
      signIn: SignIn(repository),
      googleSignIn: GoogleSignIn(repository),
      register: Register(repository),
      checkAuthStatus: CheckAuthStatus(repository),
      signOut: SignOut(repository),
    );
    return MaterialApp(
      home: BlocProvider.value(
        value: bloc,
        child: LoginPage(onPhoneSubmitted: onPhoneSubmitted),
      ),
    );
  }

  testWidgets('renders +856 phone field and Google sign-in', (tester) async {
    await tester.pumpWidget(wrap());

    expect(find.text('Sign in to GoGoDriving'), findsOneWidget);
    expect(find.text('+856'), findsOneWidget);
    expect(find.byKey(const Key('phone_input_field')), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Use demo account'), findsOneWidget);
  });

  testWidgets('validates empty and short phone numbers', (tester) async {
    await tester.pumpWidget(wrap());

    await tester.tap(find.byKey(const Key('login_continue_button')));
    await tester.pump();
    expect(find.text('Phone number is required'), findsOneWidget);

    await tester.enterText(
      find.byType(CupertinoTextFormFieldRow),
      '2055',
    );
    await tester.tap(find.byKey(const Key('login_continue_button')));
    await tester.pump();
    expect(find.text('Enter a valid Laos phone number'), findsOneWidget);
  });

  testWidgets('valid phone number triggers onPhoneSubmitted with +856 prefix',
      (tester) async {
    String? submitted;
    await tester.pumpWidget(wrap(onPhoneSubmitted: (p) => submitted = p));

    await tester.enterText(
      find.byType(CupertinoTextFormFieldRow),
      '20 5555 1234',
    );
    await tester.tap(find.byKey(const Key('login_continue_button')));
    await tester.pump();

    expect(submitted, '+856 2055551234');
  });

  testWidgets('demo account button dispatches the demo sign-in',
      (tester) async {
    final repository = FakeAuthRepository(user: user);
    final bloc = AuthBloc(
      signIn: SignIn(repository),
      googleSignIn: GoogleSignIn(repository),
      register: Register(repository),
      checkAuthStatus: CheckAuthStatus(repository),
      signOut: SignOut(repository),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: bloc,
          child: const LoginPage(),
        ),
      ),
    );

    await tester.tap(find.text('Use demo account'));
    await tester.idle();

    expect(bloc.state, isA<AuthAuthenticated>());
  });
}
