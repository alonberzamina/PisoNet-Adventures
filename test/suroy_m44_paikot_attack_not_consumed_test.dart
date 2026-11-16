import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M44 Paikot remains available when affected GABA attacks instead of MOVEs', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'm44.attack',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(being: SuroyGabaBeingKind.duwende, count: 1),
      ],
    );
    final spawn = const SuroyPveRuntime().applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[4],
      seed: 1,
    );
    final enemy = spawn.spawned.single;

    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: spawn.state,
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'ally', hex: 5, hp: 50),
      ],
      accessibleHexes: const <int>[0, 1, 2, 3, 4, 5, 6, 7],
      randomizedMoveEnemyIds: <String>{enemy.runtimeId},
    );

    expect(result.actions.single.kind, SuroyPveEnemyTurnKind.attack);
    expect(result.movedEnemyIds, isNot(contains(enemy.runtimeId)));
  });
}
