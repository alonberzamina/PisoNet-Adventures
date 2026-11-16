import '../data/suroy_book1_endgame_runtime_state_codec.dart';
import '../objectives/domain/suroy_book1_endgame_siege_contract.dart';
import '../pve/domain/suroy_book1_siquijor_sirena_progression.dart';
import '../pve/domain/suroy_player_being.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import '../pve/domain/suroy_pve_runtime.dart';
import 'suroy_book1_endgame_phase.dart';
import 'suroy_book1_endgame_resume_projection.dart';
import 'suroy_campaign_state.dart';
import 'suroy_exploration_state.dart';

class SuroyBook1SiquijorSirenaDefeat {
  const SuroyBook1SiquijorSirenaDefeat({
    required this.campaign,
    required this.party,
    required this.runtime,
  });

  final SuroyCampaignState campaign;
  final SuroyPlayerPartyState party;
  final SuroyBook1EndgameDecodedRuntimeState runtime;
}

/// Builds the resumable Chapter 17 post-Sirena checkpoint from reached combat.
///
/// The factory is detached from storage and animation. It removes only the
/// defeated Sirena body and her phase-local owners while preserving every
/// player Being, cooldown owner, round, action count, wave ledger, and fog.
class SuroyBook1SiquijorSirenaDefeatFactory {
  const SuroyBook1SiquijorSirenaDefeatFactory();

  static const sourcePhase = SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss;
  static const phase = SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated;
  static const runtimeId = SuroyBook1SiquijorSirenaProgression.runtimeId;

  bool hasCompleteOwners(SuroyBook1EndgameDecodedRuntimeState state) =>
      state.pressure != null &&
      state.pveRuntime != null &&
      state.combatTurn != null &&
      state.pveStatus != null &&
      state.book1BossSkill != null &&
      state.aswangSkill != null &&
      state.tikbalangSkill != null &&
      state.kapreSkill != null &&
      state.playerManananggalSkill != null &&
      state.sirenaSkill != null &&
      state.duwendeSkill != null &&
      state.endgameActionsRemaining != null;

  bool canComplete(SuroyBook1EndgameDecodedRuntimeState reached) {
    if (reached.canonicalPhaseId != sourcePhase.name ||
        reached.mapId != SuroyBook1MapIds.siquijor ||
        reached.traySignature.isEmpty ||
        !hasCompleteOwners(reached)) {
      return false;
    }
    final pve = reached.pveRuntime!;
    final boss = pve.book1Bosses[runtimeId];
    return pve.book1Bosses.length == 1 &&
        boss != null &&
        boss.boss == SuroyBook1EndgameBoss.sirena &&
        boss.isDefeated &&
        pve.activeEnemies.isEmpty &&
        pve.activeBook1Bosses.isEmpty &&
        reached.book1BossSkill!.sirenaEncounterByBoss.containsKey(runtimeId);
  }

  bool acceptsResume(
    SuroyBook1EndgameDecodedRuntimeState state, {
    required String traySignature,
  }) =>
      traySignature.isNotEmpty &&
      state.traySignature == traySignature &&
      state.canonicalPhaseId == phase.name &&
      state.mapId == SuroyBook1MapIds.siquijor &&
      hasCompleteOwners(state) &&
      state.objective == null &&
      state.pveRuntime!.activeEnemies.isEmpty &&
      state.pveRuntime!.book1Bosses.isEmpty &&
      !state.book1BossSkill!.sirenaEncounterByBoss.containsKey(runtimeId) &&
      !state.pveStatus!.byEnemyId.containsKey(runtimeId);

  SuroyBook1SiquijorSirenaDefeat prepare({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required SuroyBook1EndgameDecodedRuntimeState reached,
  }) {
    if (const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) !=
            sourcePhase ||
        !canComplete(reached)) {
      throw StateError('A complete defeated Sirena encounter is required.');
    }
    const requiredKinds = <SuroyPlayerBeingKind>{
      SuroyPlayerBeingKind.aswang,
      SuroyPlayerBeingKind.tikbalang,
      SuroyPlayerBeingKind.duwende,
      SuroyPlayerBeingKind.kapre,
    };
    if (!party.beings.values.map((being) => being.kind).toSet().containsAll(
          requiredKinds,
        )) {
      throw StateError('The reached Chapter 17 party is incomplete.');
    }

    final sourcePve = reached.pveRuntime!;
    final postBossPve = SuroyPveRuntimeState(
      enemies: sourcePve.enemies,
      book1Bosses: const {},
      waves: sourcePve.waves,
      completedWaveIds: sourcePve.completedWaveIds,
      nextRuntimeOrdinal: sourcePve.nextRuntimeOrdinal,
    );
    final nextCampaign = const SuroyBook1EndgameResumeProjection()
        .projectCampaignForResume(
      const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
        campaign: campaign,
        phase: phase,
      ),
    )!;
    final runtime = SuroyBook1EndgameDecodedRuntimeState(
      canonicalPhaseId: phase.name,
      mapId: reached.mapId,
      traySignature: reached.traySignature,
      objective: null,
      pressure: reached.pressure,
      pveRuntime: postBossPve,
      combatTurn: reached.combatTurn,
      pveStatus: reached.pveStatus!.withoutEnemy(runtimeId),
      book1BossSkill:
          reached.book1BossSkill!.withoutSirenaEncounter(runtimeId),
      aswangSkill: reached.aswangSkill,
      tikbalangSkill: reached.tikbalangSkill,
      kapreSkill: reached.kapreSkill,
      playerManananggalSkill: reached.playerManananggalSkill,
      sirenaSkill: reached.sirenaSkill,
      duwendeSkill: reached.duwendeSkill,
      endgameActionsRemaining: reached.endgameActionsRemaining,
      consumedOneShotIds:
          Set<String>.unmodifiable(reached.consumedOneShotIds),
    );
    return SuroyBook1SiquijorSirenaDefeat(
      campaign: nextCampaign,
      party: party,
      runtime: runtime,
    );
  }
}
