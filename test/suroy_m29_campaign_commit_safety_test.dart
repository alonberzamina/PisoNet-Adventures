import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_catalog.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_story_objective_campaign_bridge.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_story_objective_runtime_controller.dart';

void main() {
  test('M29 Story objective commit adds flag but never changes consumed Coins', () {
    const campaign = SuroyCampaignState(
      campaignId: 'book1',
      currentChapterId: 'chapter_test',
      currentStoryNodeId: 'objective_test',
      storyFlags: <String>{'before'},
      consumedCoinIds: <String>{'historical_coin'},
    );
    const definition = SuroyBook1ObjectiveCatalog.holdGroundSample;
    const runtime = SuroyStoryObjectiveRuntimeController();

    var state = runtime.begin(definition);
    for (var i = 0; i < 3; i++) {
      state = runtime.holdPosition(
        definition: definition,
        state: state,
        currentHex: 12,
      ).state;
    }

    final updated = const SuroyStoryObjectiveCampaignBridge().commit(
      campaign: campaign,
      definition: definition,
      state: state,
    );

    expect(updated.storyFlags, contains('book1.hold_ground_complete'));
    expect(updated.consumedCoinIds, campaign.consumedCoinIds);
  });
}
