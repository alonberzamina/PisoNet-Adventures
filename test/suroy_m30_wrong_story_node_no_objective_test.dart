import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart';

void main() {
  test('M30 does not inject objective into unrelated Story nodes', () {
    const campaign = SuroyCampaignState(
      campaignId: 'book1',
      currentChapterId: 'chapter_2',
      currentStoryNodeId: 'different_story_node',
    );

    expect(
      const SuroyBook1StoryObjectiveRegistry().resolve(campaign),
      isNull,
    );
  });
}
