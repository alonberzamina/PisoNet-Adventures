import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M40 later GABA units retarget after an earlier attack defeats a Being', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'm40.retarget',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(being: SuroyGabaBeingKind.duwende, count: 2),
      ],
    );
    final spawn = const SuroyPveRuntime().applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[4, 6],
      seed: 1,
    );

    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: spawn.state,
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'fragile', hex: 5, hp: 5),
        SuroyPveEnemyTarget(runtimeId: 'reserve', hex: 7, hp: 50),
      ],
      accessibleHexes: const <int>[0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
    );

    final attacks = result.actions
        .where((action) => action.kind == SuroyPveEnemyTurnKind.attack)
        .toList();

    expect(attacks, hasLength(2));
    expect(attacks.first.targetBeingId, 'fragile');
    expect(attacks.last.targetBeingId, 'reserve');
  });
}
