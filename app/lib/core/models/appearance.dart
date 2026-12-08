/// Accent colors the user can pick. The UI maps each one to a Material 3
/// seed color, which keeps text and backgrounds at accessible contrast.
enum AccentColor { teal, blue, indigo, purple, pink, red, orange, amber, green }

/// Look of the app: light or dark, and the accent color.
final class Appearance {
  const Appearance({this.darkMode = false, this.accent = AccentColor.teal});

  final bool darkMode;
  final AccentColor accent;

  Appearance copyWith({bool? darkMode, AccentColor? accent}) => Appearance(
    darkMode: darkMode ?? this.darkMode,
    accent: accent ?? this.accent,
  );

  @override
  bool operator ==(Object other) =>
      other is Appearance &&
      other.darkMode == darkMode &&
      other.accent == accent;

  @override
  int get hashCode => Object.hash(darkMode, accent);

  @override
  String toString() => 'Appearance(darkMode: $darkMode, accent: $accent)';
}
