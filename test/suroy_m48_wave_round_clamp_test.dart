import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';

void main() {
  test('M48 authored reductions never erase required waves or positive rounds', () {
    const modifiers = SuroyEncounterCombatModifiers(
      nakaugatHealPerRound: 8,
      gabaDamagePercent: 100,
      waveEntryCountDelta: -99,
      objectiveRoundDelta: -99,
    );

    expect(modifiers.adjustedWaveCount(3), 1);
    expect(modifiers.adjustedRequiredRounds(3), 1);
    expect(modifiers.adjustedWaveCount(0), 0);
    expect(modifiers.adjustedRequiredRounds(0), 0);
  });
}
