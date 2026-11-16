import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';

void main() {
  test('M45 Usok places a complete seven-hex cloud within Range 2', () {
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
      targetHex: 10,
    );

    expect(result.applied, isTrue);
    expect(result.hexes, hasLength(7));
    expect(result.skillState.hasActiveUsok, isTrue);
    expect(result.skillState.usokCloud!.centerHex, 10);
    expect(result.skillState.usokCloud!.remainingRoundTransitions, 2);
  });
}
