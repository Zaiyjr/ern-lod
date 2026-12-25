import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/config/app_flavor.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/auth_page.dart';
import 'features/shell/presentation/pages/main_shell_page.dart';
import 'injection_container.dart';

/// Root widget: provides [AuthBloc] and routes on its state.
///
/// Auth routing is state-driven (`AuthAuthenticated` → [HomePage],
/// otherwise [AuthPage]) so navigation can never desync from the
/// session state.
class RideBookingApp extends StatefulWidget {
  const RideBookingApp({super.key});

  @override
  State<RideBookingApp> createState() => _RideBookingAppState();
}

class _RideBookingAppState extends State<RideBookingApp> {
  late final AuthBloc _authBloc;

  @override
  void initState() {
    super.initState();
    _authBloc = sl<AuthBloc>()..add(const AuthCheckRequested());
  }

  @override
  void dispose() {
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _authBloc,
      child: MaterialApp(
        title: AppConfig.current.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        builder: (context, child) {
          return DefaultTextStyle(
            style: TextStyle(
              color: AppColors.of(context).textPrimary,
              fontSize: 17,
              decoration: TextDecoration.none,
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) => switch (state) {
            AuthAuthenticated() => const MainShellPage(),
            AuthInitial() || AuthLoading() => const _SplashView(),
            _ => const AuthPage(),
          },
        ),
      ),
    );
  }
}

/// Shown while the cached session is being resolved.
class _SplashView extends StatelessWidget {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
