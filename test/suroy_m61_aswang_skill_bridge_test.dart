import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_court_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_skill_runtime.dart';

void main() {
  test('M61 Balat-Kayo activates and consumes Aswang ATTACK action', () {
    final session = const SuroyReplayRuntime().beginLostKey(seed: 2);
    const aswang = SuroyPlayerBeing(
      runtimeId: 'aswang',
      kind: SuroyPlayerBeingKind.aswang,
      hex: 14,
      maxHp: 50,
      hp: 50,
      attackDamage: 36,
      attackRange: 1,
    );
    const runtime = SuroyReplayCourtRuntime();
    var court = runtime.begin(
      session: session,
      party: const SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{'aswang': aswang},
      ),
    );
    court = runtime.useSkill(court, SuroyReplaySkillId.aswangBalatKayo);

    expect(court.skillState.aswang.isBalatKayoActive('aswang'), isTrue);
    expect(court.turn.canAttack('aswang'), isFalse);
  });
}
