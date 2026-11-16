import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being_movement.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M49 allied movement cannot enter Manananggal lower-body hex', () {
    const mana = SuroyPlayerBeing(
      runtimeId: 'mana',
      kind: SuroyPlayerBeingKind.manananggal,
      hex: 11,
      secondaryHex: 10,
      maxHp: 45,
      hp: 45,
      attackDamage: 20,
      attackRange: 1,
    );
    const ally = SuroyPlayerBeing(
      runtimeId: 'ally',
      kind: SuroyPlayerBeingKind.aswang,
      hex: 9,
      maxHp: 50,
      hp: 50,
      attackDamage: 36,
      attackRange: 1,
    );
    const party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{'mana': mana, 'ally': ally},
    );

    final result = const SuroyPlayerBeingMovementService().move(
      party: party,
      runtimeId: 'ally',
      targetHex: 10,
      adjacency: const <int, Set<int>>{
        9: <int>{10},
        10: <int>{9, 11},
        11: <int>{10},
      },
      targetAccessible: true,
      hostileOccupiedHexes: const <int>{},
    );

    expect(result.status, SuroyPlayerBeingMoveStatus.occupied);
  });

  test('M49 upper body cannot voluntarily reunite onto separated lower body', () {
    const mana = SuroyPlayerBeing(
      runtimeId: 'mana',
      kind: SuroyPlayerBeingKind.manananggal,
      hex: 11,
      secondaryHex: 10,
      maxHp: 45,
      hp: 45,
      attackDamage: 20,
      attackRange: 1,
    );
    const party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{'mana': mana},
    );

    final result = const SuroyPlayerBeingMovementService().move(
      party: party,
      runtimeId: 'mana',
      targetHex: 10,
      adjacency: const <int, Set<int>>{
        10: <int>{11},
        11: <int>{10},
      },
      targetAccessible: true,
      hostileOccupiedHexes: const <int>{},
    );

    expect(result.status, SuroyPlayerBeingMoveStatus.occupied);
  });
}
