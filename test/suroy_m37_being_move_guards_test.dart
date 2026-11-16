import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being_movement.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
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

  test('M37 rejects inaccessible or non-adjacent Being moves', () {
    const service = SuroyPlayerBeingMovementService();
    const adjacency = <int, Set<int>>{
      4: <int>{1, 3, 5, 7, 8},
    };

    final inaccessible = service.move(
      party: party,
      runtimeId: 'ally',
      targetHex: 7,
      adjacency: adjacency,
      targetAccessible: false,
      hostileOccupiedHexes: const <int>{},
    );
    expect(inaccessible.status, SuroyPlayerBeingMoveStatus.inaccessible);

    final far = service.move(
      party: party,
      runtimeId: 'ally',
      targetHex: 20,
      adjacency: adjacency,
      targetAccessible: true,
      hostileOccupiedHexes: const <int>{},
    );
    expect(far.status, SuroyPlayerBeingMoveStatus.notAdjacent);
  });
}
