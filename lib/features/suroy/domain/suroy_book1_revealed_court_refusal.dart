import '../data/suroy_book1_endgame_runtime_state_codec.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import 'suroy_book1_balete_coin_discovery.dart';
import 'suroy_book1_endgame_phase.dart';
import 'suroy_campaign_state.dart';
import 'suroy_exploration_state.dart';
import 'suroy_revealed_court_refusal_progress.dart';

class SuroyBook1RevealedCourtRefusal {
  const SuroyBook1RevealedCourtRefusal({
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

/// Pure K.10.70 Court-dialogue transition.
///
/// It starts only after all four Balete panels are durable, preserves the
/// revealed battlefield, and ends with the Boy's choice unresolved. It never
/// grants or consumes the Coin and never begins Tribute or hostile handoff.
class SuroyBook1RevealedCourtRefusalFactory {
  const SuroyBook1RevealedCourtRefusalFactory();

  static const phase = SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal;
  static const oneShotId = 'ch18.cinematic.revealed_court_refusal';

  bool canPresent({
    required SuroyCampaignState campaign,
    required SuroyBook1EndgameDecodedRuntimeState runtime,
    required SuroyBook1ExplorationState exploration,
  }) {
    if (!const SuroyBook1BaleteCoinDiscoveryFactory().isComplete(
          campaign: campaign,
          runtime: runtime,
          exploration: exploration,
        ) ||
        runtime.consumedOneShotIds.contains(oneShotId)) {
      return false;
    }
    try {
      return !SuroyRevealedCourtRefusalProgress.read(campaign).complete;
    } on FormatException {
      return false;
    }
  }

  SuroyBook1RevealedCourtRefusal advance({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required SuroyBook1EndgameDecodedRuntimeState runtime,
    required SuroyBook1ExplorationState exploration,
  }) {
    if (!canPresent(
      campaign: campaign,
      runtime: runtime,
      exploration: exploration,
    )) {
      throw StateError('An incomplete revealed-Court dialogue is required.');
    }
    final next = SuroyRevealedCourtRefusalProgress.read(campaign).advance();
    return SuroyBook1RevealedCourtRefusal(
      campaign: next.stamp(campaign),
      party: party,
      runtime: next.complete
          ? _copyRuntime(runtime, <String>{
              ...runtime.consumedOneShotIds,
              oneShotId,
            })
          : runtime,
      exploration: exploration,
    );
  }

  bool isComplete({
    required SuroyCampaignState campaign,
    required SuroyBook1EndgameDecodedRuntimeState runtime,
    required SuroyBook1ExplorationState exploration,
  }) {
    try {
      return const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) ==
              phase &&
          const SuroyBook1BaleteCoinDiscoveryFactory().isComplete(
            campaign: campaign,
            runtime: runtime,
            exploration: exploration,
          ) &&
          (SuroyRevealedCourtRefusalProgress.read(campaign).complete ||
              SuroyRevealedCourtRefusalProgress.hasLegacyCompletion(campaign)) &&
          runtime.consumedOneShotIds.contains(oneShotId);
    } on FormatException {
      return false;
    }
  }

  SuroyBook1EndgameDecodedRuntimeState _copyRuntime(
    SuroyBook1EndgameDecodedRuntimeState reached,
    Set<String> consumedOneShotIds,
  ) =>
      SuroyBook1EndgameDecodedRuntimeState(
        canonicalPhaseId: reached.canonicalPhaseId,
        mapId: reached.mapId,
        traySignature: reached.traySignature,
        objective: reached.objective,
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
