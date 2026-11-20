import 'package:get_it/get_it.dart';

import 'data/datasources/groups_remote_datasource.dart';
import 'data/repositories/groups_repository_impl.dart';
import 'domain/repositories/groups_repository.dart';
import 'domain/usecases/groups_usecases.dart';
import 'presentation/cubit/group_details_cubit.dart';
import 'presentation/cubit/group_form_cubit.dart';
import 'presentation/cubit/groups_cubit.dart';

void registerGroupsModule(GetIt sl) {
  sl.registerLazySingleton<GroupsRemoteDataSource>(
        () => GroupsRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<GroupsRepository>(() => GroupsRepositoryImpl(sl()));

  sl.registerLazySingleton(() => GetGroups(sl()));
  sl.registerLazySingleton(() => GetGroup(sl()));
  sl.registerLazySingleton(() => GetGroupMembers(sl()));
  sl.registerLazySingleton(() => SaveGroup(sl()));
  sl.registerLazySingleton(() => AssignStudentToGroup(sl()));

  sl.registerFactory(() => GroupsCubit(getGroups: sl()));
  sl.registerFactory(() => GroupFormCubit(saveGroup: sl()));
  sl.registerFactory(
        () => GroupDetailsCubit(
      getGroup: sl(),
      getMembers: sl(),
      assignStudent: sl(),
      getStudents: sl(),
    ),
  );
}