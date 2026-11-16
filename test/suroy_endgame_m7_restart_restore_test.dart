import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_prototype.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manifestation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';

SuroyCampaignState campaignFixture({
  bool completed = false,
  bool freeSuroy = false,
  String? checkpointId = 'endgame_pre_tribute',
}) => SuroyCampaignState(
  campaignId: 'suroy_story',
  currentChapterId: completed ? 'epilogue' : 'chapter_18',
  currentStoryNodeId: completed ? 'epilogue_ready' : 'tribute_choice',
  completedStoryNodeIds: completed ? const {'chapter_19_kaptan_climax', 'chapter_20_aftermath'} : const {'chapter_17_gold_coin'},
  storyFlags: completed ? const {'campaign_complete', 'free_suroy_unlocked', 'epilogue_ready'} : const {'kaptan_tribute_ready'},
  unlockedCourtIds: const {'court15'},
  inventoryItemIds: const {'gold_coin_kaptan'},
  consumedCoinIds: const {'aswang_coin'},
  freeSuroyUnlocked: freeSuroy,
  campaignCompleted: completed,
  epilogueReady: completed,
  activeCheckpointId: checkpointId,
  endgameResult: completed ? 'leviathan_defeated' : null,
);

SuroyEncounterState encounterFixture() => const SuroyEncounterState(
  encounterId: 'leviathan_endgame',
  courtId: 'court_endgame_prototype',
  locationId: 'leviathan_climax',
  phase: SuroyEncounterPhase.tributeAvailable,
  manifestations: <SuroyManifestation>[
    SuroyManifestation(
      instanceId: 'endgame_aswang_01',
      identity: SuroyBeingIdentity(
        beingId: 'aswang',
        manifestationIdentityId: 'aswang_story_manifestation',
        gameplayIdentityId: 'aswang_suroy_gameplay',
        storyIdentityId: 'story_aswang',
      ),
      state: SuroyManifestationState.battleActive,
      currentHex: 12,
      sourceCoinId: 'aswang_coin',
      affinities: <AffinityType>{AffinityType.village, AffinityType.forest},
    ),
  ],
  activeLocationAffinities: <AffinityType>{AffinityType.coast},
  localStoryFlags: {'storm_active'},
  availableItemIds: {'gold_coin_kaptan'},
  karma: 9,
  gaba: 2,
);

void main() {
  test('M7 restart resumes authoritative pre-Tribute checkpoint', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const repository = SuroyPersistenceRepository();
    final campaign = campaignFixture();
    final checkpoint = SuroyEndgameCheckpoint(
      id: 'endgame_pre_tribute', campaign: campaign, encounter: encounterFixture());
    await repository.saveCampaign(campaign);
    await repository.saveEndgameCheckpoint(checkpoint);

    // A fresh repository instance represents an app process restart.
    const restartedRepository = SuroyPersistenceRepository();
    final restored = await restartedRepository.loadForStartup();
    expect(restored.canResumeEndgame, isTrue);
    expect(restored.endgameCheckpoint?.encounter.phase,
        SuroyEncounterPhase.tributeAvailable);
    expect(restored.endgameCheckpoint?.encounter.manifestations.single.state,
        SuroyManifestationState.battleActive);
  });
}
