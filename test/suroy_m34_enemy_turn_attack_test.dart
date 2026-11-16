import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_being_stats.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M34 adjacent GABA enemy attacks instead of moving', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'enemy.turn.attack',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(
          being: SuroyGabaBeingKind.aswang,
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

    final result = const SuroyPveEnemyTurnEngine().resolve(
      state: spawned.state,
      playerHex: 0,
      accessibleHexes: <int>[0, 1, 2, 3, 4, 5],
    );

    expect(result.actions.single.kind, SuroyPveEnemyTurnKind.attack);
    expect(
      result.totalPlayerDamage,
      SuroyPveBeingStatsCatalog.forBeing(SuroyGabaBeingKind.aswang)
          .attackDamage,
    );
  });
}
