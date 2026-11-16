import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_transition_bridge.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';

void main() {
  test('M75 advances authored Davao node to Biringan without ending Book 1', () {
    const bridge = SuroyBook1EndgameTransitionBridge();
    const campaign = SuroyCampaignState(
      campaignId: 'book1',
      currentChapterId: 'chapter_19',
      currentStoryNodeId: 'book1_endgame_davao_hold',
    );

    final next = bridge.advanceCampaign(campaign);

    expect(next.currentChapterId, 'chapter_19');
    expect(next.currentStoryNodeId, 'book1_endgame_biringan_hold');
    expect(
      next.completedStoryNodeIds,
      contains('book1_endgame_davao_hold'),
    );
    expect(next.storyFlags, contains('book1.endgame.davao_hold_complete'));
    expect(next.campaignCompleted, isFalse);
  });
}
