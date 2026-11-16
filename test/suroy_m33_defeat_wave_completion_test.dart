import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M33 wave completes when all of its enemies are defeated', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'wave.complete',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(
          being: SuroyGabaBeingKind.tiyanak,
          count: 2,
        ),
      ],
    );

    const runtime = SuroyPveRuntime();
    final spawned = runtime.applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[0, 1],
      seed: 4,
    );

    var state = spawned.state;
    state = runtime.defeatEnemy(state, spawned.spawned[0].runtimeId);
    expect(state.isWaveComplete('wave.complete'), isFalse);

    state = runtime.defeatEnemy(state, spawned.spawned[1].runtimeId);
    expect(state.isWaveComplete('wave.complete'), isTrue);
    expect(state.activeEnemies, isEmpty);
  });
}
