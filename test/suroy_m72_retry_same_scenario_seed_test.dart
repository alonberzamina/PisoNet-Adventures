import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M72 retry preserves scenario difficulty seed and rebuilds fresh run state', () {
    const runtime = SuroyReplayRuntime();

    for (final id in SuroyReplayScenarioCatalog.expandableScenarioIds) {
      final original = runtime.beginById(
        scenarioId: id,
        seed: 7201,
        difficulty: SuroyEncounterDifficulty.hard,
      );
      final retried = runtime.retry(original);

      expect(retried.scenario.id, original.scenario.id);
      expect(retried.seed, original.seed);
      expect(retried.difficulty, original.difficulty);
      expect(retried.objectiveState.status, original.objectiveState.status);
      expect(
        retried.pressureState.emittedWaveIds,
        original.pressureState.emittedWaveIds,
      );
      expect(
        retried.pveState.activeEnemies.length,
        original.pveState.activeEnemies.length,
      );
      expect(retried.carrierBeingId, isNull);
    }
  });
}
