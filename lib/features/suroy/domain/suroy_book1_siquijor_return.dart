import 'suroy_manananggal_scene_progress.dart';
import '../court/domain/suroy_court_3x10_foundation.dart';
import '../data/suroy_book1_endgame_runtime_state_codec.dart';
import '../objectives/domain/suroy_objective_pressure_engine.dart';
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
class SuroyBook1SiquijorReturn {
  const SuroyBook1SiquijorReturn({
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

/// Reuses Chapter16 Siquijor formation IDs (Aswang5, Duwende2, Tikbalang1, Kapre8).
/// Reached party objects are copied without healing or reviving anyone.
/// Fresh arrival resets phase-local owners as the K.6 contract requires.
/// A resume never calls this factory.
class SuroyBook1SiquijorReturnFactory {
  const SuroyBook1SiquijorReturnFactory();

  static const phase = SuroyBook1EndgamePhase.ch16SiquijorReturn;
  static const oneShotId = 'ch16.teleport.biringan_to_siquijor';

  SuroyPlayerPartyState relocate(SuroyPlayerPartyState party) {
    final anchors = <SuroyPlayerBeingKind, int>{
      SuroyPlayerBeingKind.aswang: 5,
      SuroyPlayerBeingKind.duwende: 2,
      SuroyPlayerBeingKind.tikbalang: 1,
      SuroyPlayerBeingKind.kapre: 8,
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
          throw StateError('Siquijor landing formation is occupied.');
        }
      }
    }
    return next;
  }

  SuroyMapExplorationState openingMap() => SuroyMapExplorationState(
    mapId: SuroyBook1MapIds.siquijor,
    currentHex: 3,
    discoveredHexes: <int>{
      3,
      5,
      8,
      2,
      1,
      ...const SuroyHexVisibilityService().visibleWithin(
        originHex: 3,
        radius: 2,
        adjacency: <int, Set<int>>{
          for (var hex = 0; hex < SuroyCourt3x10Foundation.hexCount; hex++)
            hex: SuroyCourt3x10Foundation.adjacentHexes(hex),
        },
      ),
    },
  );

  /// Return is the Chapter16 endpoint: no objective, waves or active boss.
  SuroyBook1EndgameDecodedRuntimeState freshRuntime({
    required SuroyPlayerPartyState party,
    required String traySignature,
    Set<String> consumedOneShotIds = const <String>{},
  }) => SuroyBook1EndgameDecodedRuntimeState(
    canonicalPhaseId: phase.name,
    mapId: SuroyBook1MapIds.siquijor,
    traySignature: traySignature,
    objective: null,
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

  SuroyBook1SiquijorReturn prepare({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required SuroyBook1ExplorationState exploration,
    required String traySignature,
    required Set<String> consumedOneShotIds,
  }) {
    if (const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) !=
        SuroyBook1EndgamePhase.ch16BiringanManananggalBoss) {
      throw StateError('Return requires the Manananggal checkpoint.');
    }
    if (traySignature.isEmpty || consumedOneShotIds.contains(oneShotId)) {
      throw StateError('Return identity is unavailable or already consumed.');
    }
    if (!SuroyManananggalSceneProgress.read(campaign, introduction: false)!.complete) {
      throw StateError('The Manananggal defeat scene is not complete.');
    }
    return buildReturn(campaign: campaign, party: party, exploration: exploration,
      traySignature: traySignature, consumedOneShotIds: consumedOneShotIds);
  }

  /// Fresh QA and committed Story arrival compose the very same owners.
  SuroyBook1SiquijorReturn buildReturn({
    required SuroyCampaignState campaign, required SuroyPlayerPartyState party,
    required SuroyBook1ExplorationState exploration, required String traySignature,
    required Set<String> consumedOneShotIds,
  }) {
    if (traySignature.isEmpty) throw StateError('Return tray identity is empty.');
    final relocated = relocate(party);
    final nextCampaign = const SuroyBook1EndgameResumeProjection().projectCampaignForResume(
      const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
        campaign: campaign,
        phase: phase,
      ),
    )!;
    return SuroyBook1SiquijorReturn(
      campaign: nextCampaign,
      party: relocated,
      exploration: exploration.updateMap(openingMap()),
      runtime: freshRuntime(
        party: relocated, traySignature: traySignature,
        consumedOneShotIds: <String>{...consumedOneShotIds, oneShotId},
      ),
    );
  }
}
