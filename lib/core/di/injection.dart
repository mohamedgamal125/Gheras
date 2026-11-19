import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/auth_module.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {


  sl.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);
  registerAuthModule(sl);



}