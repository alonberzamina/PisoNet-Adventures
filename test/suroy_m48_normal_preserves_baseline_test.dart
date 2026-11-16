import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';

void main() {
  test('M48 normal difficulty preserves current Suroy combat baseline', () {
    const normal = SuroyEncounterDifficultyCatalog.normal;

    expect(normal.nakaugatHealPerRound, 8);
    expect(normal.gabaDamagePercent, 100);
    expect(normal.scaleGabaDamage(10), 10);
    expect(normal.scaleGabaDamage(20), 20);
    expect(normal.adjustedWaveCount(2), 2);
    expect(normal.adjustedRequiredRounds(3), 3);
  });
}
