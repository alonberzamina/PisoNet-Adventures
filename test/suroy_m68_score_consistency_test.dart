import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_outcome.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_score.dart';

void main() {
  test('M68 failure does not invent an objective-completion score bonus', () {
    final active = const SuroyReplayRuntime().beginLostKey(seed: 9);
    final failed = const SuroyReplayOutcomeRuntime().failIfPartyOverwhelmed(
      session: active,
      hasActiveAlliedBeing: false,
    );
    final score = const SuroyReplayScoreRuntime().calculate(failed);
    expect(score.objectiveBonus, 0);
  });
}
