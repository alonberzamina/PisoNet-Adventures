import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M54 remains Suroy-owned and does not import Dula combat architecture', () {
    final contract = File(
      'lib/features/suroy/pve/domain/suroy_tiyanak_skill_contract.dart',
    ).readAsStringSync();
    final runtime = File(
      'lib/features/suroy/pve/domain/suroy_special_skill.dart',
    ).readAsStringSync();

    for (final source in <String>[contract, runtime]) {
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('dula_ai'), isFalse);
      expect(source.contains('Player Heart'), isFalse);
      expect(source.contains('consumedCoinIds'), isFalse);
      expect(source.toLowerCase().contains('tribute'), isFalse);
    }
  });
}
