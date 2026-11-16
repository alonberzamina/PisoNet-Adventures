import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M34 lethal player attack defeats enemy and completes its wave', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'defeat.wave',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(
          being: SuroyGabaBeingKind.duwende,
          count: 1,
        ),
      ],
    );

    final spawned = const SuroyPveRuntime().applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[1],
      seed: 1,
    );
    final enemy = spawned.spawned.single;

    final result = const SuroyPveCombatRuntime().playerAttack(
      state: spawned.state,
      playerHex: 0,
      targetId: enemy.runtimeId,
      damage: 999,
    );

    expect(result.kind, SuroyPveCombatActionKind.defeated);
    expect(result.state.activeEnemies, isEmpty);
    expect(result.state.isWaveComplete('defeat.wave'), isTrue);
  });
}
