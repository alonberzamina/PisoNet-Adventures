import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_definition.dart';

void main() {
  test('M28 exposes all approved Suroy objective kinds', () {
    expect(SuroyObjectiveKind.values, containsAll(<SuroyObjectiveKind>[
      SuroyObjectiveKind.holdGround,
      SuroyObjectiveKind.searchRetrieval,
      SuroyObjectiveKind.survival,
      SuroyObjectiveKind.defense,
      SuroyObjectiveKind.escape,
      SuroyObjectiveKind.hunt,
      SuroyObjectiveKind.extermination,
      SuroyObjectiveKind.ritualDisruption,
      SuroyObjectiveKind.bossObjective,
    ]));
  });
}
