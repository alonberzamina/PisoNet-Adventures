import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_journey_resume.dart';

void main() {
  test('M16 resumes from persisted chapter and story node', () {
    const campaign = SuroyCampaignState(
      campaignId: 'story',
      currentChapterId: 'chapter_12',
      currentStoryNodeId: 'balete_crossing',
      completedStoryNodeIds: <String>{'a', 'b', 'c'},
    );

    final snapshot = SuroyJourneyResumeSnapshot.fromCampaign(
      campaign: campaign,
    );

    expect(snapshot.kind, SuroyJourneyResumeKind.activeJourney);
    expect(snapshot.chapterLabel, 'CHAPTER 12');
    expect(snapshot.storyNodeLabel, 'BALETE CROSSING');
    expect(snapshot.completedNodeCount, 3);
  });

  test('M16 fresh journey preserves the existing Siquijor Chapter 2 entry', () {
    final snapshot = SuroyJourneyResumeSnapshot.fromCampaign(campaign: null);
    expect(snapshot.kind, SuroyJourneyResumeKind.freshJourney);
    expect(snapshot.locationLabel, 'SIQUIJOR');
    expect(snapshot.chapterLabel, 'CHAPTER 2');
  });
}
