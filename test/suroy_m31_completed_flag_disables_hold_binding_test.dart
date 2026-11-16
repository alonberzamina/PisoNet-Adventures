import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart';

void main() {
  test('M31 completed Hold Ground flag prevents objective relaunch', () {
    const campaign = SuroyCampaignState(
      campaignId: 'book1',
      currentChapterId:
          SuroyBook1StoryObjectiveRegistry.firstHoldGroundChapterId,
      currentStoryNodeId:
          SuroyBook1StoryObjectiveRegistry.firstHoldGroundStoryNodeId,
      storyFlags: <String>{
        SuroyBook1StoryObjectiveRegistry.firstHoldGroundCompleteFlag,
      },
    );

    expect(
      const SuroyBook1StoryObjectiveRegistry().resolve(campaign),
      isNull,
    );
  });
}
