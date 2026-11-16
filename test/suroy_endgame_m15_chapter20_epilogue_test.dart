import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_story_entry.dart';

void main() {
  test('M15 routes persisted Chapter 20 before attempting checkpoint replay', () {
    const campaign = SuroyCampaignState(
      campaignId: 'suroy_story',
      currentChapterId: 'chapter_20',
      currentStoryNodeId: 'chapter_20_aftermath',
      storyFlags: <String>{'chapter_20_ready'},
      activeCheckpointId: 'endgame_pre_tribute',
      endgameResult: 'leviathan_defeated',
    );

    final decision = const SuroyStoryEntryResolver().resolve(
      const SuroyStartupRestore(
        campaign: campaign,
        endgameCheckpoint: null,
        checkpointDiscardReason: 'checkpoint_missing',
      ),
    );

    expect(decision.kind, SuroyStoryEntryKind.chapter20);
  });

  test('M15 completed campaign routes to Epilogue', () {
    const campaign = SuroyCampaignState(
      campaignId: 'suroy_story',
      currentChapterId: 'epilogue',
      currentStoryNodeId: 'epilogue_ready',
      campaignCompleted: true,
      epilogueReady: true,
      freeSuroyUnlocked: true,
    );

    final decision = const SuroyStoryEntryResolver().resolve(
      const SuroyStartupRestore(
        campaign: campaign,
        endgameCheckpoint: null,
      ),
    );

    expect(decision.kind, SuroyStoryEntryKind.epilogue);
  });
}
