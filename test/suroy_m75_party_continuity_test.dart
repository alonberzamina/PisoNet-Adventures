import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_transition_bridge.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M75 relocates trio while preserving HP runtime identity and status', () {
    const bridge = SuroyBook1EndgameTransitionBridge();
    const party = SuroyPlayerPartyState(
      nextOrdinal: 7,
      beings: <String, SuroyPlayerBeing>{
        'a': SuroyPlayerBeing(
          runtimeId: 'a',
          kind: SuroyPlayerBeingKind.aswang,
          hex: 2,
          maxHp: 50,
          hp: 31,
          attackDamage: 36,
          attackRange: 1,
        ),
        't': SuroyPlayerBeing(
          runtimeId: 't',
          kind: SuroyPlayerBeingKind.tikbalang,
          hex: 3,
          maxHp: 60,
          hp: 44,
          attackDamage: 28,
          attackRange: 1,
        ),
        'd': SuroyPlayerBeing(
          runtimeId: 'd',
          kind: SuroyPlayerBeingKind.duwende,
          hex: 4,
          maxHp: 30,
          hp: 0,
          attackDamage: 10,
          attackRange: 1,
          status: SuroyPlayerBeingStatus.defeated,
        ),
      },
    );

    final next = bridge.relocateStoryParty(party);

    expect(next.nextOrdinal, 7);
    expect(next.beings['a']!.runtimeId, 'a');
    expect(next.beings['a']!.hp, 31);
    expect(next.beings['a']!.hex, 14);
    expect(next.beings['t']!.hp, 44);
    expect(next.beings['t']!.hex, 20);
    expect(next.beings['d']!.status, SuroyPlayerBeingStatus.defeated);
    expect(next.beings['d']!.hex, 17);
  });
}
