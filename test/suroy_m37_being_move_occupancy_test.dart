import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being_movement.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M37 allied Being cannot move onto an occupied hex', () {
    const party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        'ally_a': SuroyPlayerBeing(
          runtimeId: 'ally_a',
          kind: SuroyPlayerBeingKind.aswang,
          hex: 4,
          maxHp: 50,
          hp: 50,
          attackDamage: 20,
          attackRange: 1,
        ),
        'ally_b': SuroyPlayerBeing(
          runtimeId: 'ally_b',
          kind: SuroyPlayerBeingKind.duwende,
          hex: 7,
          maxHp: 30,
          hp: 30,
          attackDamage: 10,
          attackRange: 1,
        ),
      },
    );

    const service = SuroyPlayerBeingMovementService();

    final alliedBlock = service.move(
      party: party,
      runtimeId: 'ally_a',
      targetHex: 7,
      adjacency: const <int, Set<int>>{
        4: <int>{7, 8},
      },
      targetAccessible: true,
      hostileOccupiedHexes: const <int>{},
    );
    expect(alliedBlock.status, SuroyPlayerBeingMoveStatus.occupied);

    final hostileBlock = service.move(
      party: party,
      runtimeId: 'ally_a',
      targetHex: 8,
      adjacency: const <int, Set<int>>{
        4: <int>{7, 8},
      },
      targetAccessible: true,
      hostileOccupiedHexes: const <int>{8},
    );
    expect(hostileBlock.status, SuroyPlayerBeingMoveStatus.occupied);
  });
}
