/// Backend settings, injected at build time so no key is ever written in code:
///
///   flutter run --dart-define-from-file=env/supabase.json
///   flutter build apk --dart-define-from-file=env/supabase.json
///
/// Only PUBLIC client keys belong here (Supabase URL + anon key, RevenueCat
/// public SDK key). The Supabase service_role key, the Brevo SMTP/API key and
/// the RevenueCat webhook secret must never be in the app — they live only as
/// Supabase secrets (see docs/BACKEND.md).
class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const revenueCatAndroidKey = String.fromEnvironment(
    'REVENUECAT_ANDROID_KEY',
  );

  /// False until the credentials are provided; the app then stays local-only.
  static bool get hasSupabase =>
      supabaseUrl.startsWith('https://') && supabaseAnonKey.isNotEmpty;

  static bool get hasBilling => revenueCatAndroidKey.isNotEmpty;
}
