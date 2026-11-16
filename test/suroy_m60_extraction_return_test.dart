import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_court_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M60 correct carrier at extraction completes active replay session', () {
    const replay = SuroyReplayRuntime();
    var session = replay.beginLostKey(seed: 8);
    final keyHex = session.objectiveState.itemHexes['lost_key']!;
    session = replay.searchAtHex(
      session: session,
      hex: keyHex,
      carrierBeingId: 'ally',
    ).session;

    const being = SuroyPlayerBeing(
      runtimeId: 'ally',
      kind: SuroyPlayerBeingKind.aswang,
      hex: 27,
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

    court = runtime.extractSelectedCarrier(court);
    expect(court.session.completed, isTrue);
  });
}
