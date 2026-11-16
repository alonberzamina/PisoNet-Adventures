import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_snapshot.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M49 split body location survives party persistence round trip', () {
    const being = SuroyPlayerBeing(
      runtimeId: 'player_manananggal_1',
      kind: SuroyPlayerBeingKind.manananggal,
      hex: 11,
      secondaryHex: 10,
      maxHp: 45,
      hp: 33,
      attackDamage: 20,
      attackRange: 1,
    );
    const snap = SuroyPlayerPartySnapshot(
      mapId: 'siquijor',
      traySignature: 'sig',
      party: SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{
          'player_manananggal_1': being,
        },
        nextOrdinal: 2,
      ),
    );

    final restored = SuroyPlayerPartySnapshot.fromJson(snap.toJson())!;
    final value = restored.party.beings['player_manananggal_1']!;

    expect(value.hex, 11);
    expect(value.secondaryHex, 10);
    expect(value.hp, 33);
  });
}
