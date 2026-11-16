import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_definition.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M64 Survival is round-driven and non-kill-gated', () {
    final scenario = SuroyReplayScenarioCatalog.survival();
    expect(scenario.objective.kind, SuroyObjectiveKind.survival);
    expect(scenario.objective.requiredSurvivalRounds, greaterThan(0));
    expect(scenario.objective.requiredEliminations, 0);
  });
}
