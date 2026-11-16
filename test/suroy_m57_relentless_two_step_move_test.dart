import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M57 Relentless may advance up to two connected legal hexes', () {
    const e = SuroyPveEnemy(
      runtimeId: 'e',
      waveId: 'w',
      being: SuroyGabaBeingKind.aswang,
      modifiers: <SuroyGabaModifier>{SuroyGabaModifier.relentless},
      hex: 0,
      maxHp: 50,
      hp: 50,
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

    expect(result.actions.single.kind, SuroyPveEnemyTurnKind.move);
    expect(
      const SuroyPveCombatRules().hexDistance3x10(0, result.actions.single.toHex),
      lessThanOrEqualTo(2),
    );
    expect(
      const SuroyPveCombatRules().hexDistance3x10(
        result.actions.single.toHex,
        8,
      ),
      lessThan(
        const SuroyPveCombatRules().hexDistance3x10(0, 8),
      ),
    );
  });
}
