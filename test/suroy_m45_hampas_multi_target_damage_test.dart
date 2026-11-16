import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M45/M77.33 Hampas deals 32 across frozen-Dula directional sweep', () {
    const kapre = SuroyPlayerBeing(
      runtimeId: 'kapre',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 3,
      maxHp: 80,
      hp: 80,
      attackDamage: 32,
      attackRange: 1,
    );

    const pve = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{
        'a': SuroyPveEnemy(
          runtimeId: 'a',
          waveId: 'w',
          being: SuroyGabaBeingKind.duwende,
          modifiers: <SuroyGabaModifier>{},
          hex: 2,
          maxHp: 60,
          hp: 60,
        ),
        'b': SuroyPveEnemy(
          runtimeId: 'b',
          waveId: 'w',
          being: SuroyGabaBeingKind.aswang,
          modifiers: <SuroyGabaModifier>{},
          hex: 5,
          maxHp: 60,
          hp: 60,
        ),
        'c': SuroyPveEnemy(
          runtimeId: 'c',
          waveId: 'w',
          being: SuroyGabaBeingKind.tikbalang,
          modifiers: <SuroyGabaModifier>{},
          hex: 10,
          maxHp: 60,
          hp: 60,
        ),
        'outside': SuroyPveEnemy(
          runtimeId: 'outside',
          waveId: 'w',
          being: SuroyGabaBeingKind.sirena,
          modifiers: <SuroyGabaModifier>{},
          hex: 6,
          maxHp: 60,
          hp: 60,
        ),
      },
    );

    final runtime = const SuroyKapreSkillRuntime();

    expect(SuroyHexRules.adjacentHexes(kapre.hex), contains(5));
    expect(
      runtime.hampasAffectedHexes(kapreHex: kapre.hex, targetHex: 5),
      <int>{2, 5, 10},
    );

    final result = runtime.useHampas(
      attacker: kapre,
      pveState: pve,
      targetId: 'b',
    );

    expect(result.applied, isTrue);
    expect(result.affectedHexes, <int>{2, 5, 10});
    expect(result.damageByEnemyId, <String, int>{
      'a': 32,
      'b': 32,
      'c': 32,
    });

    expect(result.pveState.enemies['a']!.hp, 28);
    expect(result.pveState.enemies['b']!.hp, 28);
    expect(result.pveState.enemies['c']!.hp, 28);
    expect(result.pveState.enemies['outside']!.hp, 60);
  });
}