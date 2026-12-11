import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'android_break_alarms.dart';
import 'break_alarms.dart';
import 'desktop_shell.dart';
import 'windows_shell.dart';

/// The desktop integration for this platform. Override in tests.
final desktopShellProvider = Provider<DesktopShell>((ref) {
  final shell = Platform.isWindows ? WindowsShell() : const NoopDesktopShell();
  ref.onDispose(shell.dispose);
  return shell;
});

/// System alarms for breaks (Android). Override in tests.
final breakAlarmsProvider = Provider<BreakAlarms>(
  (ref) =>
      Platform.isAndroid ? AndroidBreakAlarms() : const NoopBreakAlarms(),
);

/// Whether breaks can cover other apps ("Display over other apps");
/// refreshed when the app comes back to the foreground.
final overlayAllowedProvider = FutureProvider<bool>(
  (ref) => ref.watch(breakAlarmsProvider).canDrawOverlays(),
);

/// Whether break alarms fire on time; refreshed when the app comes back to
/// the foreground (the user may have changed the permission).
final exactAlarmsProvider = FutureProvider<bool>(
  (ref) => ref.watch(breakAlarmsProvider).canScheduleExact(),
);
