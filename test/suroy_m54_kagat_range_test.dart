import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_special_skill.dart';

void main() {
  test('M54 Kagat rejects non-adjacent GABA target', () {
    const tiyanak = SuroyPlayerBeing(
      runtimeId: 'tiyanak',
      kind: SuroyPlayerBeingKind.tiyanak,
      hex: 10,
      maxHp: 39,
      hp: 39,
      attackDamage: 10,
      attackRange: 1,
    );
    const enemy = SuroyPveEnemy(
      runtimeId: 'gaba',
      waveId: 'w',
      being: SuroyGabaBeingKind.aswang,
      modifiers: <SuroyGabaModifier>{},
      hex: 17,
      maxHp: 50,
      hp: 50,
    );

    final result = const SuroyTiyanakSkillRuntime().useKagat(
      attacker: tiyanak,
      pveState: const SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{'gaba': enemy},
      ),
      targetId: 'gaba',
    );

    expect(result.applied, isFalse);
    expect(result.kind, SuroySpecialSkillResultKind.outOfRange);
    expect(result.pveState.enemies['gaba']!.hp, 50);
  });
}
