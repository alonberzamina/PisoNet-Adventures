import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_catalog.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_engine.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_story_objective_runtime_controller.dart';

void main() {
  test('M29 Hold Position progresses only from authored hold ground', () {
    const runtime = SuroyStoryObjectiveRuntimeController();
    const definition = SuroyBook1ObjectiveCatalog.holdGroundSample;
    var state = runtime.begin(definition);

    final outside = runtime.holdPosition(
      definition: definition,
      state: state,
      currentHex: 0,
    );
    expect(outside.state.heldRounds, 0);

    state = runtime.holdPosition(
      definition: definition,
      state: state,
      currentHex: 12,
    ).state;
    expect(state.heldRounds, 1);
    expect(state.status, SuroyObjectiveStatus.active);
  });
}
