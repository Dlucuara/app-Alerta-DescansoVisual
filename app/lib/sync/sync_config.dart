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

  /// The page that checks that a person asks for a sign-in code (ADR 0012).
  /// Set it when the project has captcha protection on; `null` without it.
  static Uri? get captchaPage => captchaPageFrom(_captchaUrl);

  static const _captchaUrl = String.fromEnvironment('CAPTCHA_URL');

  static Uri? captchaPageFrom(String url) {
    final page = Uri.tryParse(url);
    return page != null && page.isScheme('https') && page.host.isNotEmpty
        ? page
        : null;
  }

  /// The test account for the stores' review, which signs in with a password
  /// instead of a code (ADR 0013). Empty without one.
  static const reviewEmail = String.fromEnvironment('REVIEW_EMAIL');

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}
