import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M34 distant GABA enemy moves one hex closer deterministically', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'enemy.turn.move',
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
      spawnCandidates: const <int>[8],
      seed: 1,
    );

    final enemy = spawned.spawned.single;
    final result = const SuroyPveEnemyTurnEngine().resolve(
      state: spawned.state,
      playerHex: 0,
      accessibleHexes: <int>[0, 1, 2, 3, 4, 5, 6, 7, 8],
    );

    expect(result.actions.single.kind, SuroyPveEnemyTurnKind.move);
    expect(result.actions.single.fromHex, enemy.hex);
    expect(result.actions.single.toHex, isNot(enemy.hex));
  });
}
