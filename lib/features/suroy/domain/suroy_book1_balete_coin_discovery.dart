import '../data/suroy_book1_endgame_runtime_state_codec.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import 'suroy_balete_coin_discovery_progress.dart';
import 'suroy_book1_alitaptap_battlefield_reveal.dart';
import 'suroy_book1_endgame_phase.dart';
import 'suroy_campaign_state.dart';
import 'suroy_exploration_state.dart';

class SuroyBook1BaleteCoinDiscovery {
  const SuroyBook1BaleteCoinDiscovery({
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

/// Pure K.10.69 four-panel story transition.
///
/// The scene starts only after Nanai's battlefield reveal is durably complete.
/// It preserves every live owner and the fully discovered Siquijor Court. The
/// Gold Kaptan Coin is shown but deliberately is not granted or consumed here.
class SuroyBook1BaleteCoinDiscoveryFactory {
  const SuroyBook1BaleteCoinDiscoveryFactory();

  static const phase = SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal;
  static const oneShotId = 'ch18.cinematic.balete_coin_discovery';

  bool acceptsOwners(SuroyBook1EndgameDecodedRuntimeState state) =>
      const SuroyBook1AlitaptapBattlefieldRevealFactory()
          .acceptsResume(state, traySignature: state.traySignature) &&
      state.consumedOneShotIds.contains(
        SuroyBook1AlitaptapBattlefieldRevealFactory.oneShotId,
      );

  bool hasFullyRevealedCourt(SuroyBook1ExplorationState exploration) {
    final discovered = exploration
        .forMap(SuroyBook1MapIds.siquijor)
        .discoveredHexes;
    return Iterable<int>.generate(30).every(discovered.contains);
  }

  bool canPresent({
    required SuroyCampaignState campaign,
    required SuroyBook1EndgameDecodedRuntimeState runtime,
    required SuroyBook1ExplorationState exploration,
  }) {
    if (const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) !=
            phase ||
        !acceptsOwners(runtime) ||
        !hasFullyRevealedCourt(exploration) ||
        runtime.consumedOneShotIds.contains(oneShotId)) {
      return false;
    }
    try {
      return !SuroyBaleteCoinDiscoveryProgress.read(campaign).complete;
    } on FormatException {
      return false;
    }
  }

  SuroyBook1BaleteCoinDiscovery advance({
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
      throw StateError('An incomplete Balete discovery panel is required.');
    }
    final next = SuroyBaleteCoinDiscoveryProgress.read(campaign).advance();
    return SuroyBook1BaleteCoinDiscovery(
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
      return const SuroyBook1EndgamePhaseCatalog()
                  .phaseForCampaign(campaign) ==
              phase &&
          acceptsOwners(runtime) &&
          hasFullyRevealedCourt(exploration) &&
          SuroyBaleteCoinDiscoveryProgress.read(campaign).complete &&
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
