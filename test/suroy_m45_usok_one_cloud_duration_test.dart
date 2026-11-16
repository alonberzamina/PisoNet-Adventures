import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';

void main() {
  test('M45 only one Usok cloud is active and it lasts two transitions', () {
    const kapre = SuroyPlayerBeing(
      runtimeId: 'kapre',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 4,
      maxHp: 80,
      hp: 80,
      attackDamage: 32,
      attackRange: 1,
    );

    final first = const SuroyKapreSkillRuntime().useUsok(
      attacker: kapre,
      skillState: const SuroyKapreSkillState(),
      targetHex: 10,
    );
    expect(first.applied, isTrue);

    final second = const SuroyKapreSkillRuntime().useUsok(
      attacker: kapre,
      skillState: first.skillState,
      targetHex: 7,
    );
    expect(second.applied, isFalse);
    expect(second.kind, SuroyKapreSkillResultKind.activeCloud);

    final afterOne = first.skillState.afterRoundTransition();
    expect(afterOne.hasActiveUsok, isTrue);
    expect(afterOne.usokCloud!.remainingRoundTransitions, 1);

    final afterTwo = afterOne.afterRoundTransition();
    expect(afterTwo.hasActiveUsok, isFalse);
  });
}
