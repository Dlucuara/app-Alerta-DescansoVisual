/// Accent colors the user can pick. The UI maps each one to a Material 3
/// seed color, which keeps text and backgrounds at accessible contrast.
enum AccentColor { teal, blue, indigo, purple, pink, red, orange, amber, green }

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
    this.darkMode = false,
    this.accent = AccentColor.teal,
    this.timerStyle = TimerStyle.classic,
  });

  final bool darkMode;
  final AccentColor accent;
  final TimerStyle timerStyle;

  Appearance copyWith({
    bool? darkMode,
    AccentColor? accent,
    TimerStyle? timerStyle,
  }) => Appearance(
    darkMode: darkMode ?? this.darkMode,
    accent: accent ?? this.accent,
    timerStyle: timerStyle ?? this.timerStyle,
  );

  @override
  bool operator ==(Object other) =>
      other is Appearance &&
      other.darkMode == darkMode &&
      other.accent == accent &&
      other.timerStyle == timerStyle;

  @override
  int get hashCode => Object.hash(darkMode, accent, timerStyle);

  @override
  String toString() =>
      'Appearance(darkMode: $darkMode, accent: $accent, '
      'timerStyle: $timerStyle)';
}
