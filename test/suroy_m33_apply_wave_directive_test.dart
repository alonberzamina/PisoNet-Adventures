import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M33 pressure directive becomes live Suroy PvE enemies', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'test.wave',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(
          being: SuroyGabaBeingKind.duwende,
          count: 2,
        ),
      ],
    );

    final result = const SuroyPveRuntime().applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[0, 1, 2],
      seed: 33,
    );

    expect(result.spawned, hasLength(2));
    expect(result.state.activeEnemies, hasLength(2));
    expect(result.state.waves.containsKey('test.wave'), isTrue);
  });
}
