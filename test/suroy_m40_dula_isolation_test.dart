import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M40 targeting and GABA AI remain isolated inside Suroy', () {
    final enemyTurn = File(
      'lib/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart',
    ).readAsStringSync();
    final map = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    for (final source in <String>[enemyTurn, map]) {
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('dula_ai'), isFalse);
      expect(source.contains('consumedCoinIds'), isFalse);
    }
  });
}
