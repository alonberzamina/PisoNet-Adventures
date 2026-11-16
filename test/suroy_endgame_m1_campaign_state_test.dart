import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';

void main() {
  test('Suroy Endgame M1 campaign state owns Story Mode progression', () {
    const state = SuroyCampaignState(
      campaignId: 'story_main',
      currentChapterId: 'chapter_17',
      currentStoryNodeId: 'gold_coin_found',
      storyFlags: <String>{'leviathan_approaching'},
      inventoryItemIds: <String>{'gold_coin_kaptan'},
      activeCheckpointId: 'endgame_pre_tribute',
    );

    expect(SuroyCampaignState.schemaVersion, 1);
    expect(
      SuroyCampaignState.persistenceNamespace,
      'pisonet.suroy.campaign.v1',
    );
    expect(state.hasStoryFlag('leviathan_approaching'), isTrue);
    expect(state.hasInventoryItem('gold_coin_kaptan'), isTrue);
    expect(state.freeSuroyUnlocked, isFalse);
  });
}
