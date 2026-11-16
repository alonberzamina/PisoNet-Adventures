import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being_movement.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M39 Bakho permits a legal non-adjacent move into its mobility zone', () {
    const party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        'ally': SuroyPlayerBeing(
          runtimeId: 'ally',
          kind: SuroyPlayerBeingKind.aswang,
          hex: 0,
          maxHp: 50,
          hp: 50,
          attackDamage: 20,
          attackRange: 1,
        ),
      },
    );

    final result = const SuroyPlayerBeingMovementService().move(
      party: party,
      runtimeId: 'ally',
      targetHex: 13,
      adjacency: const <int, Set<int>>{
        0: <int>{1, 3},
      },
      targetAccessible: true,
      hostileOccupiedHexes: const <int>{},
      specialReachableHexes: const <int>{12, 13, 14},
    );

    expect(result.moved, isTrue);
    expect(result.party.beings['ally']!.hex, 13);
  });
}
