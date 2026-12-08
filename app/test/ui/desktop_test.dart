import 'package:descansovisual/core/core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late FakeBreakRepository repo;
  late TestClock clock;
  late FakeDesktopShell shell;

  setUp(() {
    repo = FakeBreakRepository();
    clock = TestClock(DateTime(2026, 12, 7, 8, 30));
    shell = FakeDesktopShell();
  });

  testWidgets('starts the tray and applies "start with Windows"', (
    tester,
  ) async {
    await pumpApp(tester, repo: repo, clock: clock, shell: shell);
    await tester.pump();
    expect(shell.calls, containsAllInOrder(['start', 'startWithSystem:true']));
    expect(shell.texts!.quit, 'Salir');

    await advance(tester, clock, const Duration(seconds: 1));
    expect(shell.tooltip, 'Descanso Visual · próxima pausa activa en 60 min');
    expect(shell.paused, isFalse);
    await unmount(tester);
  });

  testWidgets('a due break notifies, then ends', (tester) async {
    repo.schedulerState = SchedulerState(
      lastActiveBreakAt: DateTime(2026, 12, 7, 8),
    );
    clock.now = DateTime(2026, 12, 7, 8, 59, 58);
    await pumpApp(tester, repo: repo, clock: clock, shell: shell);

    await advance(tester, clock, const Duration(seconds: 3));
    expect(shell.calls, contains('breakStarted:Pausa activa'));

    await tester.tap(find.text('Saltar'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(shell.calls.last, 'breakEnded');
    await unmount(tester);
  });

  testWidgets('tray actions pause, resume, open and start a break', (
    tester,
  ) async {
    await pumpApp(tester, repo: repo, clock: clock, shell: shell);
    await tester.pump();

    shell.actions!.pause(null);
    await advance(tester, clock, const Duration(seconds: 1));
    expect(repo.schedulerState.pausedIndefinitely, isTrue);
    expect(shell.paused, isTrue);
    expect(shell.tooltip, 'Descanso Visual · Avisos pausados');

    shell.actions!.resume();
    await advance(tester, clock, const Duration(seconds: 1));
    expect(shell.paused, isFalse);

    shell.actions!.openWindow();
    expect(shell.calls, contains('showWindow'));

    shell.actions!.startBreakNow();
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Saltar'), findsOneWidget);
    await tester.tap(find.text('Saltar'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(repo.events.single.outcome, BreakOutcome.skipped);
    await unmount(tester);
  });

  testWidgets('the Home "start now" button goes through the shell, silently', (
    tester,
  ) async {
    await pumpApp(tester, repo: repo, clock: clock, shell: shell);
    await tester.tap(find.text('Empezar descanso ahora'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(shell.calls, contains('breakStarted:Pausa activa:silent'));

    await tester.tap(find.text('Saltar'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(shell.calls.last, 'breakEnded');
    await unmount(tester);
  });

  testWidgets('"Start with Windows" switch saves and applies', (tester) async {
    await pumpApp(tester, repo: repo, clock: clock, shell: shell);
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    await tester.scrollUntilVisible(find.text('Iniciar con Windows'), 200);
    await tester.tap(find.text('Iniciar con Windows'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(repo.startWithSystem, isFalse);
    expect(shell.startWithSystem, isFalse);
    await unmount(tester);
  });

  testWidgets('the switch is hidden without desktop integration', (
    tester,
  ) async {
    await pumpApp(tester, repo: repo, clock: clock);
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Iniciar con Windows'), findsNothing);
    await unmount(tester);
  });
}
