import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_definition.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_catalog.dart';

void main() {
  test('M32 pressure does not change Story objective win conditions', () {
    const hold = SuroyBook1StoryObjectiveRegistry.firstHoldGroundObjective;
    const search = SuroyBook1StoryObjectiveRegistry.firstSearchObjective;

    expect(hold.kind, SuroyObjectiveKind.holdGround);
    expect(search.kind, SuroyObjectiveKind.searchRetrieval);
    expect(SuroyBook1ObjectivePressureCatalog.holdGround.waves, isNotEmpty);
    expect(
      SuroyBook1ObjectivePressureCatalog.searchRetrieval.waves,
      isNotEmpty,
    );
  });
}
