import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M45 does not fake ranged suppression before GABA attack bands exist', () {
    final map = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final state = File(
      'lib/features/suroy/pve/domain/suroy_kapre_skill_state.dart',
    ).readAsStringSync();

    expect(state, contains('SuroyUsokAttackBand'));
    expect(state, contains('suppressesEnemyAttack'));
    expect(map, isNot(contains('suppressesEnemyAttack(')));
  });
}
