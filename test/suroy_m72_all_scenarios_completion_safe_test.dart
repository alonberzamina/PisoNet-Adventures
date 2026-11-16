import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_completion_audit.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M72 all six Replay scenarios are completion-safe at every difficulty', () {
    const audit = SuroyReplayCompletionAudit();

    expect(SuroyReplayScenarioCatalog.expandableScenarioIds.length, 6);
    expect(
      SuroyReplayScenarioCatalog.expandableScenarioIds.toSet().length,
      6,
    );

    for (final difficulty in SuroyEncounterDifficulty.values) {
      for (final id in SuroyReplayScenarioCatalog.expandableScenarioIds) {
        final result = audit.inspect(
          SuroyReplayScenarioCatalog.byId(
            id,
            difficulty: difficulty,
          ),
        );
        expect(
          result.issues,
          isEmpty,
          reason: '$id / ${difficulty.name}: ${result.issues}',
        );
      }
    }
  });
}
