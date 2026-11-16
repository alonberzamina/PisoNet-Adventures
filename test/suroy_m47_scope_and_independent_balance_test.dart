import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M47 attack-band identity is Suroy-owned and independent of Dula', () {
    final stats = File(
      'lib/features/suroy/pve/domain/suroy_pve_being_stats.dart',
    ).readAsStringSync();
    final engine = File(
      'lib/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart',
    ).readAsStringSync();

    expect(stats, contains('SuroyPveAttackBand'));
    expect(stats.contains('DulaMatchController'), isFalse);
    expect(stats.contains('AttackRange'), isFalse);
    expect(engine.contains('DulaMatchController'), isFalse);
    expect(engine.contains('LocalDula'), isFalse);
    expect(engine.contains('dula_ai'), isFalse);
  });
}
