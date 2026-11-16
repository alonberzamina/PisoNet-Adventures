import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_story_objective_runtime_controller.dart';

void main() {
  test('M31 Hold Position does not progress outside authored hold hexes', () {
    const definition =
        SuroyBook1StoryObjectiveRegistry.firstHoldGroundObjective;
    const runtime = SuroyStoryObjectiveRuntimeController();

    final state = runtime.begin(definition);
    final result = runtime.holdPosition(
      definition: definition,
      state: state,
      currentHex: 0,
    );

    expect(result.state.heldRounds, 0);
    expect(result.message, contains('objective ground'));
  });
}
