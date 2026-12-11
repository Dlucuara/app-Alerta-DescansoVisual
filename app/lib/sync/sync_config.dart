/// Supabase project the app syncs with (ADR 0007). Set at build time from
/// `supabase.json` (not in git, see `supabase.example.json`):
///
/// ```
/// flutter run --dart-define-from-file=supabase.json
/// ```
///
/// Without it the app works as before, on this device only.
abstract final class SyncConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}
