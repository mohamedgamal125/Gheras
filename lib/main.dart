import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/di/injection.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.validate();

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );

  await configureDependencies();

  final authCubit = sl<AuthCubit>();
  runApp(RafiqApp(authCubit: authCubit));

  // The router shows the splash until this finishes.
  await authCubit.checkSession(
    holdUntil: Future.delayed(AppConfig.splashHold),
  );
}