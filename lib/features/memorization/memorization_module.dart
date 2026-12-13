import 'package:get_it/get_it.dart';

import 'data/datasources/memorization_remote_datasource.dart';
import 'data/repositories/memorization_repository_impl.dart';
import 'domain/repositories/memorization_repository.dart';
import 'domain/usecases/memorization_usecases.dart';
import 'presentation/cubit/assignments_cubit.dart';
import 'presentation/cubit/history_cubit.dart';
import 'presentation/cubit/recitation_form_cubit.dart';

void registerMemorizationModule(GetIt sl) {
  sl.registerLazySingleton<MemorizationRemoteDataSource>(
        () => MemorizationRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<MemorizationRepository>(
        () => MemorizationRepositoryImpl(sl()),
  );

  sl.registerLazySingleton(() => GetSurahs(sl()));
  sl.registerLazySingleton(() => GetPendingAssignments(sl()));
  sl.registerLazySingleton(() => GetStudentSessions(sl()));
  sl.registerLazySingleton(() => SaveRecitation(sl()));

  sl.registerFactory(() => AssignmentsCubit(sl()));
  sl.registerFactory(() => HistoryCubit(sl()));
  sl.registerFactory(
        () => RecitationFormCubit(
      getSurahs: sl(),
      getPending: sl(),
      saveRecitation: sl(),
    ),
  );
}