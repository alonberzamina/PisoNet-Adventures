import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M33 same wave directive cannot spawn twice', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'same.wave',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(
          being: SuroyGabaBeingKind.aswang,
          count: 1,
        ),
      ],
    );

    const runtime = SuroyPveRuntime();
    final first = runtime.applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[0, 1],
      seed: 1,
    );

    final second = runtime.applyDirective(
      state: first.state,
      directive: directive,
      spawnCandidates: const <int>[0, 1],
      seed: 1,
    );

    expect(first.spawned, hasLength(1));
    expect(second.spawned, isEmpty);
    expect(second.state.activeEnemies, hasLength(1));
  });
}
