import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/config/app_flavor.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/account/data/repositories/in_memory_account_repository.dart';
import 'features/account/domain/entities/account_settings.dart';
import 'features/account/presentation/bloc/account_bloc.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/auth_page.dart';
import 'features/driver/presentation/bloc/driver_bloc.dart';
import 'features/driver/presentation/pages/driver_shell_page.dart';
import 'features/history/data/repositories/in_memory_history_repository.dart';
import 'features/history/presentation/bloc/history_bloc.dart';
import 'features/shell/presentation/pages/main_shell_page.dart';
import 'injection_container.dart';

/// Root widget: provides [AuthBloc] and [AccountBloc], drives [ThemeMode]
/// from Account Settings, and routes on auth state.
class RideBookingApp extends StatefulWidget {
  const RideBookingApp({super.key});

  @override
  State<RideBookingApp> createState() => _RideBookingAppState();
}

class _RideBookingAppState extends State<RideBookingApp> {
  late final AuthBloc _authBloc;
  AccountBloc? _accountBloc;
  HistoryBloc? _historyBloc;
  DriverBloc? _driverBloc;

  AccountBloc get _resolvedAccountBloc {
    return _accountBloc ??= (sl.isRegistered<AccountBloc>()
        ? sl<AccountBloc>()
        : AccountBloc(repository: InMemoryAccountRepository()))
      ..add(const AccountStarted());
  }

  HistoryBloc get _resolvedHistoryBloc {
    return _historyBloc ??= (sl.isRegistered<HistoryBloc>()
        ? sl<HistoryBloc>()
        : HistoryBloc(repository: InMemoryHistoryRepository()))
      ..add(const HistoryStarted());
  }

  DriverBloc get _resolvedDriverBloc {
    return _driverBloc ??= (sl.isRegistered<DriverBloc>()
        ? sl<DriverBloc>()
        : DriverBloc());
  }

  @override
  void initState() {
    super.initState();
    _authBloc = sl<AuthBloc>()..add(const AuthCheckRequested());
    _accountBloc = _resolvedAccountBloc;
    _historyBloc = _resolvedHistoryBloc;
    _driverBloc = _resolvedDriverBloc;
  }

  @override
  void dispose() {
    _authBloc.close();
    _accountBloc?.close();
    _historyBloc?.close();
    _driverBloc?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accountBloc = _resolvedAccountBloc;
    final historyBloc = _resolvedHistoryBloc;
    final driverBloc = _resolvedDriverBloc;

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _authBloc),
        BlocProvider.value(value: accountBloc),
        BlocProvider.value(value: historyBloc),
        BlocProvider.value(value: driverBloc),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            accountBloc.add(AccountSyncedWithUser(state.user));
          }
        },
        child: BlocBuilder<AccountBloc, AccountState>(
          builder: (context, accountState) {
            return MaterialApp(
              title: AppConfig.current.appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: accountState.themeMode,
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
                  AuthAuthenticated() =>
                    accountState.data.role == AppRole.driver
                        ? const DriverShellPage()
                        : const MainShellPage(),
                  AuthInitial() || AuthLoading() => const _SplashView(),
                  _ => const AuthPage(),
                },
              ),
            );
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
