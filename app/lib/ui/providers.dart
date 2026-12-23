import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../data/providers.dart';

/// Source of the current time. Override in tests with a fake clock.
final nowProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Emits the current time every second, for countdowns and the break trigger.
final tickerProvider = StreamProvider<DateTime>((ref) {
  final now = ref.watch(nowProvider);
  return Stream.periodic(const Duration(seconds: 1), (_) => now());
});

/// Break history of one calendar day (pass a date at midnight).
final eventsOnDayProvider = StreamProvider.family<List<BreakEvent>, DateTime>((
  ref,
  day,
) {
  return ref.watch(breakRepositoryProvider).watchEventsOn(day);
});

/// Break history of the week that starts on a date (at midnight) and of the
/// week before it, to compare them.
final eventsOfWeekProvider = StreamProvider.family<List<BreakEvent>, DateTime>((
  ref,
  start,
) {
  return ref
      .watch(breakRepositoryProvider)
      .watchEventsBetween(
        DateTime(start.year, start.month, start.day - 7),
        DateTime(start.year, start.month, start.day + 7),
      );
});

/// The saved look of the app (light/dark, accent color).
final appearanceProvider = StreamProvider<Appearance>((ref) {
  return ref.watch(breakRepositoryProvider).watchAppearance();
});

/// The device's own color, for [AccentColor.system]: the wallpaper color on
/// Android 12+, the accent color on Windows. `null` where there is none.
final systemColorProvider = FutureProvider<Color?>((ref) => systemColor());

Future<Color?> systemColor() async {
  try {
    final palette = await DynamicColorPlugin.getCorePalette();
    if (palette != null) return Color(palette.primary.get(40));
    return await DynamicColorPlugin.getAccentColor();
  } catch (_) {
    return null; // Plugin missing (tests) or unsupported platform.
  }
}

/// Whether breaks wait on this device while the user is busy.
final waitWhileBusyProvider = StreamProvider<bool>((ref) {
  return ref.watch(breakRepositoryProvider).watchWaitWhileBusy();
});

/// Whether breaks fill the screen on this device (Windows).
final fullScreenBreakProvider = StreamProvider<bool>((ref) {
  return ref.watch(breakRepositoryProvider).watchFullScreenBreak();
});

/// Whether a due break is waiting because the user is busy; set by the app
/// shell.
final breakWaitingProvider = NotifierProvider<BreakWaiting, bool>(
  BreakWaiting.new,
);

class BreakWaiting extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool waiting) => state = waiting;
}

/// Whether the app starts with the operating system (Windows).
final startWithSystemProvider = StreamProvider<bool>((ref) {
  return ref.watch(breakRepositoryProvider).watchStartWithSystem();
});
