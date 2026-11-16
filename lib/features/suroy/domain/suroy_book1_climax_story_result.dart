import 'kaptan_endgame_definition.dart';
import 'suroy_bakunawa_final_battle.dart';
import 'suroy_bakunawa_final_battle_runtime.dart';
import 'suroy_book1_endgame_phase.dart';
import 'suroy_campaign_state.dart';
import 'suroy_climax_encounter.dart';
import 'suroy_encounter_state.dart';
import 'suroy_endgame_prototype.dart';
import 'suroy_manifestation.dart';
import 'suroy_post_battle_story.dart';

/// Converts the reached live Bakunawa victory using the existing climax and
/// post-battle Story contracts. No campaign completion or Free Suroy unlock
/// happens until Chapter 20 is completed separately.
class SuroyBook1ClimaxStoryResultFactory {
  const SuroyBook1ClimaxStoryResultFactory();

  SuroyCampaignState commitVictory({
    required SuroyCampaignState campaign,
    required SuroyBakunawaRuntimeState battle,
  }) {
    if (const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) !=
            SuroyBook1EndgamePhase.ch19KaptanTributeCinematic ||
        battle.battle.phase != SuroyBakunawaBattlePhase.victory ||
        battle.battle.holyRainCasts != 2 ||
        !campaign.storyFlags.contains('ch19.kaptan_tribute_committed') ||
        !campaign.consumedCoinIds.contains(
          SuroyEndgamePrototypeIds.goldCoinItemId,
        )) {
      throw StateError('The live climax victory is not ready.');
    }
    const definition = kaptanLeviathanClimaxDefinition;
    final encounter = SuroyEncounterState(
      encounterId: definition.encounterId,
      courtId: SuroyEndgamePrototypeIds.courtId,
      locationId: SuroyEndgamePrototypeIds.locationId,
      phase: SuroyEncounterPhase.climax,
      manifestations: <SuroyManifestation>[
        SuroyManifestation(
          instanceId: definition.heroManifestationInstanceId,
          identity: kaptanEndgameIdentity,
          state: SuroyManifestationState.battleActive,
          currentHex: battle.kaptanHex,
          sourceCoinId: SuroyEndgamePrototypeIds.goldCoinItemId,
        ),
      ],
    );
    const service = SuroyClimaxEncounterService();
    final started = service.begin(
      definition: definition, encounter: encounter,
    );
    if (!started.succeeded || started.session == null) {
      throw StateError('The established climax session could not begin.');
    }
    final resolved = service.resolve(
      definition: definition,
      session: started.session!, encounter: started.encounter,
      resultKind: SuroyClimaxResultKind.victory,
    );
    if (!resolved.succeeded || resolved.session == null) {
      throw StateError('The established climax result could not resolve.');
    }
    final result = const SuroyPostBattleStoryService().commitClimaxResult(
      definition: suroyEndgamePostBattleStoryDefinition,
      campaign: campaign, encounter: resolved.encounter,
      climaxSession: resolved.session!,
    );
    if (!result.succeeded ||
        result.campaign.currentChapterId != 'chapter_20' ||
        result.campaign.campaignCompleted ||
        result.campaign.freeSuroyUnlocked) {
      throw StateError('The Chapter 20 victory handoff was rejected.');
    }
    return result.campaign.copyWith(clearActiveCheckpoint: true);
  }
}
