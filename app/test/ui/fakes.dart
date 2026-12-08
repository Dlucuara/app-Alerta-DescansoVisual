import 'dart:async';

import 'package:descansovisual/core/core.dart';
import 'package:descansovisual/data/break_repository.dart';
import 'package:descansovisual/data/providers.dart';
import 'package:descansovisual/ui/app.dart';
import 'package:descansovisual/ui/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// In-memory repository for widget tests.
class FakeBreakRepository implements BreakRepository {
  BreakSettings settings = const BreakSettings();
  SchedulerState schedulerState = const SchedulerState();
  final events = <BreakEvent>[];
  Appearance appearance = const Appearance();
  final _changes = StreamController<void>.broadcast();

  @override
  Future<BreakSettings> loadSettings() async => settings;

  @override
  Stream<BreakSettings> watchSettings() async* {
    yield settings;
    await for (final _ in _changes.stream) {
      yield settings;
    }
  }

  @override
  Future<void> saveSettings(BreakSettings s) async {
    settings = s;
    _changes.add(null);
  }

  @override
  Future<Appearance> loadAppearance() async => appearance;

  @override
  Stream<Appearance> watchAppearance() async* {
    yield appearance;
    await for (final _ in _changes.stream) {
      yield appearance;
    }
  }

  @override
  Future<void> saveAppearance(Appearance a) async {
    appearance = a;
    _changes.add(null);
  }

  @override
  Future<SchedulerState> loadSchedulerState() async => schedulerState;

  @override
  Future<void> saveSchedulerState(SchedulerState s) async => schedulerState = s;

  @override
  Future<void> addEvent(BreakEvent e) async {
    events.add(e);
    _changes.add(null);
  }

  @override
  Future<List<BreakEvent>> eventsOn(DateTime day) async => _on(day);

  @override
  Stream<List<BreakEvent>> watchEventsOn(DateTime day) async* {
    yield _on(day);
    await for (final _ in _changes.stream) {
      yield _on(day);
    }
  }

  List<BreakEvent> _on(DateTime day) => events
      .where(
        (e) =>
            e.at.year == day.year &&
            e.at.month == day.month &&
            e.at.day == day.day,
      )
      .toList();
}

/// A clock the test moves by hand.
class TestClock {
  TestClock(this.now);
  DateTime now;
  DateTime call() => now;
}

/// Pumps the app with fakes, in Spanish unless [locale] says otherwise.
Future<void> pumpApp(
  WidgetTester tester, {
  required FakeBreakRepository repo,
  required TestClock clock,
  Locale locale = const Locale('es'),
}) async {
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        breakRepositoryProvider.overrideWithValue(repo),
        nowProvider.overrideWithValue(clock.call),
      ],
      child: const DescansoVisualApp(),
    ),
  );
  await tester.pump();
}

/// Advances the fake clock and the test timers together.
Future<void> advance(WidgetTester tester, TestClock clock, Duration d) async {
  final step = const Duration(seconds: 1);
  for (var t = Duration.zero; t < d; t += step) {
    clock.now = clock.now.add(step);
    await tester.pump(step);
  }
}

/// Unmounts the app so periodic timers stop before the test ends.
Future<void> unmount(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox());
