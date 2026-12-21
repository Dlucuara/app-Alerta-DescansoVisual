import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/core.dart';
import 'sync/sync_config.dart';
import 'ui/app.dart';
import 'ui/overlay_break.dart';
import 'ui/providers.dart';

/// With `--hidden` (used when starting with Windows) the native runner keeps
/// the window hidden and the app lives in the tray.
Future<void> main(List<String> args) async {
  // Bundled font, shown in the app's licenses page.
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/DSEG-LICENSE.txt');
    yield LicenseEntryWithLineBreaks(['DSEG'], text);
  });
  // Sync with the user's other devices, when built with a Supabase project
  // (ADR 0007). It restores the saved session; no network needed here.
  if (SyncConfig.isConfigured) {
    WidgetsFlutterBinding.ensureInitialized();
    try {
      await Supabase.initialize(
        url: SyncConfig.url,
        publishableKey: SyncConfig.publishableKey,
        // Keep hearing other devices' changes in the background (Windows
        // tray, Android while the app is alive) instead of disconnecting
        // as soon as the window is hidden.
        realtimeLifecycleOptions: const RealtimeLifecycleOptions.manual(),
      );
    } catch (e) {
      debugPrint('Sync disabled: $e');
    }
  }
  runApp(const ProviderScope(child: DescansoVisualApp()));
}

/// Entry point of the second Flutter engine that draws the break over other
/// apps on Android (`BreakSession.kt`, ADR 0009).
@pragma('vm:entry-point')
Future<void> overlayMain(List<String> args) async {
  final parsed = OverlayBreakArgs.tryParse(args);
  if (parsed == null) {
    // Nothing to show: close the overlay window at once rather than leave
    // it over the screen without the emergency exit.
    WidgetsFlutterBinding.ensureInitialized();
    await OverlayBreakApp.channel.invokeMethod('emergencyExit');
    return;
  }
  Color? system;
  if (parsed.accent == AccentColor.system) {
    WidgetsFlutterBinding.ensureInitialized();
    system = await systemColor();
  }
  runApp(OverlayBreakApp(args: parsed, systemColor: system));
}
