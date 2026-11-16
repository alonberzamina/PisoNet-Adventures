import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_nakaugat.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';

void main() {
  test('M46 Forest Nakaugat Kapre is immune to forced movement only while active', () {
    const forestKapre = SuroyPlayerBeing(
      runtimeId: 'kapre',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 5,
      maxHp: 80,
      hp: 80,
      attackDamage: 32,
      attackRange: 1,
    );
    const villageKapre = SuroyPlayerBeing(
      runtimeId: 'kapre',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 3,
      maxHp: 80,
      hp: 80,
      attackDamage: 32,
      attackRange: 1,
    );

    const rule = SuroyKapreNakaugat();

    expect(
      rule.isForcedMovementImmune(
        being: forestKapre,
        mapId: 'siquijor',
      ),
      isTrue,
    );
    expect(
      rule.canBeForcedMoved(
        being: forestKapre,
        mapId: 'siquijor',
      ),
      isFalse,
    );
    expect(
      rule.canBeForcedMoved(
        being: villageKapre,
        mapId: 'siquijor',
      ),
      isTrue,
    );
  });
}
