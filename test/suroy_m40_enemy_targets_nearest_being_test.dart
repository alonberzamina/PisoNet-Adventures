import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M40 GABA attacks the nearest active allied Being', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'm40.nearest',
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

    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: spawn.state,
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'far', hex: 20, hp: 50),
        SuroyPveEnemyTarget(runtimeId: 'near', hex: 5, hp: 50),
      ],
      accessibleHexes: const <int>[0, 1, 2, 3, 4, 5, 6, 7, 8],
    );

    expect(result.actions.single.kind, SuroyPveEnemyTurnKind.attack);
    expect(result.actions.single.targetBeingId, 'near');
    expect(result.damageByBeingId.keys, contains('near'));
    expect(result.damageByBeingId.containsKey('far'), isFalse);
  });
}
