import 'package:descansovisual/l10n/app_localizations.dart';
import 'package:descansovisual/ui/format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('time left reads in hours and minutes, seconds only at the end', () {
    final l10n = lookupAppLocalizations(const Locale('es'));
    String f(Duration d) => formatTimeLeft(l10n, d);
    expect(f(const Duration(minutes: 19, seconds: 46)), '19 min');
    expect(f(const Duration(hours: 1)), '1 h');
    expect(f(const Duration(hours: 1, minutes: 5, seconds: 59)), '1 h 5 min');
    expect(f(const Duration(seconds: 45)), '45 s');
    expect(f(const Duration(seconds: -3)), '0 s');
  });
}
