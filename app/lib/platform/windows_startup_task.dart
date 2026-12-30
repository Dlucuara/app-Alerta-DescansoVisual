import 'dart:ffi';
import 'dart:isolate';

/// Turns starting with Windows on or off in the Microsoft Store package
/// (MSIX, ADR 0014), and returns whether it is on now: Windows refuses to
/// turn it on after the user turned it off in Windows. `null` outside the
/// package, where the registry does it. See `windows/runner/startup_task.cpp`.
Future<bool?> setStartupTask({required bool enabled}) async {
  // The call waits for Windows: not on the UI thread.
  final result = await Isolate.run(() {
    final set = DynamicLibrary.executable()
        .lookupFunction<Int32 Function(Int32), int Function(int)>(
          'SetStartupTask',
        );
    return set(enabled ? 1 : 0);
  });
  return result == -1 ? null : result == 1;
}
