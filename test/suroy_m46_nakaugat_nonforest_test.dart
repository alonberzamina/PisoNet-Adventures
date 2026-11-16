import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_nakaugat.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';

void main() {
  test('M46 Village-only and non-Forest hexes do not activate Nakaugat', () {
    const kapre = SuroyPlayerBeing(
      runtimeId: 'kapre',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 3,
      maxHp: 80,
      hp: 70,
      attackDamage: 32,
      attackRange: 1,
    );

    expect(
      const SuroyKapreNakaugat().isActive(
        being: kapre,
        mapId: 'siquijor',
      ),
      isFalse,
    );
  });
}
