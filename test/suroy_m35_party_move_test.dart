import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M35 allied Being movement updates only its runtime hex', () {
    final party = const SuroyPlayerPartyRuntime().manifest(
      state: const SuroyPlayerPartyState(),
      kind: SuroyPlayerBeingKind.aswang,
      hex: 1,
    );
    final being = party.activeBeings.single;

    final moved = const SuroyPlayerPartyRuntime().move(
      state: party,
      runtimeId: being.runtimeId,
      destinationHex: 4,
    );

    expect(moved.beings[being.runtimeId]!.hex, 4);
    expect(moved.beings[being.runtimeId]!.hp, being.hp);
  });
}
