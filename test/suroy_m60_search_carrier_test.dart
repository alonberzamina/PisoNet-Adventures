import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_court_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M60 SEARCH assigns selected allied Being as carrier on key hex', () {
    final session = const SuroyReplayRuntime().beginLostKey(seed: 7);
    final keyHex = session.objectiveState.itemHexes['lost_key']!;
    final being = SuroyPlayerBeing(
      runtimeId: 'ally',
      kind: SuroyPlayerBeingKind.aswang,
      hex: keyHex,
      maxHp: 50,
      hp: 50,
      attackDamage: 36,
      attackRange: 1,
    );
    final runtime = const SuroyReplayCourtRuntime();
    var court = runtime.begin(
      session: session,
      party: SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{'ally': being},
      ),
    );

    court = runtime.searchSelectedHex(court);
    expect(court.session.hasKey, isTrue);
    expect(court.session.carrierBeingId, 'ally');
  });
}
