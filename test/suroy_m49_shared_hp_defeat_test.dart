import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M49 shared HP defeat removes both physical bodies from active occupancy', () {
    var state = const SuroyPlayerPartyRuntime().manifest(
      state: const SuroyPlayerPartyState(),
      kind: SuroyPlayerBeingKind.manananggal,
      hex: 10,
    );
    final id = state.beings.keys.single;
    state = const SuroyPlayerPartyRuntime().move(
      state: state,
      runtimeId: id,
      destinationHex: 11,
    );

    final split = state.beings[id]!;
    expect(split.occupiedHexes, <int>{10, 11});

    state = const SuroyPlayerPartyRuntime().applyDamage(
      state: state,
      runtimeId: id,
      damage: 999,
    );

    expect(state.beings[id]!.isActive, isFalse);
    expect(state.activeBeings, isEmpty);
  });
}
