import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_nakaugat.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';

void main() {
  test('M46 does not invent Nakaugat affinity on unmapped Courts', () {
    const kapre = SuroyPlayerBeing(
      runtimeId: 'kapre',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 5,
      maxHp: 80,
      hp: 70,
      attackDamage: 32,
      attackRange: 1,
    );

    const rule = SuroyKapreNakaugat();
    expect(rule.isActive(being: kapre, mapId: 'davao'), isFalse);
    expect(rule.isActive(being: kapre, mapId: 'biringan'), isFalse);
  });
}
