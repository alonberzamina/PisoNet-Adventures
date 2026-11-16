import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_outcome.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M68 Defense overrun has dedicated failure feedback', () {
    const replay = SuroyReplayRuntime();
    var session = replay.beginById(
      scenarioId: SuroyReplayScenarioCatalog.defenseId,
      seed: 3,
    );
    session = replay.failDefense(session).session;
    final outcome = const SuroyReplayOutcomeRuntime().present(session);
    expect(outcome.kind, SuroyReplayOutcomeKind.failure);
    expect(outcome.title, 'POSITION OVERRUN');
  });
}
