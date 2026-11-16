import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_cross_being_interaction_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M55 Nakaugat Kapre cannot be force-moved from mapped Forest hex', () {
    const kapre = SuroyPlayerBeing(
      runtimeId: 'kapre',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 5,
      maxHp: 80,
      hp: 80,
      attackDamage: 32,
      attackRange: 1,
    );

    final result = const SuroyCrossBeingInteractionRuntime()
        .forceMovePlayerBody(
      partyState: const SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{'kapre': kapre},
      ),
      runtimeId: 'kapre',
      body: SuroyPlayerPhysicalBody.primary,
      destinationHex: 6,
      mapId: SuroyBook1MapIds.siquijor,
      destinationLegal: true,
    );

    expect(result.moved, isFalse);
    expect(result.partyState.beings['kapre']!.hex, 5);
    expect(result.message, contains('NAKAUGAT'));
  });
}
