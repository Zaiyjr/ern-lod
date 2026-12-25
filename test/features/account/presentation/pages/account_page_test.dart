import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ride_booking/features/account/data/repositories/in_memory_account_repository.dart';
import 'package:ride_booking/features/account/domain/entities/account_settings.dart';
import 'package:ride_booking/features/account/presentation/bloc/account_bloc.dart';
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

  Widget wrap(AuthBloc authBloc, AccountBloc accountBloc) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: authBloc),
        BlocProvider.value(value: accountBloc),
      ],
      child: const MaterialApp(
        home: AccountPage(),
      ),
    );
  }

  testWidgets('renders profile and grouped preference sections',
      (tester) async {
    final authBloc = createAuthBloc();
    final accountBloc = AccountBloc(repository: InMemoryAccountRepository());
    await tester.pumpWidget(wrap(authBloc, accountBloc));

    expect(find.text('Account'), findsWidgets);
    expect(find.text('Alex Rider'), findsOneWidget);
    expect(find.text('Payment method'), findsOneWidget);
    expect(find.text('Cash'), findsOneWidget);
    expect(find.text('Saved places'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Help & safety'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('edits profile via pushed EditProfilePage and updates Account',
      (tester) async {
    final authBloc = createAuthBloc();
    final accountBloc = AccountBloc(repository: InMemoryAccountRepository());
    await tester.pumpWidget(wrap(authBloc, accountBloc));

    await tester.tap(find.byKey(const Key('account_profile_card')));
    await tester.pumpAndSettle();

    expect(find.text('Edit profile'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('edit_profile_name_field')),
      'May Vong',
    );
    await tester.tap(find.byKey(const Key('edit_profile_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('May Vong'), findsOneWidget);
  });

  testWidgets('updates default payment method from action sheet',
      (tester) async {
    final authBloc = createAuthBloc();
    final accountBloc = AccountBloc(repository: InMemoryAccountRepository());
    await tester.pumpWidget(wrap(authBloc, accountBloc));

    await tester.tap(find.text('Payment method'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('BCEL OnePay'));
    await tester.pumpAndSettle();

    expect(find.text('BCEL OnePay'), findsOneWidget);
    expect(accountBloc.state.data.paymentMethod, 'BCEL OnePay');
  });

  testWidgets('switches appearance in pushed SettingsPage', (tester) async {
    final authBloc = createAuthBloc();
    final accountBloc = AccountBloc(repository: InMemoryAccountRepository());
    await tester.pumpWidget(wrap(authBloc, accountBloc));

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('APPEARANCE'), findsOneWidget);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(accountBloc.state.data.appearance, AppAppearance.dark);
  });

  testWidgets('confirms sign out via action sheet', (tester) async {
    final authBloc = createAuthBloc();
    final accountBloc = AccountBloc(repository: InMemoryAccountRepository());
    await tester.pumpWidget(wrap(authBloc, accountBloc));

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign out of GoGoDriving?'), findsOneWidget);
    await tester.tap(find.text('Sign out').last);
    await tester.pumpAndSettle();

    expect(authBloc.state, isA<AuthUnauthenticated>());
  });
}
