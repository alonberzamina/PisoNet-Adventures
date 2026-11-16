import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_gaba_modifier_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';

SuroyPveEnemy enemy(Set<SuroyGabaModifier> modifiers) => SuroyPveEnemy(
      runtimeId: 'gaba',
      waveId: 'w',
      being: SuroyGabaBeingKind.aswang,
      modifiers: modifiers,
      hex: 10,
      maxHp: 50,
      hp: 50,
    );

void main() {
  test('M57 explicit modifier policies are deterministic', () {
    const runtime = SuroyGabaModifierRuntime();

    expect(runtime.attackDamagePercent(enemy({SuroyGabaModifier.frenzied})), 125);
    expect(runtime.attackDamagePercent(enemy({SuroyGabaModifier.corrupting})), 115);
    expect(runtime.prefersLowestHp(enemy({SuroyGabaModifier.malicious})), isTrue);
    expect(runtime.canMove(enemy({SuroyGabaModifier.anchored})), isFalse);
    expect(runtime.maxMoveSteps(enemy({SuroyGabaModifier.relentless})), 2);
    expect(runtime.echoesAttack(enemy({SuroyGabaModifier.echo})), isTrue);
  });
}
