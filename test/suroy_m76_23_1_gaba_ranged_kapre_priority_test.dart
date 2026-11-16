import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

SuroyPveRuntimeState _spawn(SuroyGabaBeingKind kind, int hex) {
  final directive = SuroyObjectivePressureDirective(
    waveId: 'm76.23.1',
    sequence: 1,
    entries: <SuroyGabaWaveEntry>[SuroyGabaWaveEntry(being: kind, count: 1)],
  );
  return const SuroyPveRuntime().applyDirective(
    state: SuroyPveRuntimeState(),
    directive: directive,
    spawnCandidates: <int>[4],
    seed: 1,
  ).state;
}

void main() {
  test('M76.23.1 ranged GABA prioritizes legal Kapre target', () {
    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: _spawn(SuroyGabaBeingKind.tiyanak, 4),
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'near', hex: 5, hp: 50),
        SuroyPveEnemyTarget(
          runtimeId: 'kapre',
          hex: 6,
          hp: 80,
          rangedAttackPriority: true,
        ),
      ],
      accessibleHexes: <int>[0,1,2,3,4,5,6,7,8,9],
    );
    expect(result.actions.single.kind, SuroyPveEnemyTurnKind.attack);
    expect(result.actions.single.targetBeingId, 'kapre');
  });

  test('M76.23.1 ranged priority does not override legal range', () {
    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: _spawn(SuroyGabaBeingKind.duwende, 4),
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'near', hex: 5, hp: 50),
        SuroyPveEnemyTarget(
          runtimeId: 'kapre',
          hex: 6,
          hp: 80,
          rangedAttackPriority: true,
        ),
      ],
      accessibleHexes: <int>[0,1,2,3,4,5,6,7,8,9],
    );
    expect(result.actions.single.kind, SuroyPveEnemyTurnKind.attack);
    expect(result.actions.single.targetBeingId, 'near');
  });

  test('M76.23.1 melee target ordering remains unchanged', () {
    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: _spawn(SuroyGabaBeingKind.aswang, 4),
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'near', hex: 5, hp: 50),
        SuroyPveEnemyTarget(
          runtimeId: 'kapre',
          hex: 6,
          hp: 80,
          rangedAttackPriority: true,
        ),
      ],
      accessibleHexes: <int>[0,1,2,3,4,5,6,7,8,9],
    );
    expect(result.actions.single.kind, SuroyPveEnemyTurnKind.attack);
    expect(result.actions.single.targetBeingId, 'near');
  });
}
