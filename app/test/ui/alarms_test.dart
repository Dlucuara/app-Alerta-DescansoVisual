import 'package:descansovisual/core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  late FakeBreakRepository repo;
  late TestClock clock;
  late FakeBreakAlarms alarms;

  setUp(() {
    repo = FakeBreakRepository();
    clock = TestClock(DateTime(2026, 12, 8, 8, 30));
    alarms = FakeBreakAlarms();
  });

  void setLifecycle(WidgetTester tester, AppLifecycleState state) =>
      tester.binding.handleAppLifecycleStateChanged(state);

  testWidgets('asks for notifications and clears a stale alarm at start', (
    tester,
  ) async {
    await pumpApp(tester, repo: repo, clock: clock, alarms: alarms);
    await tester.pump();
    expect(alarms.calls, ['requestNotificationPermission', 'cancel']);
    await unmount(tester);
  });

  testWidgets('in the background the next break is an alarm; back, cancelled', (
    tester,
  ) async {
    await pumpApp(tester, repo: repo, clock: clock, alarms: alarms);
    await tester.pump();

    setLifecycle(tester, AppLifecycleState.inactive);
    setLifecycle(tester, AppLifecycleState.hidden);
    setLifecycle(tester, AppLifecycleState.paused);
    await tester.pump();
    // Opened at 8:30 with no break today: the active break is at 9:30.
    expect(alarms.scheduledAt, DateTime(2026, 12, 8, 9, 30));
    expect(alarms.texts?.title, 'Pausa activa');
    expect(alarms.texts?.action, 'Empezar descanso ahora');
    expect(alarms.texts?.channel, 'Descansos');

    setLifecycle(tester, AppLifecycleState.hidden);
    setLifecycle(tester, AppLifecycleState.inactive);
    setLifecycle(tester, AppLifecycleState.resumed);
    await tester.pump();
    expect(alarms.scheduledAt, isNull);
    expect(alarms.calls.last, 'cancel');
    await unmount(tester);
  });

  testWidgets('paused indefinitely: no alarm in the background', (
    tester,
  ) async {
    repo.schedulerState = SchedulerState(
      lastActiveBreakAt: DateTime(2026, 12, 8, 8),
      pausedAt: DateTime(2026, 12, 8, 8, 10),
      pausedIndefinitely: true,
    );
    await pumpApp(tester, repo: repo, clock: clock, alarms: alarms);
    await tester.pump();
    setLifecycle(tester, AppLifecycleState.inactive);
    setLifecycle(tester, AppLifecycleState.hidden);
    await tester.pump();
    expect(alarms.calls, isNot(contains('schedule')));
    setLifecycle(tester, AppLifecycleState.inactive);
    setLifecycle(tester, AppLifecycleState.resumed);
    await unmount(tester);
  });

  testWidgets('settings say when reminders may be late and open the setting', (
    tester,
  ) async {
    alarms.exact = false;
    await pumpApp(tester, repo: repo, clock: clock, alarms: alarms);
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    await tester.scrollUntilVisible(find.text('Avisos puntuales'), 200);
    expect(find.textContaining('pueden llegar tarde'), findsOneWidget);
    await tester.tap(find.text('Avisos puntuales'));
    expect(alarms.calls.last, 'openExactAlarmSettings');

    // The user allows it and comes back to the app.
    alarms.exact = true;
    setLifecycle(tester, AppLifecycleState.inactive);
    setLifecycle(tester, AppLifecycleState.hidden);
    setLifecycle(tester, AppLifecycleState.inactive);
    setLifecycle(tester, AppLifecycleState.resumed);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.textContaining('llegan a su hora'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('without system alarms there is no reminders setting', (
    tester,
  ) async {
    await pumpApp(tester, repo: repo, clock: clock);
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Avisos puntuales'), findsNothing);
    await unmount(tester);
  });
}
