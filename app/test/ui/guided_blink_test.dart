import 'dart:typed_data';

import 'package:descansovisual/core/core.dart';
import 'package:descansovisual/platform/windows_tones.dart';
import 'package:descansovisual/ui/break_scene.dart';
import 'package:descansovisual/ui/guided_blink.dart';
import 'package:descansovisual/ui/overlay_break.dart';
import 'package:descansovisual/ui/sky.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  late FakeBreakRepository repo;
  late TestClock clock;
  late FakeDesktopShell shell;

  setUp(() {
    clock = TestClock(DateTime(2026, 12, 7, 9));
    repo = FakeBreakRepository()
      ..now = clock.call
      ..allowBlink = true
      ..schedulerState = SchedulerState(
        lastActiveBreakAt: DateTime(2026, 12, 7, 8, 30),
      );
    shell = FakeDesktopShell();
  });

  Future<void> startBreak(WidgetTester tester) async {
    await pumpApp(tester, repo: repo, clock: clock, shell: shell);
    shell.actions!.startBreakNow();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('guides the start of the break with sounds, then the rest', (
    tester,
  ) async {
    await startBreak(tester);
    expect(find.text('Parpadea'), findsOneWidget);
    expect(find.textContaining('Sigue el sonido'), findsOneWidget);
    expect(repo.blinksShown, [clock.now]);

    await advance(tester, clock, const Duration(seconds: 12));
    expect(find.text('1 de 15'), findsNothing);
    expect(find.text('2 de 15'), findsOneWidget);
    expect(shell.calls.where((c) => c.startsWith('blink:')).take(4), [
      'blink:close',
      'blink:squeeze',
      'blink:open',
      'blink:close',
    ]);

    await advance(tester, clock, const Duration(seconds: 85));
    expect(find.byType(GuidedBlink), findsNothing);
    expect(find.byType(BreakScene), findsOneWidget);
    expect(
      find.text('Listo. Ahora levántate y camina un poco.'),
      findsOneWidget,
    );
    expect(shell.calls.where((c) => c.startsWith('blink:')), hasLength(45));
    await unmount(tester);
  });

  testWidgets('skipping it keeps the break', (tester) async {
    await startBreak(tester);
    await tester.tap(find.text('Omitir parpadeo'));
    await tester.pump();
    expect(find.byType(BreakScene), findsOneWidget);
    expect(repo.events, isEmpty);
    await unmount(tester);
  });

  testWidgets('silent, off or already shown', (tester) async {
    repo.settings = const BreakSettings(blinkCues: false);
    await startBreak(tester);
    expect(find.textContaining('Sigue la luz'), findsOneWidget);
    await advance(tester, clock, const Duration(seconds: 10));
    expect(shell.calls.where((c) => c.startsWith('blink:')), isEmpty);
    await unmount(tester);

    repo
      ..settings = const BreakSettings(guidedBlink: false)
      ..blinksShown = [];
    await startBreak(tester);
    expect(find.byType(GuidedBlink), findsNothing);
    await unmount(tester);

    repo
      ..settings = const BreakSettings()
      ..blinksShown = [clock.now.subtract(const Duration(hours: 1))];
    await startBreak(tester);
    expect(find.byType(GuidedBlink), findsNothing);
    await unmount(tester);
  });

  testWidgets('the switches are in Settings > Breaks', (tester) async {
    await pumpApp(tester, repo: repo, clock: clock, shell: shell);
    await tester.tap(find.byTooltip('Ajustes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Descansos'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Parpadeo guiado'));
    await tester.pump();
    expect(repo.settings.guidedBlink, isFalse);
    await unmount(tester);
  });

  group('Android overlay', () {
    late List<MethodCall> calls;

    setUp(() {
      calls = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(OverlayBreakApp.channel, (call) async {
            calls.add(call);
            return null;
          });
    });

    Future<void> pumpOverlay(
      WidgetTester tester, {
      AppLanguage language = AppLanguage.es,
      String shown = '',
      Size size = const Size(360, 740),
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final end = clock.now.add(const Duration(minutes: 5));
      await tester.pumpWidget(
        OverlayBreakApp(
          key: UniqueKey(),
          now: clock.call,
          args: OverlayBreakArgs.parse([
            'active',
            '${end.millisecondsSinceEpoch}',
            '300000',
            'classic',
            'teal',
            language.name,
            'true',
            'true',
            shown,
          ]),
        ),
      );
      await tester.pump();
    }

    testWidgets('vibrates and remembers when it was shown', (tester) async {
      await pumpOverlay(tester);
      expect(find.textContaining('Sigue la vibración'), findsOneWidget);
      expect(calls.single.method, 'blinkShown');
      expect(calls.single.arguments, '${clock.now.millisecondsSinceEpoch}');
      await advance(tester, clock, const Duration(seconds: 6));
      expect(calls.last.method, 'blinkCue');
      expect(calls.last.arguments, 'close');
      expect(find.text('Mantén pulsado para salir'), findsOneWidget);
      await unmount(tester);

      await pumpOverlay(tester, shown: calls.first.arguments as String);
      expect(find.byType(GuidedBlink), findsNothing);
      await unmount(tester);
    });

    for (final language in AppLanguage.values.skip(1)) {
      testWidgets('fits in ${language.name}, upright and sideways', (
        tester,
      ) async {
        for (final size in const [Size(320, 560), Size(740, 360)]) {
          await pumpOverlay(tester, language: language, size: size);
          for (var i = 0; i < 6; i++) {
            await advance(tester, clock, const Duration(seconds: 2));
          }
          expect(tester.takeException(), isNull);
        }
        await unmount(tester);
      });
    }
  });

  test('text on the open sky and on the lids keeps its contrast', () {
    for (var open = 0.0; open <= 1; open += 0.1) {
      final sky = blinkSky(open);
      for (final color in [sky.top, sky.middle, LidsPainter.lid]) {
        final (a, b) = (skyText.computeLuminance(), color.computeLuminance());
        expect((a + 0.05) / (b + 0.05), greaterThan(4.5));
      }
    }
  });

  test('tones are valid WAV files', () {
    final wav = toneWav(440);
    final data = ByteData.sublistView(wav);
    expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
    expect(data.getUint32(4, Endian.little), wav.length - 8);
    expect(data.getUint32(40, Endian.little), wav.length - 44);
    // Starts and ends in silence, so it does not click.
    expect(data.getInt16(44, Endian.little), 0);
    expect(data.getInt16(wav.length - 2, Endian.little).abs(), lessThan(50));
  });
}
