import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_story_objective_runtime_controller.dart';

void main() {
  test('M32 Hold Position emits pressure sequence matching held round', () {
    const definition =
        SuroyBook1StoryObjectiveRegistry.firstHoldGroundObjective;
    const runtime = SuroyStoryObjectiveRuntimeController();

    final state = runtime.begin(definition);
    final result = runtime.holdPosition(
      definition: definition,
      state: state,
      currentHex: 12,
    );

    expect(
      result.pressureTrigger,
      SuroyObjectivePressureTrigger.onHoldProgress,
    );
    expect(result.pressureSequence, 1);
  });
}
