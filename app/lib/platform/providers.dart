import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'desktop_shell.dart';
import 'windows_shell.dart';

/// The desktop integration for this platform. Override in tests.
final desktopShellProvider = Provider<DesktopShell>((ref) {
  final shell = Platform.isWindows ? WindowsShell() : const NoopDesktopShell();
  ref.onDispose(shell.dispose);
  return shell;
});
