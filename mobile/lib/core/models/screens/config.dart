/// Build-time public configuration. Never put service role / secret API keys here.
class AppConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:8000');
  static const revenueCatPublicKey = String.fromEnvironment('REVENUECAT_PUBLIC_KEY');
  static const forceDemo = bool.fromEnvironment('DEMO_MODE', defaultValue: false);
  static bool get demo => forceDemo || supabaseUrl.isEmpty || supabaseAnonKey.isEmpty;
  static bool get billingReady => !demo && revenueCatPublicKey.isNotEmpty;
}
