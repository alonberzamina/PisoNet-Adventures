import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

void main() {
  test('M49 one Manananggal manifest creates upper and lower body locations with shared state', () {
    final state = const SuroyPlayerPartyRuntime().manifest(
      state: const SuroyPlayerPartyState(),
      kind: SuroyPlayerBeingKind.manananggal,
      hex: 10,
    );

    final being = state.beings.values.single;
    expect(being.kind, SuroyPlayerBeingKind.manananggal);
    expect(being.hex, 10);
    expect(being.secondaryHex, 10);
    expect(being.hasSplitBody, isTrue);
    expect(being.occupiedHexes, <int>{10});
  });
}
