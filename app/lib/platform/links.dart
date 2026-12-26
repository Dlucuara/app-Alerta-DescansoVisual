import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// The privacy policy (FR-22, in `site/privacy/`), in the app's language.
Uri privacyPolicyPage(String language) => Uri.parse(
  'https://dlucuara.github.io/app-Alerta-DescansoVisual/privacy/#$language',
);

/// Opens a web page in the browser; false if it could not. Override in tests.
final openLinkProvider = Provider<Future<bool> Function(Uri page)>(
  (ref) => (page) async {
    try {
      return await launchUrl(page, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  },
);
