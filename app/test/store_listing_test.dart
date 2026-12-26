import 'dart:io';

import 'package:descansovisual/core/core.dart';
import 'package:flutter_test/flutter_test.dart';

/// The store texts (docs/en/store-listing.md) within the limits of Google
/// Play and the Microsoft Store.
void main() {
  Map<String, String> read(String lang) {
    final text = File('../store/listing/$lang.md').readAsStringSync();
    return {
      for (final part
          in text
              .replaceAll('\r\n', '\n')
              .split(RegExp('^## ', multiLine: true))
              .skip(1))
        part.substring(0, part.indexOf('\n')): part
            .substring(part.indexOf('\n'))
            .trim(),
    };
  }

  List<String> items(String list) => [
    for (final line in list.split('\n')) line.substring(2),
  ];

  for (final language in AppLanguage.values) {
    if (language == AppLanguage.system) continue;
    test('store texts in ${language.name}', () {
      final t = read(language.name);
      // Google Play.
      expect(t['Title']!.length, inInclusiveRange(1, 30));
      expect(t['Short description']!.length, inInclusiveRange(1, 80));
      expect(t['Full description']!.length, inInclusiveRange(1, 4000));
      // Microsoft Store.
      final features = items(t['Features']!);
      expect(features, hasLength(8));
      expect(features.every((f) => f.length <= 200), isTrue);
      final terms = items(t['Keywords']!);
      expect(terms.length, lessThanOrEqualTo(7));
      expect(terms.every((s) => s.length <= 40), isTrue);
      expect(terms.join(' ').split(' ').length, lessThanOrEqualTo(21));
    });
  }
}
