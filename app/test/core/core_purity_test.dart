import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// core/ must stay pure Dart (see CLAUDE.md).
void main() {
  test('lib/core does not import Flutter, Riverpod or platform packages', () {
    final forbidden = RegExp(
      r'''import\s+['"](package:(flutter|flutter_riverpod|riverpod|material_ui)|dart:ui)''',
    );
    final offenders = Directory('lib/core')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where((f) => forbidden.hasMatch(f.readAsStringSync()))
        .map((f) => f.path)
        .toList();
    expect(offenders, isEmpty);
  });
}
