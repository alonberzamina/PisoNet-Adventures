import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_definition.dart';

void main() {
  test('M31 preserves the M30 Search / Retrieval Story binding', () {
    const campaign = SuroyCampaignState(
      campaignId: 'book1',
      currentChapterId: SuroyBook1StoryObjectiveRegistry.firstSearchChapterId,
      currentStoryNodeId:
          SuroyBook1StoryObjectiveRegistry.firstSearchStoryNodeId,
    );

    final binding =
        const SuroyBook1StoryObjectiveRegistry().resolve(campaign);

    expect(binding, isNotNull);
    expect(binding!.objective.kind, SuroyObjectiveKind.searchRetrieval);
  });
}
