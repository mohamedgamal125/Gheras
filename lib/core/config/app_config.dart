class AppConfig {
  AppConfig._();

  /// Minimum time the splash stays on screen.
  static const Duration splashHold = Duration(milliseconds: 5800);
  static const String resetRedirectUrl = 'rafiq://reset-callback/';
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey =
  String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Must match STUDENT_EMAIL_DOMAIN in the create-student Edge Function.
  static const String studentEmailDomain = 'students.rafiq.app';

  static void validate() {
    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      throw StateError(
        'Missing SUPABASE_URL or SUPABASE_ANON_KEY. '
            'Run with --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...',
      );
    }
  }
}