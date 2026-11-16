import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M64 catalog exposes six replay scenario families', () {
    expect(SuroyReplayScenarioCatalog.expandableScenarioIds.length, 6);
    expect(
      SuroyReplayScenarioCatalog.expandableScenarioIds,
      containsAll(<String>[
        SuroyReplayScenarioCatalog.lostKeyId,
        SuroyReplayScenarioCatalog.holdGroundId,
        SuroyReplayScenarioCatalog.survivalId,
        SuroyReplayScenarioCatalog.defenseId,
        SuroyReplayScenarioCatalog.escapeId,
        SuroyReplayScenarioCatalog.ritualDisruptionId,
      ]),
    );
  });
}
