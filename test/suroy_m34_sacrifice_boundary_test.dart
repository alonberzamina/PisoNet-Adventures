import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M34 combat runtime introduces no Tribute or Coin consumption', () {
    final files = Directory(
      'lib/features/suroy/pve',
    ).listSync(recursive: true).whereType<File>();

    for (final file in files) {
      final source = file.readAsStringSync();
      expect(source.contains('consumeCoin('), isFalse);
      expect(source.contains('consumedCoinIds'), isFalse);
      expect(source.contains('returnedToCore'), isFalse);
      expect(source.toLowerCase().contains('tribute'), isFalse);
    }
  });
}
