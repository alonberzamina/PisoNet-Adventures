import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_codec.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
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
  test('M7 corrupt checkpoint does not destroy valid permanent campaign', () async {
    const codec = SuroyPersistenceCodec();
    final campaign = campaignFixture();
    SharedPreferences.setMockInitialValues(<String, Object>{
      SuroyPersistenceKeys.campaign: codec.encodeCampaign(campaign),
      SuroyPersistenceKeys.endgameCheckpoint: '{not-json',
    });
    const repository = SuroyPersistenceRepository();
    final restore = await repository.loadForStartup();
    expect(restore.campaign?.campaignId, 'suroy_story');
    expect(restore.endgameCheckpoint, isNull);
    expect(restore.checkpointDiscardReason, 'checkpoint_invalid_json');
  });
}
