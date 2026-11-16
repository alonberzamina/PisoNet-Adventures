import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being_movement.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M37 selected allied Being moves one exact adjacent Court hex', () {
    const party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        'ally': SuroyPlayerBeing(
          runtimeId: 'ally',
          kind: SuroyPlayerBeingKind.aswang,
          hex: 4,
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
      targetHex: 7,
      adjacency: const <int, Set<int>>{
        4: <int>{1, 3, 5, 7, 8},
      },
      targetAccessible: true,
      hostileOccupiedHexes: const <int>{},
    );

    expect(result.moved, isTrue);
    expect(result.party.beings['ally']!.hex, 7);
  });
}
