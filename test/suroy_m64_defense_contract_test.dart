import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_definition.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M64 Defense defines protected hexes and survival duration', () {
    final scenario = SuroyReplayScenarioCatalog.defense();
    expect(scenario.objective.kind, SuroyObjectiveKind.defense);
    expect(scenario.objective.defenseHexes, isNotEmpty);
    expect(scenario.objective.requiredSurvivalRounds, greaterThan(0));
  });
}
