import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_definition.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M64 Ritual Disruption defines multiple GABA knot hexes', () {
    final scenario = SuroyReplayScenarioCatalog.ritualDisruption();
    expect(scenario.objective.kind, SuroyObjectiveKind.ritualDisruption);
    expect(scenario.objective.ritualHexes.length, greaterThanOrEqualTo(3));
    expect(scenario.objective.requiredRitualDisruptions, greaterThan(0));
  });
}
