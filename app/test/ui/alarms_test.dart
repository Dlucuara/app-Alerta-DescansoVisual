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
    expect(alarms.resultsCallback, isNotNull);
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
    final plan = alarms.plan!;
    expect(plan.kind, BreakKind.active);
    expect(plan.duration, const Duration(minutes: 5));
    expect(plan.texts.activeTitle, 'Pausa activa');
    expect(plan.texts.action, 'Empezar descanso ahora');
    expect(plan.texts.channel, 'Descansos');
    expect(plan.texts.nextActive, 'Próxima pausa activa');
    expect(plan.texts.atTimePattern, 'a las %s');
    expect(plan.texts.endsAtPattern, 'Termina a las %s');
    // With only active breaks all day, each one is followed by the next.
    expect(plan.followUp?.delay, const Duration(minutes: 60));
    expect(plan.followUp?.kind, BreakKind.active);
    expect(plan.followUp?.repeat, isTrue);

    setLifecycle(tester, AppLifecycleState.hidden);
    setLifecycle(tester, AppLifecycleState.inactive);
    setLifecycle(tester, AppLifecycleState.resumed);
    await tester.pump();
    expect(alarms.scheduledAt, isNull);
    expect(alarms.calls.last, 'cancel');
    await unmount(tester);
  });

  testWidgets('with the app open, a break waits for a call to end', (
    tester,
  ) async {
    repo.schedulerState = SchedulerState(
      lastActiveBreakAt: DateTime(2026, 12, 8, 7, 30),
    );
    alarms
      ..overlay = true
      ..busy = true;
    await pumpApp(tester, repo: repo, clock: clock, alarms: alarms);
    await advance(tester, clock, const Duration(seconds: 5));
    expect(alarms.calls, isNot(contains('startBreak')));
    alarms.busy = false;
    await advance(tester, clock, const Duration(seconds: 32));
    expect(alarms.calls, contains('startBreak'));
    expect(alarms.startedPlan!.waitWhileBusy, isTrue);
    await unmount(tester);
  });

  testWidgets('stopped: no alarm in the background', (tester) async {
    repo.schedulerState = const SchedulerState(running: false);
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

  testWidgets('a break schedules its end; skipping cancels it', (tester) async {
    repo.schedulerState = SchedulerState(
      lastActiveBreakAt: DateTime(2026, 12, 8, 8),
    );
    clock.now = DateTime(2026, 12, 8, 8, 59, 58);
    await pumpApp(tester, repo: repo, clock: clock, alarms: alarms);
    await advance(tester, clock, const Duration(seconds: 3));
    expect(find.text('Pausa activa'), findsOneWidget);
    expect(alarms.breakEndAt, isNotNull);
    expect(
      alarms.breakEndAt!.difference(clock.now).inMinutes,
      inInclusiveRange(4, 5),
    );
    expect(alarms.breakEndTexts?.breakOverTitle, 'Descanso terminado');

    // Leaving the app during the break does not set the next-break alarm.
    setLifecycle(tester, AppLifecycleState.inactive);
    setLifecycle(tester, AppLifecycleState.hidden);
    await tester.pump();
    expect(alarms.calls, isNot(contains('schedule')));
    setLifecycle(tester, AppLifecycleState.inactive);
    setLifecycle(tester, AppLifecycleState.resumed);

    await tester.tap(find.text('Saltar'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(alarms.calls.last, 'cancelBreakEnd');
    await unmount(tester);
  });

  testWidgets('settings say when reminders may be late and open the setting', (
    tester,
  ) async {
    alarms.exact = false;
    await pumpApp(tester, repo: repo, clock: clock, alarms: alarms);
    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.tap(find.text('Este dispositivo'));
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
    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Avisos puntuales'), findsNothing);
    await unmount(tester);
  });

  testWidgets('settings offer to block apps and open the permission', (
    tester,
  ) async {
    await pumpApp(tester, repo: repo, clock: clock, alarms: alarms);
    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.tap(find.text('Este dispositivo'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    await tester.scrollUntilVisible(
      find.text('Bloquear apps durante el descanso'),
      200,
    );
    expect(find.textContaining('Sin permiso'), findsOneWidget);
    await tester.tap(find.text('Bloquear apps durante el descanso'));
    expect(alarms.calls.last, 'openOverlaySettings');

    alarms.overlay = true;
    setLifecycle(tester, AppLifecycleState.inactive);
    setLifecycle(tester, AppLifecycleState.hidden);
    setLifecycle(tester, AppLifecycleState.inactive);
    setLifecycle(tester, AppLifecycleState.resumed);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.textContaining('quedan tapadas'), findsOneWidget);
    await unmount(tester);
  });

  group('overlay break', () {
    setUp(() {
      alarms.overlay = true;
      repo.schedulerState = SchedulerState(
        lastActiveBreakAt: DateTime(2026, 12, 8, 8),
      );
      clock.now = DateTime(2026, 12, 8, 8, 59, 58);
    });

    testWidgets('a due break covers other apps instead of the break screen', (
      tester,
    ) async {
      await pumpApp(tester, repo: repo, clock: clock, alarms: alarms);
      await advance(tester, clock, const Duration(seconds: 3));
      expect(alarms.calls, contains('startBreak'));
      expect(alarms.startedPlan?.kind, BreakKind.active);
      expect(alarms.startedPlan?.duration, const Duration(minutes: 5));
      expect(alarms.calls, isNot(contains('scheduleBreakEnd')));
      // Home stays; the break is drawn by Android.
      expect(find.text('Saltar'), findsNothing);

      // No second break while it runs.
      await advance(tester, clock, const Duration(seconds: 5));
      expect(alarms.calls.where((c) => c == 'startBreak'), hasLength(1));

      final end = DateTime(2026, 12, 8, 9, 5);
      alarms.endOverlayBreak(BreakOutcome.completed, end);
      await tester.pump();
      await tester.pump();
      expect(repo.events.single.outcome, BreakOutcome.completed);
      expect(repo.events.single.at, end);
      expect(repo.schedulerState.lastActiveBreakAt, end);
      // Back in the foreground: the app counts, so no alarm.
      expect(alarms.calls.last, 'cancel');
      await unmount(tester);
    });

    testWidgets('a break that ended in the background schedules the next', (
      tester,
    ) async {
      await pumpApp(tester, repo: repo, clock: clock, alarms: alarms);
      await advance(tester, clock, const Duration(seconds: 3));
      setLifecycle(tester, AppLifecycleState.inactive);
      setLifecycle(tester, AppLifecycleState.hidden);
      setLifecycle(tester, AppLifecycleState.paused);
      await tester.pump();
      // During the break, no next-break alarm yet.
      expect(alarms.calls, isNot(contains('schedule')));

      final at = DateTime(2026, 12, 8, 9, 1);
      alarms.endOverlayBreak(BreakOutcome.interrupted, at);
      await tester.pump();
      await tester.pump();
      expect(repo.events.single.outcome, BreakOutcome.interrupted);
      expect(alarms.scheduledAt, DateTime(2026, 12, 8, 10, 1));
      setLifecycle(tester, AppLifecycleState.hidden);
      setLifecycle(tester, AppLifecycleState.inactive);
      setLifecycle(tester, AppLifecycleState.resumed);
      await unmount(tester);
    });

    testWidgets('results queued while closed are recorded at start', (
      tester,
    ) async {
      repo.schedulerState = SchedulerState(
        lastActiveBreakAt: DateTime(2026, 12, 8, 7, 30),
      );
      clock.now = DateTime(2026, 12, 8, 8, 40);
      alarms.pendingResults.add((
        kind: BreakKind.active,
        outcome: BreakOutcome.completed,
        at: DateTime(2026, 12, 8, 8, 35),
      ));
      await pumpApp(tester, repo: repo, clock: clock, alarms: alarms);
      await tester.pump();
      await tester.pump();
      expect(repo.events.single.at, DateTime(2026, 12, 8, 8, 35));
      expect(
        repo.schedulerState.lastActiveBreakAt,
        DateTime(2026, 12, 8, 8, 35),
      );
      await unmount(tester);
    });

    testWidgets('without the permission the app shows its own screen', (
      tester,
    ) async {
      alarms.overlay = false;
      await pumpApp(tester, repo: repo, clock: clock, alarms: alarms);
      await advance(tester, clock, const Duration(seconds: 3));
      expect(alarms.calls, contains('startBreak'));
      expect(find.text('Saltar'), findsOneWidget);
      await tester.tap(find.text('Saltar'));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      await unmount(tester);
    });
  });
}
