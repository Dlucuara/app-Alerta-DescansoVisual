import 'package:descansovisual/core/core.dart';
import 'package:descansovisual/l10n/app_localizations.dart';
import 'package:descansovisual/ui/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  late FakeBreakRepository repo;
  late TestClock clock;

  setUp(() {
    repo = FakeBreakRepository();
    clock = TestClock(DateTime(2026, 12, 7, 8, 30));
    repo.now = clock.call;
    repo.schedulerState = SchedulerState(
      lastActiveBreakAt: DateTime(2026, 12, 7, 8),
    );
  });

  Future<void> settle(WidgetTester tester) =>
      tester.pumpAndSettle(const Duration(milliseconds: 100));

  test('every language can be chosen, and English is the fallback', () {
    final chosen = [for (final l in AppLanguage.values) ?localeOf(l)];
    expect(chosen.toSet(), AppLocalizations.supportedLocales.toSet());
    expect(AppLocalizations.supportedLocales.first, const Locale('en'));
  });

  testWidgets('a device in another language gets English', (tester) async {
    await pumpApp(tester, repo: repo, clock: clock, locale: const Locale('ja'));
    expect(find.text('History'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('choosing a language changes the app and the tray menu', (
    tester,
  ) async {
    final shell = FakeDesktopShell();
    await pumpApp(tester, repo: repo, clock: clock, shell: shell);
    expect(shell.texts!.quit, 'Salir');
    await tester.tap(find.byTooltip('Ajustes'));
    await settle(tester);
    expect(find.text('Según el dispositivo'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Idioma'), 100);
    await tester.tap(find.text('Idioma'));
    await settle(tester);
    await tester.tap(find.text('Français'));
    await settle(tester);

    expect(repo.appearance.language, AppLanguage.fr);
    expect(find.text('Langue'), findsOneWidget);
    expect(shell.texts!.quit, 'Quitter');

    await tester.tap(find.text('Selon l’appareil'));
    await settle(tester);
    expect(find.text('Idioma'), findsOneWidget);
    expect(shell.texts!.quit, 'Salir');
    await unmount(tester);
  });

  // Longer words must not overflow; an overflow fails the test.
  for (final language in AppLanguage.values.skip(1)) {
    testWidgets('${language.name} fits on a narrow phone', (tester) async {
      final l10n = lookupAppLocalizations(localeOf(language)!);
      repo.appearance = Appearance(language: language);
      repo.events.add(
        BreakEvent(
          kind: BreakKind.active,
          outcome: BreakOutcome.skipped,
          at: DateTime(2026, 12, 7, 8),
        ),
      );
      final shell = FakeDesktopShell();
      await pumpApp(tester, repo: repo, clock: clock, shell: shell);
      tester.view.physicalSize = const Size(360, 740);
      await settle(tester);
      await tester.tap(find.text(l10n.navHistory));
      await settle(tester);
      await tester.tap(find.text(l10n.historyWeek));
      await settle(tester);
      expect(find.text(l10n.thisWeek), findsOneWidget);

      await tester.tap(find.byTooltip(l10n.navSettings));
      await settle(tester);
      for (final page in [
        l10n.settingsBreaks,
        l10n.settingsSchedule,
        l10n.settingsDevice,
        l10n.settingsAppearance,
        l10n.settingsLanguage,
      ]) {
        await tester.tap(find.text(page));
        await settle(tester);
        await tester.tap(find.byType(BackButton).last);
        await settle(tester);
      }
      shell.actions!.startBreakNow();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text(l10n.skip));
      await settle(tester);
      await unmount(tester);
    });
  }

  testWidgets('Settings opens the privacy policy in the app language', (
    tester,
  ) async {
    final opened = <Uri>[];
    var works = true;
    await pumpApp(
      tester,
      repo: repo,
      clock: clock,
      openLink: (page) async {
        opened.add(page);
        return works;
      },
    );
    await tester.tap(find.byTooltip('Ajustes'));
    await settle(tester);
    final tile = find.text('Política de privacidad');
    await tester.scrollUntilVisible(tile, 100);
    await tester.tap(tile);
    await settle(tester);
    expect(opened.single.path, endsWith('/privacy/'));
    expect(opened.single.fragment, 'es');
    expect(find.byType(SnackBar), findsNothing);

    // Without a browser the address is shown.
    works = false;
    await tester.tap(tile);
    await settle(tester);
    expect(find.text('${opened.last}'), findsOneWidget);
    await unmount(tester);
  });
}
