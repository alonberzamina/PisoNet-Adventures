import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_state.dart';

SuroyPveEnemy enemy(String id, int hex) => SuroyPveEnemy(
      runtimeId: id,
      waveId: 'w',
      being: SuroyGabaBeingKind.duwende,
      modifiers: const <SuroyGabaModifier>{},
      hex: hex,
      maxHp: 30,
      hp: 30,
    );

void main() {
  test('M77.26 Ikot-Ikot is a true hex-centered AOE with zero damage', () {
    const tikbalang = SuroyPlayerBeing(
      runtimeId: 'tik',
      kind: SuroyPlayerBeingKind.tikbalang,
      hex: 14,
      maxHp: 110,
      hp: 110,
      attackDamage: 28,
      attackRange: 1,
    );

    final state = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{
        'center': enemy('center', 15),
        'near_a': enemy('near_a', 17),
        'near_b': enemy('near_b', 20),
        'outside': enemy('outside', 12),
      },
    );

    final result = SuroyTikbalangSkillRuntime(
      rules: const SuroyDulaPveCombatRules(),
    ).useIkotIkotAtHex(
      attacker: tikbalang,
      pveState: state,
      skillState: const SuroyTikbalangSkillState(),
      targetHex: 15,
      round: 1,
    );

    expect(result.applied, isTrue);
    expect(result.affectedEnemyIds, <String>{'center', 'near_a', 'near_b'});
    expect(result.skillState.hasPaikotIkot('center'), isTrue);
    expect(result.skillState.hasPaikotIkot('near_a'), isTrue);
    expect(result.skillState.hasPaikotIkot('near_b'), isTrue);
    expect(result.skillState.hasPaikotIkot('outside'), isFalse);

    // Control-only AOE: enemy HP remains untouched.
    expect(state.enemies['center']!.hp, 30);
    expect(state.enemies['near_a']!.hp, 30);
    expect(state.enemies['near_b']!.hp, 30);
  });
}
