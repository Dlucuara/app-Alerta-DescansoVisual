import 'package:flutter_riverpod/flutter_riverpod.dart';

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

/// The saved look of the app (light/dark, accent color).
final appearanceProvider = StreamProvider<Appearance>((ref) {
  return ref.watch(breakRepositoryProvider).watchAppearance();
});

/// Whether the app starts with the operating system (Windows).
final startWithSystemProvider = StreamProvider<bool>((ref) {
  return ref.watch(breakRepositoryProvider).watchStartWithSystem();
});
