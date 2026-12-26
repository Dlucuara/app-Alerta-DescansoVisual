import 'dart:math';

import 'package:descansovisual/core/core.dart';
import 'package:descansovisual/ui/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  // WCAG AA for normal text.
  const minimum = 4.5;

  for (final accent in AccentColor.values) {
    test("${accent.name} is readable on Home's land", () {
      final c = groundScheme(buildTheme(accent, Brightness.dark).colorScheme);
      for (final bg in [groundTop, ground, c.surfaceContainerHigh]) {
        expect(contrast(bg, c.onSurface), greaterThanOrEqualTo(minimum));
        expect(contrast(bg, c.onSurfaceVariant), greaterThanOrEqualTo(minimum));
        expect(contrast(bg, c.primary), greaterThanOrEqualTo(3.0));
      }
    });
    for (final brightness in Brightness.values) {
      test('${accent.name} ${brightness.name} has readable text', () {
        final c = buildTheme(accent, brightness).colorScheme;
        expect(contrast(c.primary, c.onPrimary), greaterThanOrEqualTo(minimum));
        expect(contrast(c.surface, c.onSurface), greaterThanOrEqualTo(minimum));
        expect(contrast(c.surface, c.primary), greaterThanOrEqualTo(3.0));
        expect(
          contrast(c.secondaryContainer, c.onSecondaryContainer),
          greaterThanOrEqualTo(minimum),
        );
      });
    }
  }
}
