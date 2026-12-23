import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/auth_module.dart';
import '../../features/groups/groups_module.dart';
import '../../features/students/students_module.dart';
import '../../features/memorization/memorization_module.dart';
import '../../features/student_home/student_home_module.dart';
import '../../features/attendance/attendance_module.dart';
final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  sl.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);

  registerAuthModule(sl);
  registerStudentsModule(sl);
  registerGroupsModule(sl);
  registerMemorizationModule(sl);
  registerStudentHomeModule(sl);
  registerAttendanceModule(sl);
}