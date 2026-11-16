import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_snapshot.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M37 party snapshot preserves HP status and hex position', () {
    const being = SuroyPlayerBeing(
      runtimeId: 'player_aswang_1',
      kind: SuroyPlayerBeingKind.aswang,
      hex: 17,
      maxHp: 50,
      hp: 20,
      attackDamage: 20,
      attackRange: 1,
      status: SuroyPlayerBeingStatus.active,
    );

    const snapshot = SuroyPlayerPartySnapshot(
      mapId: 'siquijor',
      traySignature: 'being:aswang=1',
      party: SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{
          'player_aswang_1': being,
        },
        nextOrdinal: 2,
      ),
    );

    final restored = SuroyPlayerPartySnapshot.fromJson(snapshot.toJson());

    expect(restored, isNotNull);
    final result = restored!.party.beings['player_aswang_1']!;
    expect(result.hex, 17);
    expect(result.hp, 20);
    expect(result.status, SuroyPlayerBeingStatus.active);
  });
}
