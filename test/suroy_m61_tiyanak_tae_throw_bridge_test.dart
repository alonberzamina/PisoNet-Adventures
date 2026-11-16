import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_court_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_skill_runtime.dart';

void main() {
  test('M61 Tae Throw writes the shared PvE attack-disable status', () {
    final session = const SuroyReplayRuntime().beginLostKey(seed: 3);
    final enemy = session.pveState.activeEnemies.first;
    final tiyanak = SuroyPlayerBeing(
      runtimeId: 'tiyanak',
      kind: SuroyPlayerBeingKind.tiyanak,
      hex: enemy.hex,
      maxHp: 35,
      hp: 35,
      attackDamage: 10,
      attackRange: 2,
    );
    const runtime = SuroyReplayCourtRuntime();
    var court = runtime.begin(
      session: session,
      party: SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{'tiyanak': tiyanak},
      ),
    );
    court = runtime.selectEnemy(court, enemy.runtimeId);
    court = runtime.useSkill(court, SuroyReplaySkillId.tiyanakTaeThrow);

    expect(court.skillState.status.attackDisabled(enemy.runtimeId), isTrue);
  });
}
