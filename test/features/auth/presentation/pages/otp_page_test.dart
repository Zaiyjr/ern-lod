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
import 'package:ride_booking/features/auth/presentation/pages/otp_page.dart';

import '../../helpers/fakes.dart';

void main() {
  const user =
      User(id: '1', email: 'alex@example.com', displayName: 'Alex Rider');

  testWidgets('validates invalid OTP and accepts mock 123456', (tester) async {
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
          child: OtpPage(
            phoneNumber: '+856 2055551234',
            onBack: () {},
          ),
        ),
      ),
    );

    expect(find.text('Verify your number'), findsOneWidget);
    expect(find.textContaining('+856 2055551234'), findsOneWidget);

    await tester.enterText(find.byType(CupertinoTextFormFieldRow), '000000');
    await tester.tap(find.byKey(const Key('otp_verify_button')));
    await tester.pump();
    expect(find.text('Invalid code. Use 123456 for demo.'), findsOneWidget);

    await tester.enterText(find.byType(CupertinoTextFormFieldRow), '123456');
    await tester.tap(find.byKey(const Key('otp_verify_button')));
    await tester.idle();

    expect(bloc.state, isA<AuthAuthenticated>());
  });
}
