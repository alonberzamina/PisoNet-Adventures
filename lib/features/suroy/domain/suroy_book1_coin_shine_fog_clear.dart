import '../court/domain/suroy_court_3x10_foundation.dart';
import '../data/suroy_book1_endgame_runtime_state_codec.dart';
import '../pve/domain/suroy_player_being.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import 'suroy_book1_endgame_phase.dart';
import 'suroy_book1_endgame_resume_projection.dart';
import 'suroy_book1_trio_last_stand.dart';
import 'suroy_campaign_state.dart';
import 'suroy_exploration_state.dart';

class SuroyBook1CoinShineFogClear {
  const SuroyBook1CoinShineFogClear({
    required this.campaign,
    required this.party,
    required this.runtime,
    required this.exploration,
  });

  final SuroyCampaignState campaign;
  final SuroyPlayerPartyState party;
  final SuroyBook1EndgameDecodedRuntimeState runtime;
  final SuroyBook1ExplorationState exploration;
}

/// Chapter 18's Court-native Coin response after the trio Last Stand.
///
/// Entry arms the destination phase without consuming the one-shot. Completion
/// consumes that existing runtime owner and permanently discovers the authored
/// Siquijor Court. Party, combat, pressure, cooldown and hostile owners are
/// preserved exactly; the later GABA/Bakunawa reveal remains a separate phase.
class SuroyBook1CoinShineFogClearFactory {
  const SuroyBook1CoinShineFogClearFactory();

  static const sourcePhase =
      SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand;
  static const phase =
      SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic;
  static const oneShotId = 'ch18.cinematic.coin_shine_fog_clear';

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

  bool _hasAuthoredParty(SuroyPlayerPartyState party) {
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
    return !kapre.isActive && kapre.hp == 0;
  }

  bool canEnter({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required SuroyBook1EndgameDecodedRuntimeState reached,
  }) =>
      const SuroyBook1TrioLastStandFactory().isComplete(
        campaign: campaign,
        party: party,
        runtime: reached,
      ) &&
      !reached.consumedOneShotIds.contains(oneShotId) &&
      _hasAuthoredParty(party);

  bool acceptsResume(
    SuroyBook1EndgameDecodedRuntimeState state, {
    required String traySignature,
  }) =>
      traySignature.isNotEmpty &&
      state.traySignature == traySignature &&
      state.canonicalPhaseId == phase.name &&
      state.mapId == SuroyBook1MapIds.siquijor &&
      state.objective == null &&
      hasCompleteOwners(state) &&
      state.pveRuntime!.activeBook1Bosses.isEmpty;

  SuroyBook1CoinShineFogClear prepare({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required SuroyBook1EndgameDecodedRuntimeState reached,
    required SuroyBook1ExplorationState exploration,
  }) {
    if (!canEnter(campaign: campaign, party: party, reached: reached)) {
      throw StateError('A completed trio Last Stand is required.');
    }
    final nextCampaign =
        const SuroyBook1EndgameResumeProjection().projectCampaignForResume(
      const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
        campaign: campaign,
        phase: phase,
      ),
    )!;
    return SuroyBook1CoinShineFogClear(
      campaign: nextCampaign,
      party: party,
      runtime: _copyRuntime(
        reached,
        consumedOneShotIds: reached.consumedOneShotIds,
      ),
      exploration: exploration,
    );
  }

  SuroyBook1CoinShineFogClear complete({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required SuroyBook1EndgameDecodedRuntimeState reached,
    required SuroyBook1ExplorationState exploration,
  }) {
    if (const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) !=
            phase ||
        !acceptsResume(reached, traySignature: reached.traySignature) ||
        reached.consumedOneShotIds.contains(oneShotId) ||
        !_hasAuthoredParty(party)) {
      throw StateError('An armed Coin Shine scene is required.');
    }
    final map = exploration.forMap(SuroyBook1MapIds.siquijor).discover(
          Iterable<int>.generate(SuroyCourt3x10Foundation.hexCount),
        );
    return SuroyBook1CoinShineFogClear(
      campaign: campaign,
      party: party,
      runtime: _copyRuntime(
        reached,
        consumedOneShotIds: <String>{
          ...reached.consumedOneShotIds,
          oneShotId,
        },
      ),
      exploration: exploration.updateMap(map),
    );
  }

  bool isComplete({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required SuroyBook1EndgameDecodedRuntimeState runtime,
    required SuroyBook1ExplorationState exploration,
  }) {
    final discovered = exploration
        .forMap(SuroyBook1MapIds.siquijor)
        .discoveredHexes;
    return const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) ==
            phase &&
        acceptsResume(runtime, traySignature: runtime.traySignature) &&
        _hasAuthoredParty(party) &&
        runtime.consumedOneShotIds.contains(oneShotId) &&
        Iterable<int>.generate(SuroyCourt3x10Foundation.hexCount)
            .every(discovered.contains);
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
