import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_court_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_score.dart';

void main() {
  test('M60 Court attack updates replay PvE state used by replay score', () {
    var session = const SuroyReplayRuntime().beginLostKey(seed: 3);
    final target = session.pveState.activeEnemies.first;
    final being = SuroyPlayerBeing(
      runtimeId: 'ally',
      kind: SuroyPlayerBeingKind.aswang,
      hex: target.hex,
      maxHp: 50,
      hp: 50,
      attackDamage: 36,
      attackRange: 1,
    );
    const runtime = SuroyReplayCourtRuntime();
    var court = runtime.begin(
      session: session,
      party: SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{'ally': being},
      ),
    );
    court = runtime.selectEnemy(court, target.runtimeId);
    court = runtime.attackSelected(court);

    expect(
      court.session.pveState.enemies[target.runtimeId]!.isDefeated,
      isTrue,
    );
    final score =
        const SuroyReplayScoreRuntime().calculate(court.session);
    expect(score.eliminationBonus, 50);
    expect(score.total, greaterThanOrEqualTo(150));
  });
}
