import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'ui/app.dart';
import 'ui/overlay_break.dart';

/// With `--hidden` (used when starting with Windows) the native runner keeps
/// the window hidden and the app lives in the tray.
void main(List<String> args) {
  // Bundled font, shown in the app's licenses page.
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/DSEG-LICENSE.txt');
    yield LicenseEntryWithLineBreaks(['DSEG'], text);
  });
  runApp(const ProviderScope(child: DescansoVisualApp()));
}

/// Entry point of the second Flutter engine that draws the break over other
/// apps on Android (`BreakSession.kt`, ADR 0009).
@pragma('vm:entry-point')
void overlayMain(List<String> args) {
  runApp(OverlayBreakApp(args: OverlayBreakArgs.parse(args)));
}
