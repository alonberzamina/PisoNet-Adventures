import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M72 Replay catalog never grants canonical Story mutation', () {
    for (final id in SuroyReplayScenarioCatalog.expandableScenarioIds) {
      final scenario = SuroyReplayScenarioCatalog.byId(id);
      expect(scenario.canonicalStoryMutationAllowed, isFalse);
      expect(scenario.objective.storyFlagOnComplete, isNull);
      expect(scenario.objective.isReplay, isTrue);
      expect(scenario.objective.replayScoreEnabled, isTrue);
      expect(scenario.scoreEnabled, isTrue);
    }
  });
}
