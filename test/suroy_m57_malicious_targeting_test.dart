import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M57 Malicious hunts the lowest-HP active target first', () {
    const e = SuroyPveEnemy(
      runtimeId: 'e',
      waveId: 'w',
      being: SuroyGabaBeingKind.sirena,
      modifiers: <SuroyGabaModifier>{SuroyGabaModifier.malicious},
      hex: 10,
      maxHp: 45,
      hp: 45,
    );
    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: const SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{'e': e},
      ),
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'near', hex: 11, hp: 90),
        SuroyPveEnemyTarget(runtimeId: 'wounded', hex: 7, hp: 20),
      ],
      accessibleHexes: const <int>[7, 10, 11],
    );

    expect(result.actions.single.targetBeingId, 'wounded');
  });
}
