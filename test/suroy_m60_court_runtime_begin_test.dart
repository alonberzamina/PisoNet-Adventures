import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_court_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M60 Replay Court begins from active M58 session and temporary party', () {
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
    final court = const SuroyReplayCourtRuntime().begin(
      session: session,
      party: const SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{'ally': being},
      ),
    );

    expect(court.session.seed, 7);
    expect(court.selectedBeingId, 'ally');
    expect(court.turn.round, 1);
  });
}
