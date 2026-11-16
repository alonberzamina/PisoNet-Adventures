import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M51 blocked Pagaspas target stays in place', () {
    const attacker = SuroyPlayerBeing(
      runtimeId: 'mana',
      kind: SuroyPlayerBeingKind.manananggal,
      hex: 10,
      secondaryHex: 9,
      maxHp: 45,
      hp: 45,
      attackDamage: 20,
      attackRange: 1,
    );
    const enemy = SuroyPveEnemy(
      runtimeId: 'gaba',
      waveId: 'w',
      being: SuroyGabaBeingKind.aswang,
      modifiers: <SuroyGabaModifier>{},
      hex: 11,
      maxHp: 50,
      hp: 50,
    );
    const pve = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{'gaba': enemy},
    );

    final result = const SuroyManananggalSkillRuntime().usePagaspas(
      attacker: attacker,
      pveState: pve,
      skillState: const SuroyManananggalSkillState(),
      round: 1,
      accessibleHexes: const <int>[10, 11],
      alliedOccupiedHexes: attacker.occupiedHexes,
    );

    expect(result.applied, isTrue);
    expect(result.blockedEnemyIds, contains('gaba'));
    expect(result.pveState.enemies['gaba']!.hex, 11);
  });
}
