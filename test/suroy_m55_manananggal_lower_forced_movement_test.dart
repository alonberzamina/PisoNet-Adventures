import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_cross_being_interaction_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M55 forced movement can move only Manananggal Lower Body and keep shared HP', () {
    const mana = SuroyPlayerBeing(
      runtimeId: 'mana',
      kind: SuroyPlayerBeingKind.manananggal,
      hex: 10,
      secondaryHex: 9,
      maxHp: 45,
      hp: 31,
      attackDamage: 20,
      attackRange: 1,
    );

    final result = const SuroyCrossBeingInteractionRuntime()
        .forceMovePlayerBody(
      partyState: const SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{'mana': mana},
      ),
      runtimeId: 'mana',
      body: SuroyPlayerPhysicalBody.secondary,
      destinationHex: 8,
      mapId: 'siquijor_hex_15',
      destinationLegal: true,
    );

    final moved = result.partyState.beings['mana']!;
    expect(result.moved, isTrue);
    expect(moved.hex, 10);
    expect(moved.secondaryHex, 8);
    expect(moved.hp, 31);
  });
}
