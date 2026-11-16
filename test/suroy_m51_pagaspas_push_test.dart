import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M51/M77.31.3 Pagaspas pushes affected GABA one exact-hex step outward', () {
    const attacker = SuroyPlayerBeing(
      runtimeId: 'mana',
      kind: SuroyPlayerBeingKind.manananggal,
      hex: 4,
      secondaryHex: 3,
      maxHp: 45,
      hp: 45,
      attackDamage: 20,
      attackRange: 1,
    );
    const enemy = SuroyPveEnemy(
      runtimeId: 'gaba',
      waveId: 'w',
      being: SuroyGabaBeingKind.duwende,
      modifiers: <SuroyGabaModifier>{},
      hex: 5,
      maxHp: 30,
      hp: 30,
    );
    const pve = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{'gaba': enemy},
    );

    expect(SuroyHexRules.adjacentHexes(attacker.hex), contains(enemy.hex));
    expect(SuroyHexRules.distance(attacker.hex, enemy.hex), 1);

    final result = const SuroyManananggalSkillRuntime().usePagaspas(
      attacker: attacker,
      pveState: pve,
      skillState: const SuroyManananggalSkillState(),
      round: 1,
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
      alliedOccupiedHexes: attacker.occupiedHexes,
    );

    expect(result.applied, isTrue);
    expect(result.dispersion.affectedHexes, contains(enemy.hex));
    expect(result.pushedEnemyIds, contains('gaba'));
    expect(result.blockedEnemyIds, isNot(contains('gaba')));

    final pushedHex = result.pveState.enemies['gaba']!.hex;
    expect(pushedHex, 10);
    expect(SuroyHexRules.adjacentHexes(enemy.hex), contains(pushedHex));
    expect(
      SuroyHexRules.distance(attacker.hex, pushedHex),
      SuroyHexRules.distance(attacker.hex, enemy.hex) + 1,
    );
  });
}