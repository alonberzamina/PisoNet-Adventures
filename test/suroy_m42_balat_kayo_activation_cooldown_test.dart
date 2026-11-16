import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_aswang_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_aswang_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';

void main() {
  test('M42 Balat-Kayo used in R is blocked in R+1 and ready in R+2', () {
    const aswang = SuroyPlayerBeing(
      runtimeId: 'aswang',
      kind: SuroyPlayerBeingKind.aswang,
      hex: 0,
      maxHp: 50,
      hp: 50,
      attackDamage: 36,
      attackRange: 1,
    );

    final used = const SuroyAswangSkillRuntime().useBalatKayo(
      aswang: aswang,
      skillState: const SuroyAswangSkillState(),
      round: 4,
    );

    expect(used.applied, isTrue);
    expect(used.skillState.isBalatKayoActive('aswang'), isTrue);
    expect(used.skillState.isBalatKayoOnCooldown('aswang', 5), isTrue);
    expect(used.skillState.isBalatKayoOnCooldown('aswang', 6), isFalse);
    expect(used.skillState.balatKayoReadyRound('aswang'), 6);
  });
}
