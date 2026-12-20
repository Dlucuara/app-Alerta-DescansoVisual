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

/// Look of the app: light or dark, the accent color and the timer style.
final class Appearance {
  const Appearance({
    this.theme = ThemeChoice.system,
    this.accent = AccentColor.teal,
    this.timerStyle = TimerStyle.classic,
  });

  final ThemeChoice theme;
  final AccentColor accent;
  final TimerStyle timerStyle;

  Appearance copyWith({
    ThemeChoice? theme,
    AccentColor? accent,
    TimerStyle? timerStyle,
  }) => Appearance(
    theme: theme ?? this.theme,
    accent: accent ?? this.accent,
    timerStyle: timerStyle ?? this.timerStyle,
  );

  @override
  bool operator ==(Object other) =>
      other is Appearance &&
      other.theme == theme &&
      other.accent == accent &&
      other.timerStyle == timerStyle;

  @override
  int get hashCode => Object.hash(theme, accent, timerStyle);

  @override
  String toString() =>
      'Appearance(theme: $theme, accent: $accent, '
      'timerStyle: $timerStyle)';
}
