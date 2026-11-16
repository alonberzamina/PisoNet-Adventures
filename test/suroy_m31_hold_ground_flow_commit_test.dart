import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_engine.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_story_objective_campaign_bridge.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_story_objective_runtime_controller.dart';

void main() {
  test('M31 Hold Ground completes after three held rounds and commits safely', () {
    const campaign = SuroyCampaignState(
      campaignId: 'book1',
      currentChapterId:
          SuroyBook1StoryObjectiveRegistry.firstHoldGroundChapterId,
      currentStoryNodeId:
          SuroyBook1StoryObjectiveRegistry.firstHoldGroundStoryNodeId,
      consumedCoinIds: <String>{'historical_consumed_coin'},
    );

    const registry = SuroyBook1StoryObjectiveRegistry();
    final binding = registry.resolve(campaign)!;
    const runtime = SuroyStoryObjectiveRuntimeController();

    var state = runtime.begin(binding.objective);

    for (var i = 0; i < 2; i++) {
      state = runtime.holdPosition(
        definition: binding.objective,
        state: state,
        currentHex: 12,
      ).state;
      expect(state.status, SuroyObjectiveStatus.active);
    }

    state = runtime.holdPosition(
      definition: binding.objective,
      state: state,
      currentHex: 12,
    ).state;

    expect(state.status, SuroyObjectiveStatus.completed);

    final updated = const SuroyStoryObjectiveCampaignBridge().commit(
      campaign: campaign,
      definition: binding.objective,
      state: state,
    );

    expect(
      updated.storyFlags,
      contains(SuroyBook1StoryObjectiveRegistry.firstHoldGroundCompleteFlag),
    );
    expect(updated.consumedCoinIds, campaign.consumedCoinIds);
  });
}
