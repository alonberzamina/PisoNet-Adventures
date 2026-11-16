import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_story_objective_campaign_bridge.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_story_objective_runtime_controller.dart';

void main() {
  test('M30 authored Search finds item, extracts, and commits Story flag safely', () {
    const campaign = SuroyCampaignState(
      campaignId: 'book1',
      currentChapterId: SuroyBook1StoryObjectiveRegistry.firstSearchChapterId,
      currentStoryNodeId:
          SuroyBook1StoryObjectiveRegistry.firstSearchStoryNodeId,
      consumedCoinIds: <String>{'historical_consumed_coin'},
    );

    const registry = SuroyBook1StoryObjectiveRegistry();
    final binding = registry.resolve(campaign)!;
    const runtime = SuroyStoryObjectiveRuntimeController();

    var state = runtime.begin(binding.objective, seed: 30);
    final itemHex = state.itemHexes.values.single;

    state = runtime.interactAtHex(
      definition: binding.objective,
      state: state,
      currentHex: itemHex,
    ).state;

    state = runtime.interactAtHex(
      definition: binding.objective,
      state: state,
      currentHex: binding.objective.extractionHex!,
    ).state;

    final updated = const SuroyStoryObjectiveCampaignBridge().commit(
      campaign: campaign,
      definition: binding.objective,
      state: state,
    );

    expect(
      updated.storyFlags,
      contains(SuroyBook1StoryObjectiveRegistry.firstSearchCompleteFlag),
    );
    expect(updated.consumedCoinIds, campaign.consumedCoinIds);
  });
}
