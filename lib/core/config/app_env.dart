/// Compile-time environment configuration supplied via --dart-define.
/// Never embed service_role keys or database secrets here.
class AppEnv {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String appEnv = String.fromEnvironment('APP_ENV', defaultValue: 'local');

  static bool get isSupabaseConfigured =>
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;

  static bool get isProduction => appEnv.toLowerCase() == 'production';
}
