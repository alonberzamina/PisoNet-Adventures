import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M34 PvE combat runtime remains independent from Dula controllers', () {
    final files = Directory(
      'lib/features/suroy/pve',
    ).listSync(recursive: true).whereType<File>();

    for (final file in files) {
      final source = file.readAsStringSync();
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('local_dula'), isFalse);
      expect(source.contains('DulaAi'), isFalse);
    }
  });
}
