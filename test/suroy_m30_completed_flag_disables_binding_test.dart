import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart';

void main() {
  test('M30 completed Story flag prevents objective from relaunching', () {
    const campaign = SuroyCampaignState(
      campaignId: 'book1',
      currentChapterId: SuroyBook1StoryObjectiveRegistry.firstSearchChapterId,
      currentStoryNodeId:
          SuroyBook1StoryObjectiveRegistry.firstSearchStoryNodeId,
      storyFlags: <String>{
        SuroyBook1StoryObjectiveRegistry.firstSearchCompleteFlag,
      },
    );

    final binding =
        const SuroyBook1StoryObjectiveRegistry().resolve(campaign);

    expect(binding, isNull);
  });
}
