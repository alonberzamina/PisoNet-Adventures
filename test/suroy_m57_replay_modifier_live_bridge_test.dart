import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M57 enemy turn and combat runtime both call live modifier runtime', () {
    final enemyTurn = File(
      'lib/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart',
    ).readAsStringSync();
    final combat = File(
      'lib/features/suroy/pve/domain/suroy_pve_combat_runtime.dart',
    ).readAsStringSync();

    expect(enemyTurn, contains('SuroyGabaModifierRuntime'));
    expect(enemyTurn, contains('attackDamagePercent'));
    expect(enemyTurn, contains('prefersLowestHp'));
    expect(enemyTurn, contains('maxMoveSteps'));
    expect(enemyTurn, contains('echoesAttack'));
    expect(combat, contains('playerAttackAllowed'));
  });
}
