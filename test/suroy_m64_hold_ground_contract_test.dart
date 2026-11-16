import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_definition.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M64 Hold Ground has authored exact-hex hold area and duration', () {
    final scenario = SuroyReplayScenarioCatalog.holdGround();
    expect(scenario.objective.kind, SuroyObjectiveKind.holdGround);
    expect(scenario.objective.holdHexes, const <int>{12, 13, 15});
    expect(scenario.objective.holdRounds, greaterThan(0));
  });
}
