import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_being_stats.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M34 spawned PvE enemy starts at catalog max HP', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'hp.wave',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(
          being: SuroyGabaBeingKind.aswang,
          count: 1,
        ),
      ],
    );

    final result = const SuroyPveRuntime().applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[0, 1],
      seed: 34,
    );

    final enemy = result.spawned.single;
    final stats = SuroyPveBeingStatsCatalog.forBeing(enemy.being);
    expect(enemy.hp, stats.maxHp);
    expect(enemy.maxHp, stats.maxHp);
  });
}
