import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_completion_audit.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M72 Lost Key preserves search carrier and extraction completion contract', () {
    final scenario = SuroyReplayScenarioCatalog.lostKey();
    final result = const SuroyReplayCompletionAudit().inspect(scenario);
    final objective = scenario.objective;

    expect(result.playable, isTrue);
    expect(objective.possibleItemHexes, {5, 13, 21, 23});
    expect(objective.extractionHex, 27);
    expect(objective.carrierRules.required, isTrue);
    expect(objective.carrierRules.dropOnDefeat, isTrue);
    expect(objective.carrierRules.carrierMustReachExtraction, isTrue);
  });
}
