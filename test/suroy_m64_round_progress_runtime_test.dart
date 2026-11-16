import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M64 Survival advances through generic round progression', () {
    const runtime = SuroyReplayRuntime();
    var run = runtime.beginById(
      scenarioId: SuroyReplayScenarioCatalog.survivalId,
      seed: 3,
    );
    final before = run.objectiveState.survivalRounds;
    run = runtime.advanceObjectiveRound(session: run).session;
    expect(run.objectiveState.survivalRounds, before + 1);
  });
}
