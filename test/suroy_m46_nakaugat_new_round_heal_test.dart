import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_nakaugat.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M46 new-round Nakaugat restores 8 HP to wounded Forest Kapre', () {
    const kapre = SuroyPlayerBeing(
      runtimeId: 'kapre',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 5,
      maxHp: 80,
      hp: 60,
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

    expect(result.partyState.beings['kapre']!.hp, 68);
    expect(result.healingByBeingId['kapre'], 8);
    expect(result.totalHealing, 8);
  });
}
