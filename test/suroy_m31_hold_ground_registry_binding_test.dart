import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_definition.dart';

void main() {
  test('M31 prototype Story node resolves Hold Ground objective', () {
    const campaign = SuroyCampaignState(
      campaignId: 'book1',
      currentChapterId:
          SuroyBook1StoryObjectiveRegistry.firstHoldGroundChapterId,
      currentStoryNodeId:
          SuroyBook1StoryObjectiveRegistry.firstHoldGroundStoryNodeId,
    );

    final binding =
        const SuroyBook1StoryObjectiveRegistry().resolve(campaign);

    expect(binding, isNotNull);
    expect(binding!.objective.kind, SuroyObjectiveKind.holdGround);
    expect(binding.objective.source, SuroyObjectiveSource.book1Story);
    expect(binding.objective.holdHexes, <int>{12, 13, 15});
    expect(binding.objective.holdRounds, 3);
  });
}
