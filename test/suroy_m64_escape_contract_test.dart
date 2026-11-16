import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_definition.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M64 Escape has extraction point and round pressure limit', () {
    final scenario = SuroyReplayScenarioCatalog.escape();
    expect(scenario.objective.kind, SuroyObjectiveKind.escape);
    expect(scenario.objective.extractionHex, 27);
    expect(scenario.objective.timeLimitRounds, isNotNull);
  });
}
