import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_definition.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';

void main() {
  test('M48 chapter-specific objective round tuning can be authored safely', () {
    const base = SuroyObjectiveDefinition(
      id: 'hold',
      kind: SuroyObjectiveKind.holdGround,
      title: 'Hold',
      source: SuroyObjectiveSource.book1Story,
      holdHexes: <int>{1},
      holdRounds: 3,
      requiredSurvivalRounds: 4,
    );
    const modifiers = SuroyEncounterCombatModifiers(
      nakaugatHealPerRound: 8,
      gabaDamagePercent: 100,
      objectiveRoundDelta: 2,
    );

    final adjusted = modifiers.applyToObjective(base);

    expect(adjusted.holdRounds, 5);
    expect(adjusted.requiredSurvivalRounds, 6);
    expect(adjusted.id, base.id);
    expect(adjusted.holdHexes, base.holdHexes);
  });
}
