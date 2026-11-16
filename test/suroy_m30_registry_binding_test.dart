import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_definition.dart';

void main() {
  test('M30 chapter 2 Story node resolves the authored Search objective', () {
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
    expect(binding.objective.source, SuroyObjectiveSource.book1Story);
    expect(binding.objective.possibleItemHexes, hasLength(4));
    expect(binding.objective.extractionHex, 27);
  });
}
