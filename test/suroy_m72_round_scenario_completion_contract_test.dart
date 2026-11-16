import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M72 Hold Survival Defense each expose a reachable round contract', () {
    final hold = SuroyReplayScenarioCatalog.holdGround().objective;
    final survival = SuroyReplayScenarioCatalog.survival().objective;
    final defense = SuroyReplayScenarioCatalog.defense().objective;

    expect(hold.holdHexes, isNotEmpty);
    expect(hold.holdRounds, greaterThan(0));

    expect(survival.requiredSurvivalRounds, greaterThan(0));

    expect(defense.defenseHexes, isNotEmpty);
    expect(defense.requiredSurvivalRounds, greaterThan(0));
  });
}
