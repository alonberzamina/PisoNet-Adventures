import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_journey_resume.dart';

void main() {
  test('M16 stale checkpoint repair preserves story progress', () {
    const campaign = SuroyCampaignState(
      campaignId: 'story',
      currentChapterId: 'chapter_17',
      currentStoryNodeId: 'gold_coin',
      completedStoryNodeIds: <String>{'n1', 'n2'},
      storyFlags: <String>{'knows_tribute'},
      activeCheckpointId: 'broken_checkpoint',
    );

    final repaired =
        SuroyJourneyResumeSnapshot.clearStaleCheckpoint(campaign);

    expect(repaired.activeCheckpointId, isNull);
    expect(repaired.currentChapterId, campaign.currentChapterId);
    expect(repaired.currentStoryNodeId, campaign.currentStoryNodeId);
    expect(repaired.completedStoryNodeIds, campaign.completedStoryNodeIds);
    expect(repaired.storyFlags, campaign.storyFlags);
  });
}
