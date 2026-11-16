import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_court_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_nanai_feedback.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M63 Nanai does not repeat the same personality explanation', () {
    final session = const SuroyReplayRuntime().beginLostKey(seed: 1);
    const party = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        'a': SuroyPlayerBeing(
          runtimeId: 'a',
          kind: SuroyPlayerBeingKind.aswang,
          hex: 14,
          maxHp: 50,
          hp: 50,
          attackDamage: 36,
          attackRange: 1,
        ),
        'b': SuroyPlayerBeing(
          runtimeId: 'b',
          kind: SuroyPlayerBeingKind.duwende,
          hex: 15,
          maxHp: 30,
          hp: 30,
          attackDamage: 16,
          attackRange: 1,
        ),
      },
    );
    final court = const SuroyReplayCourtRuntime().begin(
      session: session,
      party: party,
    );
    const runtime = SuroyReplayNanaiFeedbackRuntime();

    final first = runtime.resolveAfterGabaTurn(
      court: court,
      state: const SuroyNanaiFeedbackState(),
    );
    final second = runtime.resolveAfterGabaTurn(
      court: court,
      state: first.state,
    );

    expect(first.feedback, isNotNull);
    expect(
      second.feedback?.personality,
      isNot(first.feedback!.personality),
    );
  });
}
