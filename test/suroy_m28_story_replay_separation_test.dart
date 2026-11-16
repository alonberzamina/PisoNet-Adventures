import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_catalog.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_completion_bridge.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_engine.dart';

void main() {
  test('M28 Story completion may grant story flag while replay grants no story flag', () {
    const engine = SuroyObjectiveEngine();
    const bridge = SuroyObjectiveCompletionBridge();

    const story = SuroyBook1ObjectiveCatalog.holdGroundSample;
    var storyState = engine.begin(story);
    for (var i = 0; i < 3; i++) {
      storyState = engine.advanceRound(
        story,
        storyState,
        playerHoldingRequiredHex: true,
      );
    }
    final storyResult = bridge.resolve(story, storyState);

    expect(storyResult.storyFlags, contains('book1.hold_ground_complete'));
    expect(storyResult.scoreEligible, isFalse);

    const replay = SuroyBook1ObjectiveCatalog.replaySearchSample;
    final replayState = engine.begin(replay);
    final replayResult = bridge.resolve(replay, replayState);

    expect(replayResult.storyFlags, isEmpty);
    expect(replayResult.scoreEligible, isTrue);
  });
}
