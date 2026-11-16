import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';

void main() {
  test('M48 initial Suroy difficulty tuning is centralized and ordered', () {
    expect(SuroyEncounterDifficultyCatalog.easy.nakaugatHealPerRound, 12);
    expect(SuroyEncounterDifficultyCatalog.normal.nakaugatHealPerRound, 8);
    expect(SuroyEncounterDifficultyCatalog.hard.nakaugatHealPerRound, 4);

    expect(SuroyEncounterDifficultyCatalog.easy.gabaDamagePercent, 90);
    expect(SuroyEncounterDifficultyCatalog.normal.gabaDamagePercent, 100);
    expect(SuroyEncounterDifficultyCatalog.hard.gabaDamagePercent, 110);

    expect(
      SuroyEncounterDifficultyCatalog.easy.waveEntryCountDelta,
      0,
    );
    expect(
      SuroyEncounterDifficultyCatalog.hard.objectiveRoundDelta,
      0,
    );
  });
}
