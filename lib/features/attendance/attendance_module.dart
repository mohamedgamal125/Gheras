import 'package:get_it/get_it.dart';

import 'data/datasources/attendance_remote_datasource.dart';
import 'data/repositories/attendance_repository_impl.dart';
import 'domain/repositories/attendance_repository.dart';
import 'domain/usecases/attendance_usecases.dart';
import 'presentation/cubit/absentees_cubit.dart';
import 'presentation/cubit/attendance_history_cubit.dart';
import 'presentation/cubit/attendance_sheet_cubit.dart';

void registerAttendanceModule(GetIt sl) {
  sl.registerLazySingleton<AttendanceRemoteDataSource>(
        () => AttendanceRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AttendanceRepository>(
        () => AttendanceRepositoryImpl(sl()),
  );

  sl.registerLazySingleton(() => GetAttendanceSheet(sl()));
  sl.registerLazySingleton(() => SaveAttendance(sl()));
  sl.registerLazySingleton(() => GetStudentMonthAttendance(sl()));
  sl.registerLazySingleton(() => GetAbsentees(sl()));

  sl.registerFactory(
        () => AttendanceSheetCubit(getSheet: sl(), saveAttendance: sl()),
  );
  sl.registerFactory(() => AttendanceHistoryCubit(sl()));
  sl.registerFactory(() => AbsenteesCubit(sl()));
}