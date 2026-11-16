import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';

void main() {
  test('M45 Usok rejects an incomplete Court-edge footprint', () {
    const kapre = SuroyPlayerBeing(
      runtimeId: 'kapre',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 4,
      maxHp: 80,
      hp: 80,
      attackDamage: 32,
      attackRange: 1,
    );

    final result = const SuroyKapreSkillRuntime().useUsok(
      attacker: kapre,
      skillState: const SuroyKapreSkillState(),
      targetHex: 2,
    );

    expect(result.applied, isFalse);
    expect(result.kind, SuroyKapreSkillResultKind.incompleteArea);
    expect(result.skillState.hasActiveUsok, isFalse);
  });
}
