import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_nakaugat.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M46 Nakaugat healing is capped at maximum HP', () {
    const kapre = SuroyPlayerBeing(
      runtimeId: 'kapre',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 13,
      maxHp: 80,
      hp: 77,
      attackDamage: 32,
      attackRange: 1,
    );
    const party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{'kapre': kapre},
    );

    final result = const SuroyKapreNakaugat().applyNewRound(
      partyState: party,
      mapId: 'siquijor',
    );

    expect(result.partyState.beings['kapre']!.hp, 80);
    expect(result.healingByBeingId['kapre'], 3);
    expect(result.totalHealing, 3);
  });
}
