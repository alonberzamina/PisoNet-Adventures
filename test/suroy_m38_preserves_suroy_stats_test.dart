import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M42 Kalmot uses canonical 36 even with old persisted attackDamage', () {
    const attacker = SuroyPlayerBeing(
      runtimeId: 'aswang',
      kind: SuroyPlayerBeingKind.aswang,
      hex: 0,
      maxHp: 50,
      hp: 50,
      attackDamage: 20,
      attackRange: 1,
    );

    const directive = SuroyObjectivePressureDirective(
      waveId: 'm38.stats',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(
          being: SuroyGabaBeingKind.kapre,
          count: 1,
        ),
      ],
    );

    final spawned = const SuroyPveRuntime().applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[1],
      seed: 1,
    );
    final enemy = spawned.spawned.single;

    final result = const SuroyPlayerBeingCombatRuntime().attack(
      attacker: attacker,
      pveState: spawned.state,
      targetId: enemy.runtimeId,
    );

    expect(result.attackName, 'Kalmot');
    expect(result.pveState.enemies[enemy.runtimeId]!.hp, enemy.hp - 36);
  });
}
