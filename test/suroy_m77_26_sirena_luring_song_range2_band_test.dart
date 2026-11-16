import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_state.dart';

void main() {
  const sirena = SuroyPlayerBeing(
    runtimeId: 'sirena',
    kind: SuroyPlayerBeingKind.sirena,
    hex: 10,
    maxHp: 85,
    hp: 85,
    attackDamage: 28,
    attackRange: 1,
  );

  SuroyPveEnemy enemyAt(int hex) => SuroyPveEnemy(
        runtimeId: 'gaba',
        waveId: 'w',
        being: SuroyGabaBeingKind.duwende,
        modifiers: const <SuroyGabaModifier>{},
        hex: hex,
        maxHp: 30,
        hp: 30,
      );

  SuroySirenaLuringSongResult use(int hex) {
    return SuroySirenaSkillRuntime(
      combat: SuroyPveCombatRuntime(
        rules: const SuroyDulaPveCombatRules(),
      ),
      rules: const SuroyDulaPveCombatRules(),
    ).useLuringSong(
      attacker: sirena,
      pveState: SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{'gaba': enemyAt(hex)},
      ),
      skillState: const SuroySirenaSkillState(),
      targetId: 'gaba',
      round: 1,
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
      alliedOccupiedHexes: const <int>{10},
    );
  }

  test('M77.26 Luring Song accepts both non-adjacent distances inside Range 2',
      () {
    const rules = SuroyDulaPveCombatRules();
    expect(rules.hexDistance3x10(10, 1), 2);
    expect(rules.hexDistance3x10(10, 17), 3);

    expect(use(1).applied, isTrue);
    expect(use(17).applied, isTrue);
  });

  test('M77.26 Luring Song still rejects adjacent targets', () {
    const rules = SuroyDulaPveCombatRules();
    expect(rules.hexDistance3x10(10, 8), 1);
    expect(use(8).applied, isFalse);
  });
}
