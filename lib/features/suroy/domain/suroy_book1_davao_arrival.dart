import '../court/domain/suroy_court_3x10_foundation.dart';
import '../data/suroy_book1_endgame_runtime_state_codec.dart';
import '../objectives/domain/suroy_book1_endgame_davao_profile.dart';
import '../objectives/domain/suroy_objective_definition.dart';
import '../objectives/domain/suroy_objective_pressure_engine.dart';
import '../objectives/domain/suroy_story_objective_runtime_controller.dart';
import '../pve/domain/suroy_aswang_skill_state.dart';
import '../pve/domain/suroy_book1_boss_skill_state.dart';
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
import 'suroy_campaign_state.dart';
import 'suroy_exploration_state.dart';
import 'suroy_fog_of_war.dart';

/// Detached handoff to the same Story Court, never an encounter engine.
class SuroyBook1DavaoArrival {
  const SuroyBook1DavaoArrival({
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
class SuroyBook1DavaoArrivalFactory {
  const SuroyBook1DavaoArrivalFactory();

  static const phase = SuroyBook1EndgamePhase.ch16DavaoArrival;
  static const oneShotId = 'ch16.teleport.siquijor_to_davao';

  SuroyPlayerPartyState relocate(SuroyPlayerPartyState party) {
    final anchors = <SuroyPlayerBeingKind, int>{
      SuroyPlayerBeingKind.aswang: SuroyBook1EndgameDavaoProfile.aswangStartHex,
      SuroyPlayerBeingKind.duwende: SuroyBook1EndgameDavaoProfile.duwendeStartHex,
      SuroyPlayerBeingKind.tikbalang: SuroyBook1EndgameDavaoProfile.tikbalangStartHex,
      SuroyPlayerBeingKind.kapre: SuroyBook1EndgameDavaoProfile.kapreAnchorHex,
    };
    if (!anchors.keys.every((kind) => party.beings.values.any((b) => b.kind == kind))) {
      throw StateError('The Chapter 16 party is incomplete.');
    }
    final next = SuroyPlayerPartyState(
      nextOrdinal: party.nextOrdinal,
      beings: <String, SuroyPlayerBeing>{
        for (final entry in party.beings.entries)
          entry.key: anchors.containsKey(entry.value.kind)
              ? entry.value.copyWith(hex: anchors[entry.value.kind])
              : entry.value,
      },
    );
    final occupied = <int>{};
    for (final being in next.activeBeings) {
      for (final hex in being.occupiedHexes) {
        if (hex < 0 || hex >= SuroyCourt3x10Foundation.hexCount || !occupied.add(hex)) {
          throw StateError('Davao landing formation is occupied.');
        }
      }
    }
    return next;
  }

  SuroyMapExplorationState openingMap() => SuroyMapExplorationState(
    mapId: SuroyBook1MapIds.davao,
    currentHex: SuroyBook1EndgameDavaoProfile.kapreAnchorHex,
    discoveredHexes: <int>{
      SuroyBook1EndgameDavaoProfile.aswangStartHex,
      SuroyBook1EndgameDavaoProfile.kapreAnchorHex,
      SuroyBook1EndgameDavaoProfile.duwendeStartHex,
      SuroyBook1EndgameDavaoProfile.tikbalangStartHex,
      ...const SuroyHexVisibilityService().visibleWithin(
        originHex: SuroyBook1EndgameDavaoProfile.kapreAnchorHex,
        radius: 1,
        adjacency: <int, Set<int>>{
          for (var hex = 0; hex < SuroyCourt3x10Foundation.hexCount; hex++)
            hex: SuroyCourt3x10Foundation.adjacentHexes(hex),
        },
      ),
    },
  );

  /// Also used by the existing Davao Opening QA within its authored seed.
  SuroyBook1EndgameDecodedRuntimeState freshRuntime({
    required SuroyPlayerPartyState party,
    required String traySignature,
    required SuroyObjectiveDefinition objective,
    int objectiveSeed = 1,
    Set<String> consumedOneShotIds = const <String>{},
  }) => SuroyBook1EndgameDecodedRuntimeState(
    canonicalPhaseId: phase.name,
    mapId: SuroyBook1MapIds.davao,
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

  SuroyBook1DavaoArrival prepare({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required SuroyBook1ExplorationState exploration,
    required String traySignature,
    required SuroyObjectiveDefinition objective,
    required Set<String> consumedOneShotIds,
    int objectiveSeed = 1,
  }) {
    if (const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) !=
        SuroyBook1EndgamePhase.ch16SiquijorPreTeleport) {
      throw StateError('Davao departure requires the Siquijor pre-teleport checkpoint.');
    }
    if (traySignature.isEmpty || consumedOneShotIds.contains(oneShotId)) {
      throw StateError('Davao departure identity is unavailable or already consumed.');
    }
    final relocated = relocate(party);
    final nextCampaign = const SuroyBook1EndgameResumeProjection().projectCampaignForResume(
      const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
        campaign: campaign,
        phase: phase,
      ),
    )!;
    return SuroyBook1DavaoArrival(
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
