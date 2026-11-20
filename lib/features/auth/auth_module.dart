import 'package:get_it/get_it.dart';

import 'data/datasources/auth_remote_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/auth_usecases.dart';
import 'presentation/cubit/auth_cubit.dart';
import 'presentation/cubit/forgot_password_cubit.dart';

void registerAuthModule(GetIt sl) {
  sl.registerLazySingleton<AuthRemoteDataSource>(
        () => AuthRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));

  sl.registerLazySingleton(() => Login(sl()));
  sl.registerLazySingleton(() => Logout(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));
  sl.registerLazySingleton(() => SendPasswordReset(sl()));
  sl.registerLazySingleton(() => UpdatePassword(sl()));
  sl.registerLazySingleton(() => WatchPasswordRecovery(sl()));

  sl.registerLazySingleton(
        () => AuthCubit(
      login: sl(),
      logout: sl(),
      getCurrentUser: sl(),
      updatePassword: sl(),
      watchPasswordRecovery: sl(),
    ),
  );
  sl.registerFactory(() => ForgotPasswordCubit(sl()));
}