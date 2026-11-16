import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_definition.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M56 Lost Key is randomized replay search with carrier extraction', () {
    final scenario = SuroyReplayScenarioCatalog.lostKey();
    final objective = scenario.objective;

    expect(scenario.id, 'replay.gaba_incursion.lost_key');
    expect(objective.kind, SuroyObjectiveKind.searchRetrieval);
    expect(objective.source, SuroyObjectiveSource.replayScenario);
    expect(objective.itemId, 'lost_key');
    expect(objective.randomizedPlacement, isTrue);
    expect(objective.possibleItemHexes, const <int>{5, 13, 21, 23});
    expect(objective.extractionHex, 27);
    expect(objective.carrierRules.required, isTrue);
    expect(objective.carrierRules.carrierMustReachExtraction, isTrue);
    expect(objective.replayScoreEnabled, isTrue);
  });
}
