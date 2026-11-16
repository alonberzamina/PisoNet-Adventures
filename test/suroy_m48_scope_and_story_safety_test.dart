import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M48 remains Suroy-owned and does not alter sacrifice or Coin rules', () {
    final difficulty = File(
      'lib/features/suroy/pve/domain/suroy_encounter_difficulty.dart',
    ).readAsStringSync();
    final engine = File(
      'lib/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart',
    ).readAsStringSync();

    for (final source in <String>[difficulty, engine]) {
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('dula_ai'), isFalse);
      expect(source.contains('consumedCoinIds'), isFalse);
      expect(source.toLowerCase().contains('tribute'), isFalse);
    }
  });
}
