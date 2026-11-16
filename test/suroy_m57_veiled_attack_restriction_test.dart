import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';

void main() {
  test('M57 Veiled GABA must be attacked from adjacent range', () {
    const e = SuroyPveEnemy(
      runtimeId: 'e',
      waveId: 'w',
      being: SuroyGabaBeingKind.duwende,
      modifiers: <SuroyGabaModifier>{SuroyGabaModifier.veiled},
      hex: 10,
      maxHp: 30,
      hp: 30,
    );
    const rules = SuroyPveCombatRules();

    expect(
      rules.canPlayerAttack(playerHex: 17, enemy: e, range: 2),
      isFalse,
    );
    expect(
      rules.canPlayerAttack(playerHex: 11, enemy: e, range: 2),
      isTrue,
    );
  });
}
