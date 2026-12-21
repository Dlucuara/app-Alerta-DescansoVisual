import 'package:descansovisual/core/core.dart';
import 'package:descansovisual/ui/overlay_break.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2026, 12, 8, 9);

  test('parses the arguments Android passes', () {
    final args = OverlayBreakArgs.parse([
      'micro',
      '${start.millisecondsSinceEpoch}',
      '20000',
      'retro',
      'blue',
    ]);
    expect(args.kind, BreakKind.micro);
    expect(args.endsAt, start);
    expect(args.duration, const Duration(seconds: 20));
    expect(args.timerStyle, TimerStyle.retro);
    expect(args.accent, AccentColor.blue);
  });

  test('rejects arguments the app never passes', () {
    final end = '${start.millisecondsSinceEpoch}';
    expect(
      OverlayBreakArgs.tryParse(['nap', end, '20000', 'retro', 'blue']),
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
      ]),
      isNull,
    );
    expect(OverlayBreakArgs.tryParse(['micro', end]), isNull);
    expect(
      OverlayBreakArgs.tryParse(['micro', end, '20000', 'retro', 'blue'])?.kind,
      BreakKind.micro,
    );
  });

  Future<({List<String> calls, void Function(Duration) tick})> pumpOverlay(
    WidgetTester tester,
  ) async {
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
      ),
    );
    await tester.pump();
    return (calls: calls, tick: (Duration d) => now = now.add(d));
  }

  testWidgets('the emergency exit needs a 3 s hold', (tester) async {
    final o = await pumpOverlay(tester);
    expect(find.text('Emergency exit'), findsOneWidget);
    final button = find.byIcon(Icons.lock_open);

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
