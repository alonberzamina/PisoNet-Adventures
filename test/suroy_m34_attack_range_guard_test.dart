import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M34 player cannot melee-attack a distant GABA enemy', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'range.wave',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(
          being: SuroyGabaBeingKind.tikbalang,
          count: 1,
        ),
      ],
    );

    final spawned = const SuroyPveRuntime().applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[29],
      seed: 1,
    );
    final enemy = spawned.spawned.single;

    final result = const SuroyPveCombatRuntime().playerAttack(
      state: spawned.state,
      playerHex: 0,
      targetId: enemy.runtimeId,
      damage: 20,
    );

    expect(result.kind, SuroyPveCombatActionKind.invalidTarget);
    expect(result.state.enemies[enemy.runtimeId]!.hp, enemy.hp);
  });
}
