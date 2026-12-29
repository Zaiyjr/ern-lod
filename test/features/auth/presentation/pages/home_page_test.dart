import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:ride_booking/features/auth/domain/entities/user.dart';
import 'package:ride_booking/features/auth/domain/usecases/check_auth_status.dart';
import 'package:ride_booking/features/auth/domain/usecases/google_sign_in.dart';
import 'package:ride_booking/features/auth/domain/usecases/register.dart';
import 'package:ride_booking/features/auth/domain/usecases/sign_in.dart';
import 'package:ride_booking/features/auth/domain/usecases/sign_out.dart';
import 'package:ride_booking/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:ride_booking/features/auth/presentation/pages/home_page.dart';
import 'package:ride_booking/features/history/data/repositories/in_memory_history_repository.dart';
import 'package:ride_booking/features/history/presentation/bloc/history_bloc.dart';
import 'package:ride_booking/features/ride/presentation/bloc/ride_bloc.dart';

import '../../helpers/fakes.dart';

void main() {
  const testUser = User(
    id: '1',
    email: 'alex@example.com',
    displayName: 'Alex Rider',
  );

  Widget wrap({
    User? user = testUser,
    RideBloc? rideBloc,
    HistoryBloc? historyBloc,
  }) {
    final repository = FakeAuthRepository(user: user);
    final bloc = AuthBloc(
      signIn: SignIn(repository),
      googleSignIn: GoogleSignIn(repository),
      register: Register(repository),
      checkAuthStatus: CheckAuthStatus(repository),
      signOut: SignOut(repository),
    );
    if (user != null) {
      bloc.emit(AuthAuthenticated(user));
    }
    return MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: bloc),
          if (historyBloc != null) BlocProvider.value(value: historyBloc),
        ],
        child: HomePage(rideBloc: rideBloc),
      ),
    );
  }

  testWidgets('renders idle home sheet elements matching mockup',
      (tester) async {
    await tester.pumpWidget(wrap());

    // User initial
    expect(find.text('A'), findsOneWidget);

    // Search pill + 2-card Bento row (Car | Motorbike)
    expect(find.text('Where to?'), findsOneWidget);
    expect(find.text('Now'), findsOneWidget);
    expect(find.byKey(const Key('home_bento_car')), findsOneWidget);
    expect(find.byKey(const Key('home_bento_motorbike')), findsOneWidget);

    // Clean saved places rows
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Maple St 24 · 12 min'), findsOneWidget);
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('3rd Ave 88 · 24 min'), findsOneWidget);
  });

  testWidgets('tapping a saved destination opens ride selection',
      (tester) async {
    await tester.pumpWidget(wrap());

    await tester.tap(find.text('Home'));
    await tester.pump(const Duration(milliseconds: 300));

    // Route recap and category rows with fare quotes
    expect(find.text('Choose a ride'), findsOneWidget);
    expect(find.text('Maple St 24'), findsWidgets);
    expect(find.text('Car · 4 seats'), findsOneWidget);
    expect(find.text('Motorbike · 1 seat'), findsOneWidget);
    expect(find.text('₭ 45000'), findsOneWidget);
    expect(find.text('₭ 18000'), findsOneWidget);

    // Confirm CTA in the thumb zone + direct payment note
    expect(find.text('Pay driver directly · Cash or QR'), findsOneWidget);
    expect(find.text('Confirm ride · ₭ 45000'), findsOneWidget);
  });

  testWidgets('switching category updates the confirm CTA quote',
      (tester) async {
    await tester.pumpWidget(wrap());

    await tester.tap(find.text('Home'));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Motorbike · 1 seat'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Confirm ride · ₭ 18000'), findsOneWidget);
  });

  testWidgets(
      'confirm runs the simulated lifecycle to the completed summary',
      (tester) async {
    final rideBloc = _ShortRideBloc();
    await tester.pumpWidget(wrap(rideBloc: rideBloc));

    await tester.tap(find.text('Home'));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Confirm ride · ₭ 45000'));
    await tester.idle();

    // Matching (simulated timer fires at ~200ms)
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Finding your driver'), findsOneWidget);
    expect(find.text('Cancel ride'), findsOneWidget);

    // Assigned: driver identity + actions (match fired at 200ms)
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Pickup in 3 min'), findsOneWidget);
    expect(find.text('Somchai · ★ 4.9'), findsOneWidget);
    expect(find.text('Toyota Vios · White · LP 1234'), findsOneWidget);
    expect(find.text('Call'), findsOneWidget);
    expect(find.text('Message'), findsOneWidget);

    // In progress (pickup fired at 500ms)
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.textContaining('On the way to'), findsOneWidget);

    // Completed summary (trip fired at 900ms)
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Ride completed'), findsOneWidget);

    // Acknowledge returns to the idle sheet
    await tester.tap(find.text('Start a new ride'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Where to?'), findsOneWidget);
  });

  testWidgets('cancel ride from matching shows the cancelled summary',
      (tester) async {
    final rideBloc = _ShortRideBloc();
    await tester.pumpWidget(wrap(rideBloc: rideBloc));

    await tester.tap(find.text('Home'));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Confirm ride · ₭ 45000'));
    await tester.idle();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Finding your driver'), findsOneWidget);

    await tester.tap(find.text('Cancel ride'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Ride cancelled'), findsOneWidget);
    expect(find.text('Start a new ride'), findsOneWidget);
  });

  testWidgets(
      'selecting destination replaces search bar with back button and clears on tap',
      (tester) async {
    await tester.pumpWidget(wrap());

    expect(find.text('Where to?'), findsOneWidget);
    expect(find.byIcon(LucideIcons.chevronLeft), findsNothing);

    await tester.tap(find.text('Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Where to?'), findsNothing);
    expect(find.byIcon(LucideIcons.chevronLeft), findsOneWidget);

    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Where to?'), findsOneWidget);
    expect(find.byIcon(LucideIcons.chevronLeft), findsNothing);
  });

  testWidgets('tapping Where to? pushes DestinationSearchPage and selects route',
      (tester) async {
    await tester.pumpWidget(wrap());

    await tester.tap(find.byKey(const Key('home_where_to_pill')));
    await tester.pumpAndSettle();

    expect(find.text('Plan your ride'), findsOneWidget);
    expect(find.text('POPULAR IN VIENTIANE'), findsOneWidget);
    expect(find.text('Wattay International Airport'), findsOneWidget);

    await tester.tap(find.text('Wattay International Airport'));
    await tester.pumpAndSettle();

    expect(find.text('Choose a ride'), findsOneWidget);
    expect(find.text('Wattay International Airport'), findsWidgets);
  });

  testWidgets(
      'completed ride records into HistoryBloc and saves 5-star driver rating + tag',
      (tester) async {
    final rideBloc = _ShortRideBloc();
    final historyBloc = HistoryBloc(
      repository: InMemoryHistoryRepository(initialTrips: const []),
    );

    await tester.pumpWidget(
      wrap(rideBloc: rideBloc, historyBloc: historyBloc),
    );

    await tester.tap(find.text('Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Confirm ride · ₭ 45000'));
    await tester.idle();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('Ride completed'), findsOneWidget);
    expect(find.text('How was your ride with Somchai?'), findsOneWidget);
    expect(historyBloc.state.trips, hasLength(1));
    expect(historyBloc.state.trips.first.completed, isTrue);

    // Rate 5 stars and select compliment tag
    await tester.ensureVisible(find.byKey(const Key('rate_star_5')));
    await tester.tap(find.byKey(const Key('rate_star_5')));
    await tester.pump();

    expect(find.text('Clean car'), findsOneWidget);
    await tester.ensureVisible(find.text('Clean car'));
    await tester.tap(find.text('Clean car'));
    await tester.pump();

    expect(find.text('Submit & start a new ride'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('finish_ride_summary_cta')));
    await tester.tap(find.byKey(const Key('finish_ride_summary_cta')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(historyBloc.state.trips.first.driverRating, 5);
    expect(historyBloc.state.trips.first.feedbackTags, ['Clean car']);
    expect(find.text('Where to?'), findsOneWidget);
  });
}

/// Bloc with staggered simulated delays (200/300/400ms) so each phase is
/// observable in widget tests with explicit `pump` steps.
class _ShortRideBloc extends RideBloc {
  _ShortRideBloc()
      : super(
          matchDelay: const Duration(milliseconds: 200),
          pickupDelay: const Duration(milliseconds: 300),
          tripDelay: const Duration(milliseconds: 400),
        );
}
