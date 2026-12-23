/// Accent colors the user can pick. The UI maps each one to a Material 3
/// seed color, which keeps text and backgrounds at accessible contrast.
/// [system] takes the device's color: the wallpaper on Android 12+, the
/// accent color on Windows.
enum AccentColor {
  system,
  teal,
  blue,
  indigo,
  purple,
  pink,
  red,
  orange,
  amber,
  green,
}

/// Light or dark: following the device, or always one of them.
enum ThemeChoice { system, light, dark }

/// How the break countdown is drawn.
enum TimerStyle {
  /// Progress ring with the time inside (default).
  classic,

  /// Old digital clock: 7-segment digits on an LCD panel.
  retro,

  /// Kitchen-timer dial whose colored wedge shrinks as time runs out.
  analog,

  /// Huge thin digits with a slim progress bar.
  minimal,
}

/// Language of the app: the device's, or always one of them (ISO 639-1 codes).
enum AppLanguage { system, es, en, pt, fr, de, it }

/// Look of the app on this device: light or dark, the accent color, the timer
/// style and the language.
final class Appearance {
  const Appearance({
    this.theme = ThemeChoice.system,
    this.accent = AccentColor.teal,
    this.timerStyle = TimerStyle.classic,
    this.language = AppLanguage.system,
  });

  final ThemeChoice theme;
  final AccentColor accent;
  final TimerStyle timerStyle;
  final AppLanguage language;

  Appearance copyWith({
    ThemeChoice? theme,
    AccentColor? accent,
    TimerStyle? timerStyle,
    AppLanguage? language,
  }) => Appearance(
    theme: theme ?? this.theme,
    accent: accent ?? this.accent,
    timerStyle: timerStyle ?? this.timerStyle,
    language: language ?? this.language,
  );

  @override
  bool operator ==(Object other) =>
      other is Appearance &&
      other.theme == theme &&
      other.accent == accent &&
      other.timerStyle == timerStyle &&
      other.language == language;

  @override
  int get hashCode => Object.hash(theme, accent, timerStyle, language);

  @override
  String toString() =>
      'Appearance(theme: $theme, accent: $accent, '
      'timerStyle: $timerStyle, language: $language)';
}
