import 'package:get_it/get_it.dart';

import 'data/datasources/student_home_remote_datasource.dart';
import 'data/repositories/student_home_repository_impl.dart';
import 'domain/repositories/student_home_repository.dart';
import 'domain/usecases/student_home_usecases.dart';
import 'presentation/cubit/student_home_cubit.dart';

void registerStudentHomeModule(GetIt sl) {
  sl.registerLazySingleton<StudentHomeRemoteDataSource>(
        () => StudentHomeRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<StudentHomeRepository>(
        () => StudentHomeRepositoryImpl(sl()),
  );

  sl.registerLazySingleton(() => GetMyStudent(sl()));
  sl.registerLazySingleton(() => GetStudentProgress(sl()));

  sl.registerFactory(
        () => StudentHomeCubit(
      getMe: sl(),
      getAssignments: sl(),
      getSessions: sl(),
      getProgress: sl(),
    ),
  );
}