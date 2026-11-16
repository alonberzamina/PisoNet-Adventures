import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_story_objective_runtime_controller.dart';

void main() {
  test('M32 Search emits pressure signal when the item is found', () {
    const definition = SuroyBook1StoryObjectiveRegistry.firstSearchObjective;
    const runtime = SuroyStoryObjectiveRuntimeController();

    final state = runtime.begin(definition, seed: 32);
    final itemHex = state.itemHexes.values.single;

    final result = runtime.interactAtHex(
      definition: definition,
      state: state,
      currentHex: itemHex,
    );

    expect(
      result.pressureTrigger,
      SuroyObjectivePressureTrigger.onItemFound,
    );
    expect(result.pressureSequence, 1);
  });
}
