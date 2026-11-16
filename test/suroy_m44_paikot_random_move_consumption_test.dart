import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M44 Paikot enemy uses a legal connected MOVE and reports consumption', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'm44.random',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(being: SuroyGabaBeingKind.duwende, count: 1),
      ],
    );
    final spawn = const SuroyPveRuntime().applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[0],
      seed: 1,
    );
    final enemy = spawn.spawned.single;

    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: spawn.state,
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'ally', hex: 20, hp: 50),
      ],
      accessibleHexes: const <int>[0, 1, 2, 3, 4, 5, 6, 7],
      randomizedMoveEnemyIds: <String>{enemy.runtimeId},
    );

    expect(result.actions.single.kind, SuroyPveEnemyTurnKind.move);
    expect(result.movedEnemyIds, contains(enemy.runtimeId));
    expect(
      const SuroyPveCombatRules().hexDistance3x10(
        enemy.hex,
        result.actions.single.toHex,
      ),
      1,
    );
  });
}
