import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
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

  test('M77.32 GABA Kapre on Forest is Nakaugat and cannot be pushed', () {
    const kapre = SuroyPveEnemy(
      runtimeId: 'kapre',
      waveId: 'boss',
      being: SuroyGabaBeingKind.kapre,
      modifiers: <SuroyGabaModifier>{},
      hex: 5,
      maxHp: 80,
      hp: 80,
    );

    final result = const SuroyManananggalSkillRuntime().usePagaspas(
      attacker: attacker,
      pveState: const SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{'kapre': kapre},
      ),
      skillState: const SuroyManananggalSkillState(),
      round: 1,
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
      alliedOccupiedHexes: attacker.occupiedHexes,
      mapId: 'siquijor',
    );

    expect(result.applied, isTrue);
    expect(result.dispersion.affectedHexes, contains(5));
    expect(result.pushedEnemyIds, isNot(contains('kapre')));
    expect(result.blockedEnemyIds, contains('kapre'));
    expect(result.pveState.enemies['kapre']!.hex, 5);
  });

  test('M77.32 GABA Kapre off Forest remains pushable', () {
    const kapre = SuroyPveEnemy(
      runtimeId: 'kapre',
      waveId: 'boss',
      being: SuroyGabaBeingKind.kapre,
      modifiers: <SuroyGabaModifier>{},
      hex: 2,
      maxHp: 80,
      hp: 80,
    );

    final result = const SuroyManananggalSkillRuntime().usePagaspas(
      attacker: attacker,
      pveState: const SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{'kapre': kapre},
      ),
      skillState: const SuroyManananggalSkillState(),
      round: 1,
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
      alliedOccupiedHexes: attacker.occupiedHexes,
      mapId: 'siquijor',
    );

    expect(result.applied, isTrue);
    expect(result.pushedEnemyIds, contains('kapre'));
    expect(result.pveState.enemies['kapre']!.hex, isNot(2));
  });

  test('M77.32 anchored modifier alone does not invent Nakaugat immunity', () {
    const enemy = SuroyPveEnemy(
      runtimeId: 'anchored_duwende',
      waveId: 'boss',
      being: SuroyGabaBeingKind.duwende,
      modifiers: <SuroyGabaModifier>{SuroyGabaModifier.anchored},
      hex: 2,
      maxHp: 40,
      hp: 40,
    );

    final result = const SuroyManananggalSkillRuntime().usePagaspas(
      attacker: attacker,
      pveState: const SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{'anchored_duwende': enemy},
      ),
      skillState: const SuroyManananggalSkillState(),
      round: 1,
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
      alliedOccupiedHexes: attacker.occupiedHexes,
      mapId: 'siquijor',
    );

    expect(result.pushedEnemyIds, contains('anchored_duwende'));
  });
}