import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';

void main() {
  test('M45 Usok suppresses enemy non-Kapre Range 1 and Range 2 only', () {
    final state = const SuroyKapreSkillState().activateUsok(
      sourceRuntimeId: 'kapre',
      centerHex: 10,
      hexes: const <int>{7, 9, 10, 11, 12, 13, 14},
    );

    expect(
      state.suppressesEnemyAttack(
        attackerKind: SuroyGabaBeingKind.duwende,
        attackerHex: 10,
        attackBand: SuroyUsokAttackBand.range1,
      ),
      isTrue,
    );
    expect(
      state.suppressesEnemyAttack(
        attackerKind: SuroyGabaBeingKind.sirena,
        attackerHex: 10,
        attackBand: SuroyUsokAttackBand.range2,
      ),
      isTrue,
    );
    expect(
      state.suppressesEnemyAttack(
        attackerKind: SuroyGabaBeingKind.aswang,
        attackerHex: 10,
        attackBand: SuroyUsokAttackBand.melee,
      ),
      isFalse,
    );
    expect(
      state.suppressesEnemyAttack(
        attackerKind: SuroyGabaBeingKind.kapre,
        attackerHex: 10,
        attackBand: SuroyUsokAttackBand.range2,
      ),
      isFalse,
    );
    expect(
      state.suppressesEnemyAttack(
        attackerKind: SuroyGabaBeingKind.duwende,
        attackerHex: 20,
        attackBand: SuroyUsokAttackBand.range1,
      ),
      isFalse,
    );
  });
}
