import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_nakaugat.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';

void main() {
  test('M46 Nakaugat activates for Kapre on confirmed Forest affinity', () {
    const kapre = SuroyPlayerBeing(
      runtimeId: 'kapre',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 5,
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
      isTrue,
    );
  });
}
