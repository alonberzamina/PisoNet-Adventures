import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M57 Anchored GABA does not voluntarily move when target is out of range', () {
    const e = SuroyPveEnemy(
      runtimeId: 'e',
      waveId: 'w',
      being: SuroyGabaBeingKind.kapre,
      modifiers: <SuroyGabaModifier>{SuroyGabaModifier.anchored},
      hex: 0,
      maxHp: 80,
      hp: 80,
    );
    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: const SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{'e': e},
      ),
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'ally', hex: 8, hp: 100),
      ],
      accessibleHexes: const <int>[0, 1, 3, 4, 7, 8],
    );

    expect(result.actions.single.kind, SuroyPveEnemyTurnKind.none);
    expect(result.state.enemies['e']!.hex, 0);
  });
}
