import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_catalog.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_story_objective_runtime_controller.dart';

void main() {
  test('M29 search interaction finds authored item then extracts it', () {
    const runtime = SuroyStoryObjectiveRuntimeController();
    const definition = SuroyBook1ObjectiveCatalog.searchSample;

    var state = runtime.begin(definition, seed: 29);
    final itemHex = state.itemHexes.values.single;

    var result = runtime.interactAtHex(
      definition: definition,
      state: state,
      currentHex: itemHex,
    );
    expect(result.kind, SuroyStoryObjectiveActionKind.itemFound);
    state = result.state;

    result = runtime.interactAtHex(
      definition: definition,
      state: state,
      currentHex: definition.extractionHex!,
    );
    expect(result.kind, SuroyStoryObjectiveActionKind.completed);
  });
}
