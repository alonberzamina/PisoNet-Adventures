import '../data/suroy_book1_endgame_runtime_state_codec.dart';
import '../objectives/domain/suroy_book1_endgame_siquijor_profile.dart';
import '../objectives/domain/suroy_objective_engine.dart';
import '../pve/domain/suroy_player_being.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import 'suroy_book1_endgame_phase.dart';
import 'suroy_book1_endgame_resume_projection.dart';
import 'suroy_book1_siquijor_return.dart';
import 'suroy_campaign_state.dart';
import 'suroy_exploration_state.dart';

/// Detached destination preparation. No gameplay engine or storage access.
class SuroyBook1SiquijorSiegeArrival {
  const SuroyBook1SiquijorSiegeArrival._({required this.campaign,
    required this.party, required this.exploration, required this.runtime});
  final SuroyCampaignState campaign;
  final SuroyPlayerPartyState party;
  final SuroyBook1ExplorationState exploration;
  final SuroyBook1EndgameDecodedRuntimeState runtime;
}

class SuroyBook1SiquijorSiegeFactory {
  const SuroyBook1SiquijorSiegeFactory();
  static const phase = SuroyBook1EndgamePhase.ch17SiquijorHoldGround;

  bool hasCompleteOwners(SuroyBook1EndgameDecodedRuntimeState state) =>
      state.pressure != null && state.pveRuntime != null && state.combatTurn != null &&
      state.pveStatus != null && state.book1BossSkill != null &&
      state.aswangSkill != null && state.tikbalangSkill != null &&
      state.kapreSkill != null && state.playerManananggalSkill != null &&
      state.sirenaSkill != null && state.duwendeSkill != null &&
      state.endgameActionsRemaining != null;

  /// Resume never calls prepare, begins an objective or emits a wave.
  bool acceptsResume(SuroyBook1EndgameDecodedRuntimeState state,
      {required String traySignature}) =>
      traySignature.isNotEmpty && state.traySignature == traySignature &&
      state.mapId == SuroyBook1MapIds.siquijor &&
      state.canonicalPhaseId == phase.name && hasCompleteOwners(state) &&
      state.objective?.definitionId == SuroyBook1EndgameSiquijorProfile.objectiveId &&
      state.pveRuntime!.book1Bosses.isEmpty &&
      state.consumedOneShotIds.contains(SuroyBook1SiquijorReturnFactory.oneShotId);

  SuroyBook1SiquijorSiegeArrival prepare({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required SuroyBook1ExplorationState exploration,
    required SuroyBook1EndgameDecodedRuntimeState reached,
    required String traySignature,
  }) {
    if (const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) !=
            SuroyBook1EndgamePhase.ch16SiquijorReturn ||
        reached.canonicalPhaseId != SuroyBook1EndgamePhase.ch16SiquijorReturn.name ||
        reached.mapId != SuroyBook1MapIds.siquijor ||
        traySignature.isEmpty || reached.traySignature != traySignature ||
        !hasCompleteOwners(reached) || reached.objective != null ||
        reached.pressure!.emittedWaveIds.isNotEmpty ||
        reached.pveRuntime!.enemies.isNotEmpty || reached.pveRuntime!.waves.isNotEmpty ||
        reached.pveRuntime!.book1Bosses.isNotEmpty ||
        !reached.consumedOneShotIds.contains(SuroyBook1SiquijorReturnFactory.oneShotId)) {
      throw StateError('A complete reached Siquijor return is required.');
    }
    const requiredKinds = {SuroyPlayerBeingKind.aswang, SuroyPlayerBeingKind.tikbalang,
      SuroyPlayerBeingKind.duwende, SuroyPlayerBeingKind.kapre};
    if (!party.beings.values.map((b) => b.kind).toSet().containsAll(requiredKinds)) {
      throw StateError('The reached Siquijor party is incomplete.');
    }
    final nextCampaign = const SuroyBook1EndgameResumeProjection().projectCampaignForResume(
      const SuroyBook1EndgamePhaseCatalog().stampSavepoint(campaign: campaign, phase: phase))!;
    final runtime = SuroyBook1EndgameDecodedRuntimeState(
      canonicalPhaseId: phase.name, mapId: reached.mapId, traySignature: traySignature,
      objective: const SuroyObjectiveEngine().begin(SuroyBook1EndgameSiquijorProfile.objective)
          .copyWith(round: reached.combatTurn!.round),
      pressure: reached.pressure, pveRuntime: reached.pveRuntime,
      combatTurn: reached.combatTurn, pveStatus: reached.pveStatus,
      book1BossSkill: reached.book1BossSkill, aswangSkill: reached.aswangSkill,
      tikbalangSkill: reached.tikbalangSkill, kapreSkill: reached.kapreSkill,
      playerManananggalSkill: reached.playerManananggalSkill,
      sirenaSkill: reached.sirenaSkill, duwendeSkill: reached.duwendeSkill,
      endgameActionsRemaining: reached.endgameActionsRemaining,
      consumedOneShotIds: Set<String>.unmodifiable(reached.consumedOneShotIds),
    );
    return SuroyBook1SiquijorSiegeArrival._(campaign: nextCampaign, party: party,
      exploration: exploration, runtime: runtime);
  }
}
