import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M28 objective engine remains isolated from Dula and Local Dula', () {
    final files = Directory(
      'lib/features/suroy/objectives/domain',
    ).listSync().whereType<File>();

    for (final file in files) {
      final source = file.readAsStringSync();
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('local_dula'), isFalse);
      expect(source.contains('DulaAi'), isFalse);
      expect(source.contains('../dula/'), isFalse);
    }
  });
}
