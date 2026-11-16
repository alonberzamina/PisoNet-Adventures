import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M49 lower-body target takes 50 percent greater incoming GABA damage', () {
    const enemy = SuroyPveEnemy(
      runtimeId: 'gaba_aswang',
      waveId: 'w',
      being: SuroyGabaBeingKind.aswang,
      modifiers: <SuroyGabaModifier>{},
      hex: 10,
      maxHp: 50,
      hp: 50,
    );
    const state = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{'gaba_aswang': enemy},
    );

    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: state,
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(
          runtimeId: 'mana::lower',
          damageRecipientId: 'mana',
          hex: 11,
          hp: 45,
          damageMultiplierPercent: 150,
        ),
      ],
      accessibleHexes: const <int>[10, 11, 12, 13],
    );

    expect(result.totalPlayerDamage, 30);
    expect(result.damageByBeingId['mana'], 30);
    expect(result.actions.single.targetBeingId, 'mana');
  });
}
