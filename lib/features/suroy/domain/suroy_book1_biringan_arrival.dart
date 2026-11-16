import '../court/domain/suroy_court_3x10_foundation.dart';
import '../data/suroy_book1_endgame_runtime_state_codec.dart';
import '../objectives/domain/suroy_book1_endgame_biringan_profile.dart';
import '../objectives/domain/suroy_book1_endgame_siege_contract.dart';
import '../objectives/domain/suroy_objective_definition.dart';
import '../objectives/domain/suroy_objective_pressure_engine.dart';
import '../objectives/domain/suroy_story_objective_runtime_controller.dart';
import '../pve/domain/suroy_aswang_skill_state.dart';
import '../pve/domain/suroy_book1_boss_skill_state.dart';
import '../pve/domain/suroy_book1_davao_tiyanak_progression.dart';
import '../pve/domain/suroy_duwende_skill_state.dart';
import '../pve/domain/suroy_kapre_skill_state.dart';
import '../pve/domain/suroy_manananggal_skill_state.dart';
import '../pve/domain/suroy_player_being.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import '../pve/domain/suroy_pve_runtime.dart';
import '../pve/domain/suroy_pve_status_state.dart';
import '../pve/domain/suroy_pve_turn_state.dart';
import '../pve/domain/suroy_sirena_skill_state.dart';
import '../pve/domain/suroy_tikbalang_skill_state.dart';
import 'suroy_book1_endgame_phase.dart';
import 'suroy_book1_endgame_resume_projection.dart';
import 'suroy_book1_endgame_transition_bridge.dart';
import 'suroy_campaign_state.dart';
import 'suroy_exploration_state.dart';
import 'suroy_fog_of_war.dart';

/// Detached handoff to the same Story Court, never an encounter engine.
class SuroyBook1BiringanArrival {
  const SuroyBook1BiringanArrival({
    required this.campaign,
    required this.party,
    required this.exploration,
    required this.runtime,
  });

  final SuroyCampaignState campaign;
  final SuroyPlayerPartyState party;
  final SuroyBook1ExplorationState exploration;
  final SuroyBook1EndgameDecodedRuntimeState runtime;
}

/// Composes existing authored formation, objective and runtime owners.
/// Fresh arrival resets phase-local owners as the K.6 contract requires.
/// A resume never calls this factory.
class SuroyBook1BiringanArrivalFactory {
  const SuroyBook1BiringanArrivalFactory();

  static const phase = SuroyBook1EndgamePhase.ch16BiringanArrival;
  static const oneShotId = 'ch16.teleport.davao_to_biringan';

  bool canDepart({
    required SuroyBook1EndgamePhase? sourcePhase,
    required SuroyPveRuntimeState pve,
    Set<String> consumedOneShotIds = const <String>{},
  }) {
    final boss = pve.book1Bosses[SuroyBook1DavaoTiyanakProgression.runtimeId];
    return !consumedOneShotIds.contains(oneShotId) &&
        sourcePhase == SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss &&
        boss != null && boss.boss == SuroyBook1EndgameBoss.tiyanak &&
        boss.isDefeated && pve.activeEnemies.isEmpty &&
        pve.activeBook1Bosses.isEmpty;
  }

  SuroyPlayerPartyState relocate(SuroyPlayerPartyState party) {
    final trio = const SuroyBook1EndgameTransitionBridge().relocateStoryParty(party);
    // The old bridge only relocated the trio. Kapre uses the same authored
    // destination anchor; copyWith preserves identity, HP and defeated status.
    final next = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        for (final entry in trio.beings.entries)
          entry.key: entry.value.kind == SuroyPlayerBeingKind.kapre
              ? entry.value.copyWith(hex: SuroyBook1EndgameBiringanProfile.kapreAnchorHex)
              : entry.value,
      },
      nextOrdinal: party.nextOrdinal,
    );
    final occupied = <int>{};
    for (final being in next.activeBeings) {
      for (final hex in being.occupiedHexes) {
        if (hex < 0 || hex >= SuroyCourt3x10Foundation.hexCount || !occupied.add(hex)) {
          throw StateError('Biringan landing formation is occupied.');
        }
      }
    }
    return next;
  }

  SuroyMapExplorationState openingMap() => SuroyMapExplorationState(
    mapId: SuroyBook1MapIds.biringan,
    currentHex: SuroyBook1EndgameBiringanProfile.kapreAnchorHex,
    discoveredHexes: <int>{
      ...SuroyBook1EndgameBiringanProfile.initialRevealHexes,
      ...const SuroyHexVisibilityService().visibleWithin(
        originHex: SuroyBook1EndgameBiringanProfile.kapreAnchorHex,
        radius: 1,
        adjacency: <int, Set<int>>{
          for (var hex = 0; hex < SuroyCourt3x10Foundation.hexCount; hex++)
            hex: SuroyCourt3x10Foundation.adjacentHexes(hex),
        },
      ),
    },
  );

  /// Also used by the existing Biringan Opening QA within its authored seed.
  SuroyBook1EndgameDecodedRuntimeState freshRuntime({
    required SuroyPlayerPartyState party,
    required String traySignature,
    required SuroyObjectiveDefinition objective,
    int objectiveSeed = 1,
    Set<String> consumedOneShotIds = const <String>{},
  }) => SuroyBook1EndgameDecodedRuntimeState(
    canonicalPhaseId: phase.name,
    mapId: SuroyBook1MapIds.biringan,
    traySignature: traySignature,
    objective: const SuroyStoryObjectiveRuntimeController().begin(objective, seed: objectiveSeed),
    pressure: const SuroyObjectivePressureState(),
    pveRuntime: const SuroyPveRuntimeState(),
    combatTurn: SuroyPveTurnState.begin(party.activeBeings.map((being) => being.runtimeId)),
    pveStatus: const SuroyPveStatusState(),
    book1BossSkill: const SuroyBook1BossSkillState(),
    aswangSkill: const SuroyAswangSkillState(),
    tikbalangSkill: const SuroyTikbalangSkillState(),
    kapreSkill: const SuroyKapreSkillState(),
    playerManananggalSkill: const SuroyManananggalSkillState(),
    sirenaSkill: const SuroySirenaSkillState(),
    duwendeSkill: const SuroyDuwendeSkillState(),
    endgameActionsRemaining: 5,
    consumedOneShotIds: Set<String>.unmodifiable(consumedOneShotIds),
  );

  SuroyBook1BiringanArrival prepare({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required SuroyBook1ExplorationState exploration,
    required String traySignature,
    required SuroyObjectiveDefinition objective,
    required Set<String> consumedOneShotIds,
    int objectiveSeed = 1,
  }) {
    final relocated = relocate(party);
    final nextCampaign = const SuroyBook1EndgameResumeProjection().projectCampaignForResume(
      const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
        campaign: campaign.copyWith(
          completedStoryNodeIds: <String>{
            ...campaign.completedStoryNodeIds,
            SuroyBook1EndgameTransitionBridge.davaoStoryNodeId,
          },
          storyFlags: <String>{
            ...campaign.storyFlags,
            SuroyBook1EndgameTransitionBridge.davaoCompleteFlag,
          },
        ),
        phase: phase,
      ),
    )!;
    return SuroyBook1BiringanArrival(
      campaign: nextCampaign,
      party: relocated,
      exploration: exploration.updateMap(openingMap()),
      runtime: freshRuntime(
        party: relocated, traySignature: traySignature, objective: objective,
        objectiveSeed: objectiveSeed,
        consumedOneShotIds: <String>{...consumedOneShotIds, oneShotId},
      ),
    );
  }
}
