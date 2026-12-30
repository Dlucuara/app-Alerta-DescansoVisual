import 'package:descansovisual/core/core.dart';
import 'package:descansovisual/platform/desktop_shell.dart';
import 'package:flutter_test/flutter_test.dart';

import '../sync/fake_sync_backend.dart';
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
    expect(shell.tooltip, 'Off Screen · próxima pausa activa en 60 min');
    expect(shell.status, TimerStatus.running);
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

  testWidgets('breaks fill the screen until turned off in Settings', (
    tester,
  ) async {
    await pumpApp(tester, repo: repo, clock: clock, shell: shell);
    shell.actions!.startBreakNow();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(shell.fullScreen, isTrue);
    await tester.tap(find.text('Saltar'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Este dispositivo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Descanso a pantalla completa'));
    await tester.pump();
    expect(repo.fullScreenBreak, isFalse);

    shell.actions!.startBreakNow();
    await tester.pump(const Duration(milliseconds: 500));
    expect(shell.fullScreen, isFalse);
    await unmount(tester);
  });

  testWidgets('a break that runs to the end says it is over', (tester) async {
    repo.schedulerState = SchedulerState(
      lastActiveBreakAt: DateTime(2026, 12, 7, 8),
    );
    clock.now = DateTime(2026, 12, 7, 8, 59, 58);
    await pumpApp(tester, repo: repo, clock: clock, shell: shell);

    await advance(tester, clock, const Duration(seconds: 3));
    await advance(tester, clock, const Duration(minutes: 5));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(
      shell.calls,
      containsAllInOrder(['breakEnded', 'breakOver:Descanso terminado']),
    );
    await unmount(tester);
  });

  testWidgets('away from the computer: no break shown, counted on return', (
    tester,
  ) async {
    repo.schedulerState = SchedulerState(
      lastActiveBreakAt: DateTime(2026, 12, 7, 8),
    );
    clock.now = DateTime(2026, 12, 7, 8, 59, 58);
    // Away since 8:52: longer than the 5 min break when it comes due.
    shell.idle = const Duration(minutes: 7, seconds: 58);
    await pumpApp(tester, repo: repo, clock: clock, shell: shell);

    for (var i = 0; i < 5; i++) {
      shell.idle = shell.idle! + const Duration(seconds: 1);
      await advance(tester, clock, const Duration(seconds: 1));
    }
    expect(shell.calls, isNot(contains('breakStarted:Pausa activa')));
    expect(find.text('Saltar'), findsNothing);

    // Back at 9:00:03: the time away counts as the break.
    shell.idle = Duration.zero;
    await advance(tester, clock, const Duration(seconds: 1));
    await tester.pump();
    expect(repo.events.single.outcome, BreakOutcome.away);
    expect(repo.events.single.kind, BreakKind.active);
    expect(repo.schedulerState.lastActiveBreakAt, clock.now);
    expect(shell.calls, isNot(contains('breakStarted:Pausa activa')));
    await unmount(tester);
  });

  testWidgets('with a phone linked, being away before the break is due '
      'does not count', (tester) async {
    repo.schedulerState = SchedulerState(
      lastActiveBreakAt: DateTime(2026, 12, 7, 8),
    );
    clock.now = DateTime(2026, 12, 7, 8, 30);
    shell.idle = const Duration(minutes: 10);
    final server = FakeSyncServer()
      ..clock = clock.call
      ..tokens['phone'] = 'token';
    await pumpApp(
      tester,
      repo: repo,
      clock: clock,
      shell: shell,
      sync: FakeSyncBackend(server, email: 'david@example.com'),
    );
    await advance(tester, clock, const Duration(seconds: 1));
    shell.idle = Duration.zero;
    await advance(tester, clock, const Duration(seconds: 1));
    await tester.pump();
    expect(repo.events, isEmpty);
    expect(repo.schedulerState.lastActiveBreakAt, DateTime(2026, 12, 7, 8));
    await unmount(tester);
  });

  group('busy (full screen, microphone or camera)', () {
    setUp(() {
      repo.schedulerState = SchedulerState(
        lastActiveBreakAt: DateTime(2026, 12, 7, 8),
      );
      clock.now = DateTime(2026, 12, 7, 8, 59, 58);
      shell.busy = true;
    });

    testWidgets('the break waits, and shows 30 s after', (tester) async {
      await pumpApp(tester, repo: repo, clock: clock, shell: shell);
      await advance(tester, clock, const Duration(minutes: 2));
      expect(shell.calls, isNot(contains('breakStarted:Pausa activa')));
      expect(find.text('En espera hasta que termines'), findsOneWidget);
      expect(
        shell.tooltip,
        'Off Screen · descanso en espera hasta que termines',
      );

      shell.busy = false;
      await advance(tester, clock, const Duration(seconds: 28));
      expect(shell.calls, isNot(contains('breakStarted:Pausa activa')));
      await advance(tester, clock, const Duration(seconds: 3));
      expect(shell.calls, contains('breakStarted:Pausa activa'));
      await unmount(tester);
    });

    testWidgets('watching without input is not being away', (tester) async {
      shell.idle = const Duration(minutes: 20);
      await pumpApp(tester, repo: repo, clock: clock, shell: shell);
      await advance(tester, clock, const Duration(seconds: 5));
      shell.idle = Duration.zero;
      await advance(tester, clock, const Duration(seconds: 2));
      expect(repo.events, isEmpty);
      await unmount(tester);
    });

    testWidgets('turned off in Settings, the break shows', (tester) async {
      await pumpApp(tester, repo: repo, clock: clock, shell: shell);
      await tester.tap(find.byTooltip('Ajustes'));
      // Settings opens as a page: let its transition run.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Este dispositivo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.scrollUntilVisible(
        find.text('No interrumpir si estoy ocupado'),
        100,
      );
      await tester.tap(find.text('No interrumpir si estoy ocupado'));
      await tester.pump();
      expect(repo.waitWhileBusy, isFalse);
      await advance(tester, clock, const Duration(seconds: 3));
      expect(shell.calls, contains('breakStarted:Pausa activa'));
      await unmount(tester);
    });

    testWidgets('"start now" ignores it', (tester) async {
      await pumpApp(tester, repo: repo, clock: clock, shell: shell);
      shell.actions!.startBreakNow();
      await tester.pump(const Duration(milliseconds: 500));
      expect(shell.calls, contains('breakStarted:Pausa activa:silent'));
      await unmount(tester);
    });
  });

  group('two hours without using the computer', () {
    /// Moves the clock at once, as when the computer sleeps or time passes.
    Future<void> jump(WidgetTester tester, Duration d) async {
      clock.now = clock.now.add(d);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
    }

    setUp(() {
      clock.now = DateTime(2026, 12, 7, 9);
      repo.schedulerState = SchedulerState(lastActiveBreakAt: clock.now);
      shell.idle = Duration.zero;
    });

    testWidgets('stops the countdown and says so on return', (tester) async {
      await pumpApp(tester, repo: repo, clock: clock, shell: shell);
      await jump(tester, const Duration(seconds: 1));
      shell.idle = const Duration(hours: 2);
      await jump(tester, const Duration(hours: 2));
      expect(repo.schedulerState.running, isFalse);
      expect(repo.schedulerState.stoppedByInactivity, isTrue);
      expect(shell.calls, isNot(contains(startsWith('stopped:'))));

      shell.idle = Duration.zero;
      await jump(tester, const Duration(hours: 1));
      await jump(tester, const Duration(seconds: 1));
      const text = 'El contador se detuvo por inactividad';
      expect(shell.calls.where((c) => c == 'stopped:$text'), hasLength(1));
      expect(find.text(text), findsOneWidget);
      expect(shell.calls, isNot(contains('breakStarted:Pausa activa')));
      expect(repo.events, isEmpty);

      await tester.tap(find.text('Iniciar'));
      await jump(tester, const Duration(seconds: 1));
      expect(repo.schedulerState.running, isTrue);
      expect(repo.schedulerState.stoppedByInactivity, isFalse);
      await unmount(tester);
    });

    testWidgets('waking the computer does not start a break', (tester) async {
      await pumpApp(tester, repo: repo, clock: clock, shell: shell);
      await jump(tester, const Duration(seconds: 1));
      await jump(tester, const Duration(hours: 8));
      await jump(tester, const Duration(seconds: 1));
      expect(repo.schedulerState.stoppedByInactivity, isTrue);
      expect(shell.calls, contains(startsWith('stopped:')));
      expect(shell.calls, isNot(contains('breakStarted:Pausa activa')));
      await unmount(tester);
    });

    testWidgets('a video or a meeting is use, also when breaks do not wait', (
      tester,
    ) async {
      repo.waitWhileBusy = false;
      shell.busy = true;
      await pumpApp(tester, repo: repo, clock: clock, shell: shell);
      for (var i = 1; i <= 5; i++) {
        shell.idle = Duration(minutes: 30 * i);
        // No break in between: this test is about the countdown.
        repo.schedulerState = SchedulerState(lastActiveBreakAt: clock.now);
        await jump(tester, const Duration(minutes: 30));
      }
      expect(repo.schedulerState.running, isTrue);
      await unmount(tester);
    });

    testWidgets('a timer the user stopped says only that', (tester) async {
      await pumpApp(tester, repo: repo, clock: clock, shell: shell);
      shell.actions!.stop();
      shell.idle = const Duration(hours: 3);
      await jump(tester, const Duration(hours: 3));
      shell.idle = Duration.zero;
      await jump(tester, const Duration(seconds: 1));
      expect(find.text('Contador detenido'), findsOneWidget);
      expect(shell.calls, isNot(contains(startsWith('stopped:'))));
      await unmount(tester);
    });
  });

  testWidgets('a short time away changes nothing', (tester) async {
    await pumpApp(tester, repo: repo, clock: clock, shell: shell);
    final before = repo.schedulerState;
    shell.idle = const Duration(minutes: 3);
    await advance(tester, clock, const Duration(seconds: 1));
    shell.idle = Duration.zero;
    await advance(tester, clock, const Duration(seconds: 1));
    expect(repo.events, isEmpty);
    expect(repo.schedulerState.lastActiveBreakAt, before.lastActiveBreakAt);
    await unmount(tester);
  });

  testWidgets(
    'tray actions pause, resume, stop, start, open and start a break',
    (tester) async {
      await pumpApp(tester, repo: repo, clock: clock, shell: shell);
      await tester.pump();

      shell.actions!.pause(const Duration(minutes: 30));
      await advance(tester, clock, const Duration(seconds: 1));
      expect(shell.status, TimerStatus.paused);
      expect(shell.tooltip, 'Off Screen · Pausado hasta las 9:00');

      shell.actions!.resume();
      await advance(tester, clock, const Duration(seconds: 1));
      expect(shell.status, TimerStatus.running);

      shell.actions!.stop();
      await advance(tester, clock, const Duration(seconds: 1));
      expect(repo.schedulerState.running, isFalse);
      expect(shell.status, TimerStatus.stopped);
      expect(shell.tooltip, 'Off Screen · Contador detenido');

      shell.actions!.start();
      await advance(tester, clock, const Duration(seconds: 1));
      expect(shell.status, TimerStatus.running);
      expect(shell.tooltip, 'Off Screen · próxima pausa activa en 60 min');

      shell.actions!.openWindow();
      expect(shell.calls, contains('showWindow'));

      shell.actions!.startBreakNow();
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(find.text('Saltar'), findsOneWidget);
      await tester.tap(find.text('Saltar'));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(repo.events.single.outcome, BreakOutcome.skipped);
      await unmount(tester);
    },
  );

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
    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.tap(find.text('Este dispositivo'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    await tester.scrollUntilVisible(find.text('Iniciar con Windows'), 200);
    await tester.tap(find.text('Iniciar con Windows'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(repo.startWithSystem, isFalse);
    expect(shell.startWithSystem, isFalse);
    await unmount(tester);
  });

  testWidgets('Windows opens its settings when it refuses to start the app', (
    tester,
  ) async {
    final opened = <Uri>[];
    repo.startWithSystem = false;
    shell.startRefused = true;
    await pumpApp(
      tester,
      repo: repo,
      clock: clock,
      shell: shell,
      openLink: (page) async {
        opened.add(page);
        return true;
      },
    );
    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    await tester.tap(find.text('Este dispositivo'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    await tester.scrollUntilVisible(find.text('Iniciar con Windows'), 200);
    await tester.tap(find.text('Iniciar con Windows'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(opened, [Uri.parse('ms-settings:startupapps')]);
    await unmount(tester);
  });

  testWidgets('the switch is hidden without desktop integration', (
    tester,
  ) async {
    await pumpApp(tester, repo: repo, clock: clock);
    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Iniciar con Windows'), findsNothing);
    await unmount(tester);
  });
}
