import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_state.dart';

void main() {
  test('M76.16.6 Luring Song uses Dula Range-2 distance and pulls one hex', () {
    const sirena = SuroyPlayerBeing(
      runtimeId: 'sirena',
      kind: SuroyPlayerBeingKind.sirena,
      hex: 10,
      maxHp: 45,
      hp: 45,
      attackDamage: 10,
      attackRange: 1,
    );
    const enemy = SuroyPveEnemy(
      runtimeId: 'gaba',
      waveId: 'w',
      being: SuroyGabaBeingKind.duwende,
      modifiers: <SuroyGabaModifier>{},
      hex: 17,
      maxHp: 30,
      hp: 30,
    );

    expect(
      const SuroyDulaPveCombatRules().hexDistance3x10(sirena.hex, enemy.hex),
      3,
      reason: 'Dula Range 2 is exact-hex distance 3.',
    );

    final result = SuroySirenaSkillRuntime(
      combat: SuroyPveCombatRuntime(
        rules: const SuroyDulaPveCombatRules(),
      ),
      rules: const SuroyDulaPveCombatRules(),
    ).useLuringSong(
      attacker: sirena,
      pveState: const SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{'gaba': enemy},
      ),
      skillState: const SuroySirenaSkillState(),
      targetId: 'gaba',
      round: 1,
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
      alliedOccupiedHexes: const <int>{10},
    );

    expect(result.applied, isTrue);
    expect(result.destinationHex, isNotNull);
    expect(result.pveState.enemies['gaba']!.hex, result.destinationHex);
  });
}
