import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_court_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M60 allied movement is exact-hex adjacent and consumes MOVE', () {
    final session = const SuroyReplayRuntime().beginLostKey(seed: 7);
    const being = SuroyPlayerBeing(
      runtimeId: 'ally',
      kind: SuroyPlayerBeingKind.aswang,
      hex: 14,
      maxHp: 50,
      hp: 50,
      attackDamage: 36,
      attackRange: 1,
    );
    final runtime = const SuroyReplayCourtRuntime();
    var court = runtime.begin(
      session: session,
      party: const SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{'ally': being},
      ),
    );

    court = runtime.moveSelected(court, 13);
    expect(court.party.beings['ally']!.hex, 13);
    expect(court.turn.canMove('ally'), isFalse);
  });
}
