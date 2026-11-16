import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M69 stays isolated from Dula and Local Dula production logic', () {
    final gate = File(
      'lib/features/suroy/domain/suroy_free_mode_gate.dart',
    ).readAsStringSync();
    final entry = File(
      'lib/features/suroy/presentation/suroy_free_mode_entry.dart',
    ).readAsStringSync();

    for (final source in <String>[gate, entry]) {
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('network'), isFalse);
      expect(source.contains('consumedCoinIds'), isFalse);
    }
  });
}
