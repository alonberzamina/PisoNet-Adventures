import '../data/suroy_book1_endgame_runtime_state_codec.dart';
import '../pve/domain/suroy_player_being.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import 'suroy_book1_endgame_phase.dart';
import 'suroy_book1_endgame_resume_projection.dart';
import 'suroy_campaign_state.dart';
import 'suroy_exploration_state.dart';
import 'suroy_kapre_defeat_progress.dart';

class SuroyBook1KapreDefeatCinematic {
  const SuroyBook1KapreDefeatCinematic({
    required this.campaign,
    required this.party,
    required this.runtime,
  });

  final SuroyCampaignState campaign;
  final SuroyPlayerPartyState party;
  final SuroyBook1EndgameDecodedRuntimeState runtime;
}

/// Pure Chapter 17 post-Sirena -> Kapre defeat scene transition.
///
/// Entering the scene preserves all reached owners. The final dialogue first
/// persists an armed ambush cursor. Only after the visible water-blast impact
/// does completion mark Kapre defeated and consume the one-shot. No combat
/// action, round, cooldown, position, fog, wave, or hostile owner is advanced.
class SuroyBook1KapreDefeatCinematicFactory {
  const SuroyBook1KapreDefeatCinematicFactory();

  static const sourcePhase =
      SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated;
  static const phase = SuroyBook1EndgamePhase.ch17KapreDefeatCinematic;
  static const oneShotId = 'ch17.cinematic.kapre_defeat';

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

  bool _cleanCourt(SuroyBook1EndgameDecodedRuntimeState state) =>
      state.objective == null &&
      state.pveRuntime!.activeEnemies.isEmpty &&
      state.pveRuntime!.book1Bosses.isEmpty;

  bool _hasAuthoredParty(
    SuroyPlayerPartyState party, {
    required bool kapreDefeated,
  }) {
    final byKind = <SuroyPlayerBeingKind, List<SuroyPlayerBeing>>{};
    for (final being in party.beings.values) {
      byKind.putIfAbsent(being.kind, () => <SuroyPlayerBeing>[]).add(being);
    }
    const requiredKinds = <SuroyPlayerBeingKind>{
      SuroyPlayerBeingKind.aswang,
      SuroyPlayerBeingKind.tikbalang,
      SuroyPlayerBeingKind.duwende,
      SuroyPlayerBeingKind.kapre,
    };
    if (!byKind.keys.toSet().containsAll(requiredKinds) ||
        requiredKinds.any((kind) => byKind[kind]!.length != 1)) {
      return false;
    }
    final kapre = byKind[SuroyPlayerBeingKind.kapre]!.single;
    final trioActive = <SuroyPlayerBeingKind>{
      SuroyPlayerBeingKind.aswang,
      SuroyPlayerBeingKind.tikbalang,
      SuroyPlayerBeingKind.duwende,
    }.every((kind) => byKind[kind]!.single.isActive);
    return trioActive &&
        (kapreDefeated
            ? !kapre.isActive && kapre.hp == 0
            : kapre.isActive && kapre.hp > 0);
  }

  bool canEnter({
    required SuroyPlayerPartyState party,
    required SuroyBook1EndgameDecodedRuntimeState reached,
  }) =>
      reached.canonicalPhaseId == sourcePhase.name &&
      reached.mapId == SuroyBook1MapIds.siquijor &&
      reached.traySignature.isNotEmpty &&
      hasCompleteOwners(reached) &&
      _cleanCourt(reached) &&
      !reached.consumedOneShotIds.contains(oneShotId) &&
      _hasAuthoredParty(party, kapreDefeated: false);

  bool acceptsResume(
    SuroyBook1EndgameDecodedRuntimeState state, {
    required String traySignature,
  }) =>
      traySignature.isNotEmpty &&
      state.traySignature == traySignature &&
      state.canonicalPhaseId == phase.name &&
      state.mapId == SuroyBook1MapIds.siquijor &&
      hasCompleteOwners(state) &&
      _cleanCourt(state);

  SuroyBook1KapreDefeatCinematic prepare({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required SuroyBook1EndgameDecodedRuntimeState reached,
  }) {
    if (const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) !=
            sourcePhase ||
        !canEnter(party: party, reached: reached)) {
      throw StateError('A complete post-Sirena checkpoint is required.');
    }
    final nextCampaign = const SuroyKapreDefeatProgress().stamp(
      const SuroyBook1EndgameResumeProjection().projectCampaignForResume(
        const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
          campaign: campaign,
          phase: phase,
        ),
      )!,
    );
    return SuroyBook1KapreDefeatCinematic(
      campaign: nextCampaign,
      party: party,
      runtime: _copyRuntime(
        reached,
        consumedOneShotIds: reached.consumedOneShotIds,
      ),
    );
  }

  SuroyBook1KapreDefeatCinematic complete({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required SuroyBook1EndgameDecodedRuntimeState reached,
  }) {
    if (const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) !=
            phase ||
        !acceptsResume(reached, traySignature: reached.traySignature) ||
        reached.consumedOneShotIds.contains(oneShotId) ||
        !_hasAuthoredParty(party, kapreDefeated: false)) {
      throw StateError('An incomplete Kapre defeat scene is required.');
    }
    final progress = SuroyKapreDefeatProgress.read(campaign);
    if (!progress.ambushArmed) {
      throw StateError('The Kapre water-blast ambush is not armed.');
    }
    final kapre = party.beings.values.singleWhere(
      (being) => being.kind == SuroyPlayerBeingKind.kapre,
    );
    final defeatedParty = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        ...party.beings,
        kapre.runtimeId: kapre.copyWith(
          hp: 0,
          status: SuroyPlayerBeingStatus.defeated,
        ),
      },
      nextOrdinal: party.nextOrdinal,
    );
    final completedProgress = progress.advance();
    return SuroyBook1KapreDefeatCinematic(
      campaign: completedProgress.stamp(campaign),
      party: defeatedParty,
      runtime: _copyRuntime(
        reached,
        consumedOneShotIds: <String>{
          ...reached.consumedOneShotIds,
          oneShotId,
        },
      ),
    );
  }

  bool isComplete({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required SuroyBook1EndgameDecodedRuntimeState runtime,
  }) {
    try {
      return SuroyKapreDefeatProgress.read(campaign).complete &&
          runtime.consumedOneShotIds.contains(oneShotId) &&
          _hasAuthoredParty(party, kapreDefeated: true);
    } on FormatException {
      return false;
    }
  }

  SuroyBook1EndgameDecodedRuntimeState _copyRuntime(
    SuroyBook1EndgameDecodedRuntimeState reached, {
    required Set<String> consumedOneShotIds,
  }) =>
      SuroyBook1EndgameDecodedRuntimeState(
        canonicalPhaseId: phase.name,
        mapId: reached.mapId,
        traySignature: reached.traySignature,
        objective: null,
        pressure: reached.pressure,
        pveRuntime: reached.pveRuntime,
        combatTurn: reached.combatTurn,
        pveStatus: reached.pveStatus,
        book1BossSkill: reached.book1BossSkill,
        aswangSkill: reached.aswangSkill,
        tikbalangSkill: reached.tikbalangSkill,
        kapreSkill: reached.kapreSkill,
        playerManananggalSkill: reached.playerManananggalSkill,
        sirenaSkill: reached.sirenaSkill,
        duwendeSkill: reached.duwendeSkill,
        endgameActionsRemaining: reached.endgameActionsRemaining,
        consumedOneShotIds: Set<String>.unmodifiable(consumedOneShotIds),
      );
}
