import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M34 player attack damages an adjacent active GABA enemy', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'attack.wave',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(
          being: SuroyGabaBeingKind.kapre,
          count: 1,
        ),
      ],
    );

    const runtime = SuroyPveRuntime();
    final spawned = runtime.applyDirective(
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
      damage: 20,
    );

    expect(result.kind, SuroyPveCombatActionKind.damaged);
    expect(result.state.enemies[enemy.runtimeId]!.hp, enemy.hp - 20);
  });
}
