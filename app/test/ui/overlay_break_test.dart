import 'dart:math';

import 'package:descansovisual/core/core.dart';
import 'package:descansovisual/ui/break_scene.dart';
import 'package:descansovisual/ui/break_screen.dart';
import 'package:descansovisual/ui/overlay_break.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Always answers [value].
class _FixedRandom implements Random {
  _FixedRandom(this.value);
  final int value;

  @override
  int nextInt(int max) => value;

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;
}

void main() {
  final start = DateTime(2026, 12, 8, 9);

  test('parses the arguments Android passes', () {
    final args = OverlayBreakArgs.parse([
      'micro',
      '${start.millisecondsSinceEpoch}',
      '20000',
      'retro',
      'blue',
      'fr',
    ]);
    expect(args.language, AppLanguage.fr);
    expect(args.kind, BreakKind.micro);
    expect(args.endsAt, start);
    expect(args.duration, const Duration(seconds: 20));
    expect(args.timerStyle, TimerStyle.retro);
    expect(args.accent, AccentColor.blue);
  });

  test('rejects arguments the app never passes', () {
    final end = '${start.millisecondsSinceEpoch}';
    expect(
      OverlayBreakArgs.tryParse([
        'nap',
        end,
        '20000',
        'retro',
        'blue',
        'system',
      ]),
      isNull,
    );
    // Past the range of DateTime.
    expect(
      OverlayBreakArgs.tryParse([
        'micro',
        '9000000000000000',
        '20000',
        'retro',
        'blue',
        'system',
      ]),
      isNull,
    );
    expect(OverlayBreakArgs.tryParse(['micro', end]), isNull);
    expect(
      OverlayBreakArgs.tryParse([
        'micro',
        end,
        '20000',
        'retro',
        'blue',
        'system',
      ])?.kind,
      BreakKind.micro,
    );
  });

  Future<({List<String> calls, void Function(Duration) tick})> pumpOverlay(
    WidgetTester tester, {
    int? tip,
  }) async {
    var now = start;
    final calls = <String>[];
    // A phone screen.
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      OverlayBreakApp(
        args: OverlayBreakArgs(
          kind: BreakKind.active,
          endsAt: start.add(const Duration(minutes: 5)),
          duration: const Duration(minutes: 5),
          timerStyle: TimerStyle.classic,
          accent: AccentColor.teal,
        ),
        now: () => now,
        onEmergencyExit: () => calls.add('exit'),
        onTimeUp: () => calls.add('timeUp'),
        random: tip == null ? null : _FixedRandom(tip),
      ),
    );
    await tester.pump();
    return (calls: calls, tick: (Duration d) => now = now.add(d));
  }

  testWidgets('the emergency exit needs a 3 s hold', (tester) async {
    final o = await pumpOverlay(tester);
    expect(
      find.bySemanticsLabel('Emergency exit. Hold for 3 seconds'),
      findsOneWidget,
    );
    final button = find.text('Hold to exit');

    // A short press does nothing.
    final short = await tester.startGesture(tester.getCenter(button));
    await tester.pump(); // The ring starts on this frame.
    await tester.pump(const Duration(seconds: 2));
    await short.up();
    await tester.pump(const Duration(seconds: 3));
    expect(o.calls, isEmpty);

    final hold = await tester.startGesture(tester.getCenter(button));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2900));
    expect(o.calls, isEmpty);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 100));
    expect(o.calls, ['exit']);
    await hold.up();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the sun has room and nothing needs scrolling', (tester) async {
    for (var tip = 0; tip < breakTipCount; tip++) {
      await pumpOverlay(tester, tip: tip);
      final sunrise = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is SunrisePainter,
      );
      expect(tester.getSize(sunrise).height, greaterThan(200));
      final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
      expect(scroll.position.maxScrollExtent, 0, reason: 'tip $tip');
      await tester.pumpWidget(const SizedBox());
    }
  });

  test('the sun shows from the start and is whole at the end', () {
    const zone = Size(390, 250);
    final first = SunrisePainter.sunIn(zone, 0);
    expect(first.top, lessThan(zone.height));
    expect(first.center.dy, greaterThan(zone.height));
    final last = SunrisePainter.sunIn(zone, 1);
    expect(last.bottom, lessThan(zone.height));
    expect(last.top, greaterThan(0));
  });

  testWidgets('tells Android once when the time is up', (tester) async {
    final o = await pumpOverlay(tester);
    expect(find.text('5:00'), findsOneWidget);
    o.tick(const Duration(minutes: 5));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(o.calls, ['timeUp']);
    expect(find.text('0:00'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
