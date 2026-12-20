import 'dart:math';

import 'package:descansovisual/ui/break_scene.dart';
import 'package:descansovisual/ui/sky.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  test('text on the sky is readable at every hour (WCAG AA)', () {
    for (var m = 0; m < 24 * 60; m += 10) {
      final sky = skyAt(DateTime(2026, 12, 19, 0, m));
      for (final bg in [sky.top, sky.middle]) {
        expect(contrast(bg, skyText), greaterThanOrEqualTo(4.5), reason: '$m');
        expect(
          contrast(bg, skySubtext(sky)),
          greaterThanOrEqualTo(4.5),
          reason: '$m',
        );
      }
    }
  });

  test('the sky follows the time of day', () {
    final night = skyAt(DateTime(2026, 12, 19, 2));
    final noon = skyAt(DateTime(2026, 12, 19, 12));
    expect(night, isNot(noon));
    expect(night.glow, lessThan(noon.glow));
    // Midnight on both sides of the day matches.
    expect(
      skyAt(DateTime(2026, 12, 19, 23, 59, 59)),
      skyAt(DateTime(2026, 12, 19)),
    );
  });

  test('the break sky keeps text readable from dusk to dawn', () {
    for (var i = 0; i <= 20; i++) {
      final sky = breakSky(i / 20);
      for (final bg in [sky.top, sky.middle]) {
        expect(contrast(bg, skyText), greaterThanOrEqualTo(4.5), reason: '$i');
        expect(
          contrast(bg, skySubtext(sky)),
          greaterThanOrEqualTo(4.5),
          reason: '$i',
        );
      }
    }
  });
}
