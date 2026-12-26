import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';

/// Seed color for each accent. Material 3 derives the whole palette from it
/// with accessible contrast, in light and dark mode. [AccentColor.system]
/// uses [system], the device's color, or teal where the device has none.
Color accentSeed(AccentColor accent, {Color? system}) => switch (accent) {
  AccentColor.system => system ?? Colors.teal,
  AccentColor.teal => Colors.teal,
  AccentColor.blue => Colors.blue,
  AccentColor.indigo => Colors.indigo,
  AccentColor.purple => Colors.deepPurple,
  AccentColor.pink => Colors.pink,
  AccentColor.red => Colors.red,
  AccentColor.orange => Colors.deepOrange,
  AccentColor.amber => Colors.amber,
  AccentColor.green => Colors.green,
};

/// The locale of a chosen language, or `null` to follow the device.
Locale? localeOf(AppLanguage language) =>
    language == AppLanguage.system ? null : Locale(language.name);

/// Each language in its own words, so its speakers find it in any language.
String languageName(AppLocalizations l10n, AppLanguage language) =>
    switch (language) {
      AppLanguage.system => l10n.languageSystem,
      AppLanguage.es => 'Español',
      AppLanguage.en => 'English',
      AppLanguage.pt => 'Português',
      AppLanguage.fr => 'Français',
      AppLanguage.de => 'Deutsch',
      AppLanguage.it => 'Italiano',
    };

String accentName(AppLocalizations l10n, AccentColor accent) =>
    switch (accent) {
      AccentColor.system => l10n.colorSystem,
      AccentColor.teal => l10n.colorTeal,
      AccentColor.blue => l10n.colorBlue,
      AccentColor.indigo => l10n.colorIndigo,
      AccentColor.purple => l10n.colorPurple,
      AccentColor.pink => l10n.colorPink,
      AccentColor.red => l10n.colorRed,
      AccentColor.orange => l10n.colorOrange,
      AccentColor.amber => l10n.colorYellow,
      AccentColor.green => l10n.colorGreen,
    };

ThemeData buildTheme(
  AccentColor accent,
  Brightness brightness, {
  Color? system,
}) => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: accentSeed(accent, system: system),
    brightness: brightness,
  ),
);

/// Navy of the land below Home's sky: at the horizon, and from the end of
/// the actions down, under the navigation bar.
const groundTop = Color(0xFF22365A);
const ground = Color(0xFF152848);

/// Theme for that land and the navigation bar on it: always dark, with
/// navy surfaces and the accent of the rest of the app.
ThemeData groundTheme(BuildContext context) {
  final theme = Theme.of(context);
  final dark = theme.brightness == Brightness.dark
      ? theme
      : ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: theme.colorScheme.primary,
            brightness: Brightness.dark,
          ),
        );
  return dark.copyWith(colorScheme: groundScheme(dark.colorScheme));
}

/// The dark scheme [dark] with the surfaces of the land.
ColorScheme groundScheme(ColorScheme dark) => dark.copyWith(
  surface: ground,
  surfaceContainer: ground,
  surfaceContainerHigh: const Color(0xFF263B60),
  surfaceContainerHighest: const Color(0xFF324870),
  onSurface: const Color(0xFFF3F5FA),
  onSurfaceVariant: const Color(0xFFC5CEDF),
  outline: const Color(0xFF7588A8),
  outlineVariant: const Color(0xFF3D5175),
);
