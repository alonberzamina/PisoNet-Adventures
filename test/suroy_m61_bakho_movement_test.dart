import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_court_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_skill_runtime.dart';

void main() {
  test('M61 Bakho creates temporary Replay mobility zone', () {
    final session = const SuroyReplayRuntime().beginLostKey(seed: 4);
    const tiyanak = SuroyPlayerBeing(
      runtimeId: 'tiyanak',
      kind: SuroyPlayerBeingKind.tiyanak,
      hex: 14,
      maxHp: 35,
      hp: 35,
      attackDamage: 10,
      attackRange: 2,
    );
    const runtime = SuroyReplayCourtRuntime();
    var court = runtime.begin(
      session: session,
      party: const SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{'tiyanak': tiyanak},
      ),
    );
    court = runtime.useSkill(court, SuroyReplaySkillId.tiyanakBakho);

    expect(court.skillState.bakhoMobilityHexes, contains(14));
    expect(court.skillState.bakhoMobilityHexes.length, greaterThan(1));
  });
}
