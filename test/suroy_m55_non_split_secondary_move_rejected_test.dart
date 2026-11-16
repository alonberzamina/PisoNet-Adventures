import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_cross_being_interaction_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M55 secondary-body movement is rejected for non-split Being', () {
    const aswang = SuroyPlayerBeing(
      runtimeId: 'aswang',
      kind: SuroyPlayerBeingKind.aswang,
      hex: 10,
      maxHp: 50,
      hp: 50,
      attackDamage: 36,
      attackRange: 1,
    );

    final result = const SuroyCrossBeingInteractionRuntime()
        .forceMovePlayerBody(
      partyState: const SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{'aswang': aswang},
      ),
      runtimeId: 'aswang',
      body: SuroyPlayerPhysicalBody.secondary,
      destinationHex: 11,
      mapId: 'siquijor_hex_15',
      destinationLegal: true,
    );

    expect(result.moved, isFalse);
    expect(result.partyState.beings['aswang']!.hex, 10);
  });
}
