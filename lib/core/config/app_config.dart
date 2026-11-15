class AppConfig {
  AppConfig._();

  static const String supabaseUrl =
  String.fromEnvironment('SUPABASE_URL',defaultValue: 'https://xzssmfqtjsatuckwkniz.supabase.co');
  static const String supabaseAnonKey =
  String.fromEnvironment('SUPABASE_ANON_KEY',defaultValue: 'sb_publishable_u2HaFXIL6s9kRTZHDFOptg_WtgURyPO',);

  static void validate() {
    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      throw StateError(
        'Missing SUPABASE_URL or SUPABASE_ANON_KEY. '
            'Run with --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...',
      );
    }
  }
}