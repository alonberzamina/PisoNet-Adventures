import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M56 replay difficulty changes wave composition count', () {
    final easy =
        SuroyReplayScenarioCatalog.lostKey(difficulty: SuroyEncounterDifficulty.easy);
    final normal =
        SuroyReplayScenarioCatalog.lostKey(difficulty: SuroyEncounterDifficulty.normal);
    final hard =
        SuroyReplayScenarioCatalog.lostKey(difficulty: SuroyEncounterDifficulty.hard);

    expect(easy.pressure.waves.length, 2);
    expect(normal.pressure.waves.length, 3);
    expect(hard.pressure.waves.length, 4);
  });
}
