import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M64 ritual disruption updates objective and pressure', () {
    const runtime = SuroyReplayRuntime();
    var run = runtime.beginById(
      scenarioId: SuroyReplayScenarioCatalog.ritualDisruptionId,
      seed: 8,
    );
    final before = run.objectiveState.ritualsDisrupted;
    run = runtime.disruptRitual(session: run, hex: 5).session;
    expect(run.objectiveState.ritualsDisrupted, before + 1);
  });
}
