import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_court_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M60 GABA TURN runs M57 modifier-bearing enemies through live engine', () {
    final session = const SuroyReplayRuntime().beginLostKey(seed: 7);
    expect(
      session.pveState.activeEnemies.any(
        (enemy) => enemy.modifiers.contains(SuroyGabaModifier.veiled),
      ),
      isTrue,
    );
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
    final court = runtime.begin(
      session: session,
      party: const SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{'ally': being},
      ),
    );
    final next = runtime.runGabaTurn(court);

    expect(next.turn.round, 2);
    expect(next.session.pveState.enemies, isNotEmpty);
  });
}
