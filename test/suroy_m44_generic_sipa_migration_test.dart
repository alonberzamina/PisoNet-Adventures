import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M44 old persisted Tikbalang still gets canonical 28-damage Sipa', () {
    const tikbalang = SuroyPlayerBeing(
      runtimeId: 'tik',
      kind: SuroyPlayerBeingKind.tikbalang,
      hex: 0,
      maxHp: 60,
      hp: 60,
      attackDamage: 20,
      attackRange: 1,
    );
    const directive = SuroyObjectivePressureDirective(
      waveId: 'm44.migrate',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(being: SuroyGabaBeingKind.kapre, count: 1),
      ],
    );
    final spawn = const SuroyPveRuntime().applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[1],
      seed: 1,
    );
    final enemy = spawn.spawned.single;

    final result = const SuroyPlayerBeingCombatRuntime().attack(
      attacker: tikbalang,
      pveState: spawn.state,
      targetId: enemy.runtimeId,
    );

    expect(result.attackName, 'Sipa');
    expect(
      result.pveState.enemies[enemy.runtimeId]!.hp,
      enemy.hp - 28,
    );
  });
}
