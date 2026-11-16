import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_definition.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M64 every expanded scenario is replay-only and Story-mutation safe', () {
    for (final id in SuroyReplayScenarioCatalog.expandableScenarioIds) {
      final scenario = SuroyReplayScenarioCatalog.byId(
        id,
        difficulty: SuroyEncounterDifficulty.normal,
      );
      expect(scenario.objective.source, SuroyObjectiveSource.replayScenario);
      expect(scenario.canonicalStoryMutationAllowed, isFalse);
      expect(scenario.objective.storyFlagOnComplete, isNull);
    }
  });
}
