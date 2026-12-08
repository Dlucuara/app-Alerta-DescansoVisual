import 'package:descansovisual/core/core.dart';
import 'package:descansovisual/ui/break_timer.dart';
import 'package:descansovisual/ui/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpTimer(
    WidgetTester tester,
    TimerStyle style, {
    required Size box,
    Duration remaining = const Duration(minutes: 4, seconds: 7),
  }) => tester.pumpWidget(
    MaterialApp(
      theme: buildTheme(AccentColor.teal, Brightness.dark),
      home: Center(
        child: SizedBox.fromSize(
          size: box,
          child: BreakTimer(style: style, remaining: remaining, progress: 0.4),
        ),
      ),
    ),
  );

  for (final style in TimerStyle.values) {
    testWidgets('$style draws the time, big and in a small preview', (
      tester,
    ) async {
      await pumpTimer(tester, style, box: const Size(340, 300));
      final time = style == TimerStyle.retro ? '04:07' : '4:07';
      expect(find.text(time), findsOneWidget);
      expect(tester.takeException(), isNull);

      await pumpTimer(tester, style, box: const Size(100, 76));
      expect(find.text(time), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('retro shows hours when the break is that long', (tester) async {
    await pumpTimer(
      tester,
      TimerStyle.retro,
      box: const Size(340, 300),
      remaining: const Duration(hours: 1, minutes: 2, seconds: 3),
    );
    expect(find.text('1:02:03'), findsOneWidget);
    expect(find.text('8:88:88'), findsOneWidget);
  });
}
