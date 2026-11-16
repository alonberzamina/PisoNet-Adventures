import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_nakaugat.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M46 Nakaugat never revives a defeated Kapre', () {
    const kapre = SuroyPlayerBeing(
      runtimeId: 'kapre',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 5,
      maxHp: 80,
      hp: 0,
      attackDamage: 32,
      attackRange: 1,
      status: SuroyPlayerBeingStatus.defeated,
    );
    const party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{'kapre': kapre},
    );

    final result = const SuroyKapreNakaugat().applyNewRound(
      partyState: party,
      mapId: 'siquijor',
    );

    expect(result.partyState.beings['kapre']!.hp, 0);
    expect(result.healingByBeingId, isEmpty);
  });
}
