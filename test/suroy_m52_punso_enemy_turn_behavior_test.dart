import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';

void main() {
  test('M52 Punso-rooted enemy attacks if already in range', () {
    const enemy = SuroyPveEnemy(
      runtimeId: 'aswang',
      waveId: 'w',
      being: SuroyGabaBeingKind.aswang,
      modifiers: <SuroyGabaModifier>{},
      hex: 10,
      maxHp: 50,
      hp: 50,
    );
    final status =
        const SuroyPveStatusState().disableMovementForTurns('aswang', 1);

    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: const SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{'aswang': enemy},
      ),
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'ally', hex: 11, hp: 50),
      ],
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
      statusState: status,
    );

    expect(result.actions.single.kind, SuroyPveEnemyTurnKind.attack);
  });

  test('M52 Punso-rooted enemy cannot MOVE when attack is out of range', () {
    const enemy = SuroyPveEnemy(
      runtimeId: 'aswang',
      waveId: 'w',
      being: SuroyGabaBeingKind.aswang,
      modifiers: <SuroyGabaModifier>{},
      hex: 0,
      maxHp: 50,
      hp: 50,
    );
    final status =
        const SuroyPveStatusState().disableMovementForTurns('aswang', 1);

    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: const SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{'aswang': enemy},
      ),
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'ally', hex: 29, hp: 50),
      ],
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
      statusState: status,
    );

    expect(result.actions.single.kind, SuroyPveEnemyTurnKind.none);
    expect(result.state.enemies['aswang']!.hex, 0);
    expect(result.statusState.movementDisabled('aswang'), isFalse);
  });
}
