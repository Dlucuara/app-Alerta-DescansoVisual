import 'package:descansovisual/core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  late FakeBreakRepository repo;
  late TestClock clock;

  setUp(() {
    repo = FakeBreakRepository();
    clock = TestClock(DateTime(2026, 12, 7, 8, 30));
  });

  testWidgets('home shows the countdown to the next active break', (
    tester,
  ) async {
    // Opening the app at 8:30 with no break today counts from 8:30.
    await pumpApp(tester, repo: repo, clock: clock);
    expect(find.text('Próxima pausa activa'), findsOneWidget);
    expect(find.text('1 h'), findsOneWidget);
    expect(find.text('a las 9:30'), findsOneWidget);
    expect(repo.schedulerState.lastActiveBreakAt, clock.now);
    await unmount(tester);
  });

  testWidgets('a break after active hours shows that it is tomorrow', (
    tester,
  ) async {
    repo.settings = repo.settings.copyWith(
      activeHours: repo.settings.activeHours.copyWith(enabled: true),
    );
    clock.now = DateTime(2026, 12, 7, 21, 30);
    repo.schedulerState = SchedulerState(lastActiveBreakAt: clock.now);
    await pumpApp(tester, repo: repo, clock: clock);
    expect(find.text('mañana a las 9:00'), findsOneWidget);
    expect(find.text('11 h 30 min'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('texts switch to English', (tester) async {
    await pumpApp(tester, repo: repo, clock: clock, locale: const Locale('en'));
    expect(find.text('Next active break'), findsOneWidget);
    expect(find.byTooltip('Settings'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('the break opens when due and records a completed break', (
    tester,
  ) async {
    repo.schedulerState = SchedulerState(
      lastActiveBreakAt: DateTime(2026, 12, 7, 8),
    );
    clock.now = DateTime(2026, 12, 7, 8, 59, 58);
    await pumpApp(tester, repo: repo, clock: clock);

    await advance(tester, clock, const Duration(seconds: 3));
    expect(find.text('Pausa activa'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await advance(tester, clock, const Duration(minutes: 5));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(repo.events.single.outcome, BreakOutcome.completed);
    expect(repo.schedulerState.lastActiveBreakAt, isNotNull);
    expect(find.text('Próxima pausa activa'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('skip records a skipped break and back does not close it', (
    tester,
  ) async {
    await pumpApp(tester, repo: repo, clock: clock);
    await tester.tap(find.text('Empezar descanso ahora'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Saltar'), findsOneWidget);

    await tester.tap(find.text('Saltar'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(repo.events.single.outcome, BreakOutcome.skipped);
    expect(find.text('Saltar'), findsNothing);
    await unmount(tester);
  });

  testWidgets('snooze is disabled after two snoozes in a row', (tester) async {
    repo.schedulerState = const SchedulerState(consecutiveSnoozes: 2);
    await pumpApp(tester, repo: repo, clock: clock);
    await tester.tap(find.text('Empezar descanso ahora'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    final snooze = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Posponer 5 min'),
    );
    expect(snooze.onPressed, isNull);
    await unmount(tester);
  });

  testWidgets('a stopped timer waits for Start, then counts from zero', (
    tester,
  ) async {
    repo.schedulerState = const SchedulerState(running: false);
    await pumpApp(tester, repo: repo, clock: clock);
    expect(find.text('Contador detenido'), findsOneWidget);
    expect(find.text('Empezar descanso ahora'), findsNothing);
    expect(find.text('Pausar'), findsNothing);

    // Nothing fires while stopped.
    await advance(tester, clock, const Duration(seconds: 2));
    clock.now = DateTime(2026, 12, 7, 11);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Pausa activa'), findsNothing);

    await tester.tap(find.text('Iniciar'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(repo.schedulerState.running, isTrue);
    expect(find.text('1 h'), findsOneWidget);
    expect(find.text('a las 12:00'), findsOneWidget);
    // Stop sits in the Pause menu, below the pause lengths.
    await tester.tap(find.text('Pausar'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Detener'), findsOneWidget);

    await tester.tap(find.text('Detener'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(repo.schedulerState.running, isFalse);
    expect(find.text('Iniciar'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('pause 30 min, then resume early keeps the countdown', (
    tester,
  ) async {
    // Opened at 8:30: next break at 9:30. Wait 10 min, then pause.
    await pumpApp(tester, repo: repo, clock: clock);
    clock.now = DateTime(2026, 12, 7, 8, 40);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('50 min'), findsOneWidget);
    await tester.tap(find.text('Pausar'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Hasta reactivar'), findsNothing);
    await tester.tap(find.text('30 minutos'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('Pausado hasta las 9:10'), findsOneWidget);
    expect(find.text('Detener'), findsOneWidget);

    // Paused for 20 min; after resuming, still 50 min left.
    clock.now = DateTime(2026, 12, 7, 9);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Reanudar'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Próxima pausa activa'), findsOneWidget);
    expect(find.text('50 min'), findsOneWidget);
    expect(find.text('a las 9:50'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('dark mode and accent color are saved and applied', (
    tester,
  ) async {
    await pumpApp(tester, repo: repo, clock: clock);
    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.tap(find.text('Apariencia'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    // The theme follows the device until a choice is made.
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );
    await tester.tap(find.text('Oscuro'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(repo.appearance.theme, ThemeChoice.dark);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    await tester.scrollUntilVisible(find.byTooltip('Azul'), 200);
    await tester.tap(find.byTooltip('Azul'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(repo.appearance.accent, AccentColor.blue);
    expect(find.text('Color · Azul'), findsOneWidget);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(
      app.darkTheme!.colorScheme.primary,
      ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.dark,
      ).primary,
    );
    await unmount(tester);
  });

  testWidgets('the timer style is saved and used by the break screen', (
    tester,
  ) async {
    repo.schedulerState = SchedulerState(
      lastActiveBreakAt: DateTime(2026, 12, 7, 8),
    );
    clock.now = DateTime(2026, 12, 7, 8, 50);
    await pumpApp(tester, repo: repo, clock: clock);
    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.tap(find.text('Apariencia'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    await tester.scrollUntilVisible(find.text('Retro'), 200);
    await tester.tap(find.text('Retro'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(repo.appearance.timerStyle, TimerStyle.retro);

    clock.now = DateTime(2026, 12, 7, 8, 59, 58);
    await advance(tester, clock, const Duration(seconds: 3));
    expect(find.text('Pausa activa'), findsOneWidget);
    // Lit digits over the unlit "88:88", in the 7-segment font.
    expect(find.text('88:88'), findsOneWidget);
    final lit = find.byWidgetPredicate(
      (w) =>
          w is Text &&
          w.style?.fontFamily == 'DSEG7Classic' &&
          RegExp(r'^0[45]:[0-5][0-9]$').hasMatch(w.data ?? ''),
    );
    expect(lit, findsOneWidget);
    await tester.tap(find.text('Saltar'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await unmount(tester);
  });

  testWidgets('history lists the events of the day', (tester) async {
    repo.events.addAll([
      BreakEvent(
        kind: BreakKind.active,
        outcome: BreakOutcome.completed,
        at: DateTime(2026, 12, 7, 8, 5),
      ),
      BreakEvent(
        kind: BreakKind.micro,
        outcome: BreakOutcome.skipped,
        at: DateTime(2026, 12, 6, 20),
      ),
    ]);
    await pumpApp(tester, repo: repo, clock: clock);
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('8:05'), findsOneWidget);
    expect(find.text('1 hecho'), findsOneWidget);

    await tester.tap(find.byTooltip('Día anterior'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Descanso 20-20-20'), findsOneWidget);
    expect(find.text('1 saltado'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('history by week: numbers, comparison and a day', (tester) async {
    // Monday 7 December 2026 is in the current week of the test clock.
    final monday = DateTime(clock.now.year, clock.now.month, clock.now.day);
    BreakEvent at(int days, int hour, BreakOutcome o) => BreakEvent(
      kind: BreakKind.active,
      outcome: o,
      at: DateTime(monday.year, monday.month, monday.day + days, hour, 5),
    );
    repo.events.addAll([
      at(0, 7, BreakOutcome.completed),
      at(-7, 9, BreakOutcome.completed),
      at(-7, 10, BreakOutcome.skipped),
      at(-5, 11, BreakOutcome.completed),
    ]);
    await pumpApp(tester, repo: repo, clock: clock);
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.tap(find.text('Semana'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('Esta semana'), findsOneWidget);
    expect(find.text('100 %'), findsOneWidget);
    expect(
      find.text('Frente a los mismos días de la semana pasada: 50 puntos más'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Semana anterior'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('67 %'), findsOneWidget);
    expect(find.text('2 de 3 descansos'), findsOneWidget);
    expect(find.text('2 hechos · 1 saltado'), findsOneWidget);
    // The same weekday stays selected: Monday, with a skipped break.
    expect(find.text('Lunes 30: 1 de 2'), findsOneWidget);
    expect(find.text('Saltado a las 10:05'), findsOneWidget);

    await tester.tap(find.text('Mié'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Miércoles 2: 1 de 1'), findsOneWidget);
    expect(find.text('No perdiste ninguno.'), findsOneWidget);

    // The day view opens on the selected day.
    await tester.tap(find.text('Día'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('11:05'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('settings save the micro break toggle', (tester) async {
    await pumpApp(tester, repo: repo, clock: clock);
    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.tap(find.text('Descansos'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    await tester.tap(find.text('Micro descanso 20-20-20'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(repo.settings.microBreak.enabled, isTrue);
    // Turning it on counts from now: no break opens right away.
    expect(repo.schedulerState.lastMicroBreakAt, clock.now);
    expect(find.text('Saltar'), findsNothing);
    expect(find.text('Cada 60 min'), findsOneWidget);

    // Back on the list, the row sums it up; then the schedule page.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Cada 60 min, durante 5 min · 20-20-20'), findsOneWidget);
    expect(find.text('Todo el día'), findsOneWidget);
    await tester.tap(find.text('Horario'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('08:00'), findsOneWidget);

    // The schedule limit is off by default; turning it on saves it.
    expect(repo.settings.activeHours.enabled, isFalse);
    await tester.tap(find.text('Limitar a un horario'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(repo.settings.activeHours.enabled, isTrue);
    await unmount(tester);
  });
}
