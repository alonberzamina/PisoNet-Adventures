import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M49 voluntary movement moves upper body while lower body remains stationary', () {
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

    expect(state.beings[id]!.hex, 11);
    expect(state.beings[id]!.secondaryHex, 10);
  });
}
