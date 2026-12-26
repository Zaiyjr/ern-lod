import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import 'core/network/mock_http_client.dart';
import 'features/account/data/repositories/in_memory_account_repository.dart';
import 'features/account/domain/repositories/account_repository.dart';
import 'features/account/presentation/bloc/account_bloc.dart';
import 'features/auth/data/datasources/auth_local_data_source.dart';
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/check_auth_status.dart';
import 'features/auth/domain/usecases/google_sign_in.dart';
import 'features/auth/domain/usecases/register.dart';
import 'features/auth/domain/usecases/sign_in.dart';
import 'features/auth/domain/usecases/sign_out.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/driver/presentation/bloc/driver_bloc.dart';
import 'features/history/data/repositories/in_memory_history_repository.dart';
import 'features/history/domain/repositories/history_repository.dart';
import 'features/history/presentation/bloc/history_bloc.dart';

/// Service locator, wired dependency-injection-first:
/// datasource → repository → use case → bloc.
///
/// Each layer only ever sees the layer beneath its own abstraction
/// (e.g. use cases receive [AuthRepository], not the impl).
final GetIt sl = GetIt.instance;

Future<void> initInjection() async {
  // Datasources
  sl.registerLazySingleton<http.Client>(() => MockHttpClient());
  sl.registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(client: sl<http.Client>()));
  sl.registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl());

  // Repository (registered against its domain contract)
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(
        remoteDataSource: sl(),
        localDataSource: sl(),
      ));
  sl.registerLazySingleton<AccountRepository>(
    () => InMemoryAccountRepository(),
  );
  sl.registerLazySingleton<HistoryRepository>(
    () => InMemoryHistoryRepository(),
  );

  // Use cases
  sl.registerLazySingleton(() => SignIn(sl()));
  sl.registerLazySingleton(() => GoogleSignIn(sl()));
  sl.registerLazySingleton(() => Register(sl()));
  sl.registerLazySingleton(() => CheckAuthStatus(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));

  // Bloc (factory: a fresh instance per screen mount)
  sl.registerFactory(
    () => AuthBloc(
      signIn: sl(),
      googleSignIn: sl(),
      register: sl(),
      checkAuthStatus: sl(),
      signOut: sl(),
    ),
  );
  sl.registerFactory(
    () => AccountBloc(repository: sl()),
  );
  sl.registerFactory(
    () => HistoryBloc(repository: sl()),
  );
  sl.registerFactory(
    () => DriverBloc(),
  );
}
