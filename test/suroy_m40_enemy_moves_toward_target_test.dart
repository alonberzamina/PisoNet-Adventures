import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M40 GABA movement reduces distance to its chosen allied target', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'm40.move',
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
    const target = SuroyPveEnemyTarget(runtimeId: 'ally', hex: 20, hp: 50);

    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: spawn.state,
      targets: const <SuroyPveEnemyTarget>[target],
      accessibleHexes: const <int>[
        0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11,
        12, 13, 14, 15, 16, 17, 18, 19, 20,
      ],
    );

    expect(result.actions.single.kind, SuroyPveEnemyTurnKind.move);
    expect(result.actions.single.targetBeingId, 'ally');

    const rules = SuroyPveCombatRules();
    expect(
      rules.hexDistance3x10(
        result.actions.single.toHex,
        target.hex,
      ),
      lessThan(rules.hexDistance3x10(enemy.hex, target.hex)),
    );
  });
}
