import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';

void main() {
  test('M4 checkpoint restore returns independent campaign and encounter collections', () {
    final checkpoint = SuroyEndgameCheckpoint(
      id: 'copy_test',
      campaign: const SuroyCampaignState(
        campaignId: 'story',
        currentChapterId: 'chapter_18',
        currentStoryNodeId: 'tribute',
        storyFlags: <String>{'ready'},
      ),
      encounter: const SuroyEncounterState(
        encounterId: 'endgame',
        courtId: 'court',
        locationId: 'location',
        localStoryFlags: <String>{'local'},
      ),
    );

    final campaignA = checkpoint.restoreCampaign();
    final campaignB = checkpoint.restoreCampaign();
    final encounterA = checkpoint.restoreEncounter();
    final encounterB = checkpoint.restoreEncounter();

    expect(identical(campaignA.storyFlags, campaignB.storyFlags), isFalse);
    expect(identical(encounterA.localStoryFlags, encounterB.localStoryFlags), isFalse);
  });
}
