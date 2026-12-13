import 'package:get_it/get_it.dart';

import 'data/datasources/students_remote_datasource.dart';
import 'data/repositories/students_repository_impl.dart';
import 'domain/repositories/students_repository.dart';
import 'domain/usecases/students_usecases.dart';
import 'presentation/cubit/student_form_cubit.dart';
import 'presentation/cubit/student_profile_cubit.dart';
import 'presentation/cubit/students_cubit.dart';

void registerStudentsModule(GetIt sl) {
  sl.registerLazySingleton<StudentsRemoteDataSource>(
        () => StudentsRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<StudentsRepository>(
        () => StudentsRepositoryImpl(sl()),
  );

  sl.registerLazySingleton(() => GetStudents(sl()));
  sl.registerLazySingleton(() => GetStudent(sl()));
  sl.registerLazySingleton(() => CreateStudent(sl()));
  sl.registerLazySingleton(() => UpdateStudent(sl()));
  sl.registerLazySingleton(() => SetStudentActive(sl()));
  sl.registerLazySingleton(() => ResetStudentPassword(sl()));

  sl.registerFactory(() => StudentsCubit(getStudents: sl()));
  sl.registerFactory(
        () => StudentFormCubit(createStudent: sl(), updateStudent: sl()),
  );
  sl.registerFactory(
        () => StudentProfileCubit(
      getStudent: sl(),
      setActive: sl(),
      resetPassword: sl(),
    ),
  );
}