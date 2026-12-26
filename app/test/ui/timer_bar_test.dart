import 'package:descansovisual/core/core.dart';
import 'package:descansovisual/ui/timer_bar.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late FakeBreakRepository repo;
  late TestClock clock;

  setUp(() {
    repo = FakeBreakRepository();
    clock = TestClock(DateTime(2026, 12, 7, 8, 30));
    repo.schedulerState = SchedulerState(
      lastActiveBreakAt: DateTime(2026, 12, 7, 8),
    );
  });

  TimerBar bar(WidgetTester tester) => tester.widget(find.byType(TimerBar));

  testWidgets('the bar fills with the countdown and says the state', (
    tester,
  ) async {
    await pumpApp(tester, repo: repo, clock: clock);
    expect(bar(tester).state, TimerBarState.running);
    expect(bar(tester).progress, closeTo(0.5, 0.001));
    expect(bar(tester).label, 'En marcha');
    expect(
      tester.getSemantics(find.bySemanticsLabel('En marcha')),
      isSemantics(label: 'En marcha', value: '50 %'),
    );
    await unmount(tester);
  });

  for (final duration in [const Duration(minutes: 30), null]) {
    testWidgets('paused (${duration ?? 'no end'}), the bar stays put', (
      tester,
    ) async {
      repo.schedulerState = const BreakScheduler(BreakSettings())
          .pause(repo.schedulerState, clock.now, duration: duration);
      await pumpApp(tester, repo: repo, clock: clock);
      expect(bar(tester).state, TimerBarState.paused);
      expect(bar(tester).progress, closeTo(0.5, 0.001));
      await advance(tester, clock, const Duration(minutes: 10));
      expect(bar(tester).state, TimerBarState.paused);
      expect(bar(tester).progress, closeTo(0.5, 0.001));
      await unmount(tester);
    });
  }

  testWidgets('stopped, the bar is empty', (tester) async {
    repo.schedulerState = const SchedulerState(running: false);
    await pumpApp(tester, repo: repo, clock: clock);
    expect(bar(tester).state, TimerBarState.stopped);
    expect(bar(tester).progress, 0);
    expect(bar(tester).label, 'Detenido');
    await unmount(tester);
  });

  testWidgets('the light rests between passes', (tester) async {
    await pumpApp(tester, repo: repo, clock: clock);
    await tester.pumpAndSettle();
    clock.now = DateTime(2026, 12, 7, 8, 30, 3);
    await tester.pump(const Duration(seconds: 1));
    clock.now = DateTime(2026, 12, 7, 8, 30, 4);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(const Duration(milliseconds: 100));
    await unmount(tester);
  });
}
