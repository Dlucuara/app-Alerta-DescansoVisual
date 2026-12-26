// Draws the store images from the app's own screens, in every language, with
// sample data. Not part of the test suite. Run from app/ (on Windows, for its
// font):
//
//   flutter test tool/store_images_test.dart
//   py tool/store_images.py
//
// The first writes the images to store/images/; the second adds the icons and
// leaves every file as the stores ask for it (docs/en/store-listing.md).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:descansovisual/core/core.dart';
import 'package:descansovisual/l10n/app_localizations.dart';
import 'package:descansovisual/platform/break_alarms.dart';
import 'package:descansovisual/platform/desktop_shell.dart';
import 'package:descansovisual/ui/overlay_break.dart';
import 'package:descansovisual/ui/sky.dart';
import 'package:descansovisual/ui/theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/sync/fake_sync_backend.dart';
import '../test/ui/fakes.dart';

const taglines = {
  'en': 'Rest your eyes, on every screen',
  'es': 'Descansa la vista, en todas tus pantallas',
  'pt': 'Descanse os olhos, em todas as telas',
  'fr': 'Reposez vos yeux, sur tous vos écrans',
  'de': 'Ruh deine Augen aus, auf jedem Bildschirm',
  'it': 'Riposa gli occhi, su tutti gli schermi',
};

/// A Wednesday, with a break due in 22 minutes.
DateTime at(int hour, int minute) => DateTime(2026, 12, 9, hour, minute, 3);

/// Active breaks of last week and this one: most rested, some lost.
List<BreakEvent> sampleEvents() => [
  for (var day = -9; day <= 0; day++)
    if (at(9, 0).add(Duration(days: day)).weekday <= DateTime.friday)
      for (var hour = 9; hour <= (day == 0 ? 15 : 18); hour++)
        if (hour != 13)
          BreakEvent(
            kind: BreakKind.active,
            outcome: switch ((day.abs() * 7 + hour * 3) % 11) {
              0 => BreakOutcome.skipped,
              4 when day < -2 => BreakOutcome.skipped,
              7 => BreakOutcome.away,
              _ => BreakOutcome.completed,
            },
            at: DateTime(2026, 12, 9 + day, hour, 5 + hour % 4),
          ),
];

Future<void> loadFonts() async {
  final flutter = File(Platform.resolvedExecutable).parent.path;
  final root = flutter.substring(
    0,
    flutter.indexOf(RegExp(r'[\\/]cache[\\/]')),
  );
  final material = '$root/cache/artifacts/material_fonts';
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(
        File(f).readAsBytes().then((b) => ByteData.sublistView(b)),
      );
    }
    await loader.load();
  }

  await load('Roboto', [
    for (final w in ['Regular', 'Medium', 'Bold']) '$material/Roboto-$w.ttf',
  ]);
  await load('MaterialIcons', ['$material/MaterialIcons-Regular.otf']);
  await load('Segoe UI', [
    for (final w in ['segoeui', 'seguisb', 'segoeuib'])
      'C:/Windows/Fonts/$w.ttf',
  ]);
}

Future<void> save(WidgetTester tester, String path) async {
  final view = tester.binding.renderViews.first;
  // ignore: invalid_use_of_protected_member
  final layer = view.debugLayer! as OffsetLayer;
  await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & tester.view.physicalSize);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('../store/images/$path.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(png!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  setUpAll(loadFonts);

  /// The app with sample data on a phone (1080 x 1920) or a PC (1920 x 1080).
  Future<void> open(
    WidgetTester tester,
    String lang, {
    required bool pc,
    required DateTime now,
    Duration? breakFor,
  }) async {
    final repo = FakeBreakRepository()
      ..events.addAll(sampleEvents())
      ..schedulerState = SchedulerState(
        lastActiveBreakAt: now.subtract(const Duration(minutes: 38)),
        ongoingBreak: breakFor == null
            ? null
            : (
                kind: BreakKind.active,
                startedAt: now,
                duration: const Duration(minutes: 5),
              ),
      );
    final clock = TestClock(now);
    await pumpApp(
      tester,
      repo: repo,
      clock: clock,
      locale: Locale(lang),
      sync: FakeSyncBackend(FakeSyncServer()),
      shell: pc ? FakeDesktopShell() : const NoopDesktopShell(),
      alarms: pc ? const NoopBreakAlarms() : FakeBreakAlarms(),
    );
    tester.view.physicalSize = pc
        ? const Size(1920, 1080)
        : const Size(1080, 1920);
    tester.view.devicePixelRatio = pc ? 1.5 : 2.7;
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    if (breakFor == null) return;
    clock.now = now.add(breakFor);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  for (final lang in taglines.keys) {
    final l10n = lookupAppLocalizations(Locale(lang));

    for (final pc in [false, true]) {
      final device = pc ? 'pc' : 'phone';
      testWidgets('$lang $device', (tester) async {
        debugDefaultTargetPlatformOverride = pc
            ? TargetPlatform.windows
            : TargetPlatform.android;
        Future<void> shot(String name) => save(tester, '$lang/$device-$name');

        await open(tester, lang, pc: pc, now: at(pc ? 17 : 14, 43));
        await shot('1-home');
        await tester.tap(find.text(l10n.navHistory).last);
        await settle(tester);
        await tester.tap(find.text(l10n.historyWeek));
        await settle(tester);
        await shot('3-week');
        await unmount(tester);

        if (pc) {
          await open(
            tester,
            lang,
            pc: true,
            now: at(11, 5),
            breakFor: const Duration(seconds: 100),
          );
          await shot('2-break');
          await unmount(tester);
        }

        await open(tester, lang, pc: pc, now: at(14, 43));
        await tester.tap(find.byTooltip(l10n.navSettings));
        await settle(tester);
        await shot('4-settings');
        await unmount(tester);
        debugDefaultTargetPlatformOverride = null;
      });
    }

    testWidgets('$lang break over other apps', (tester) async {
      // Android's side of the overlay: vibration and what was shown.
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('descansovisual/overlay'),
        (_) async => null,
      );
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 2.7;
      addTearDown(tester.view.reset);
      for (final (name, passed, blink) in const [
        ('2-break', Duration(seconds: 100), false),
        ('5-blink', Duration(milliseconds: 5350), true),
      ]) {
        final start = at(11, 5);
        var now = start;
        await tester.pumpWidget(
          OverlayBreakApp(
            key: UniqueKey(),
            now: () => now,
            args: OverlayBreakArgs(
              kind: BreakKind.active,
              endsAt: start.add(const Duration(minutes: 5)),
              duration: const Duration(minutes: 5),
              timerStyle: TimerStyle.classic,
              accent: AccentColor.teal,
              language: AppLanguage.values.byName(lang),
              guidedBlink: blink,
            ),
          ),
        );
        now = start.add(passed);
        await tester.pump();
        await tester.pump(passed);
        await save(tester, '$lang/phone-$name');
      }
      await tester.pumpWidget(const SizedBox());
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('$lang feature graphic', (tester) async {
      tester.view.physicalSize = const Size(1024, 500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_FeatureGraphic(taglines[lang]!));
      await save(tester, '$lang/feature-graphic');
    });
  }
}

/// Google Play's banner: Home's dusk, with the name.
class _FeatureGraphic extends StatelessWidget {
  const _FeatureGraphic(this.tagline);

  final String tagline;

  @override
  Widget build(BuildContext context) {
    final sky = skyAt(at(18, 30));
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 58,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [sky.top, sky.middle],
                ),
              ),
              padding: const EdgeInsets.only(left: 72, top: 72),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Off Screen',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 104,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -2,
                      color: skyText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    tagline,
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 38,
                      color: skyText,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 34,
            child: CustomPaint(painter: SunPainter(sky: sky, progress: 0.8)),
          ),
          const Expanded(flex: 8, child: ColoredBox(color: groundTop)),
        ],
      ),
    );
  }
}
