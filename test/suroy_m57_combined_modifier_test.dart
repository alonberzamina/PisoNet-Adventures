import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_gaba_modifier_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';

void main() {
  test('M57 Frenzied and Corrupting combine additively and explicitly', () {
    const e = SuroyPveEnemy(
      runtimeId: 'e',
      waveId: 'w',
      being: SuroyGabaBeingKind.aswang,
      modifiers: <SuroyGabaModifier>{
        SuroyGabaModifier.frenzied,
        SuroyGabaModifier.corrupting,
      },
      hex: 10,
      maxHp: 50,
      hp: 50,
    );

    expect(const SuroyGabaModifierRuntime().attackDamagePercent(e), 140);
  });
}
