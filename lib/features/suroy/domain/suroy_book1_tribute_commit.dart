import '../data/suroy_book1_endgame_runtime_state_codec.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import '../pve/domain/suroy_player_being.dart';
import '../tray/domain/suroy_tray_snapshot.dart';
import 'suroy_book1_endgame_phase.dart';
import 'suroy_book1_endgame_resume_projection.dart';
import 'suroy_book1_tribute_precommit.dart';
import 'suroy_campaign_state.dart';
import 'suroy_endgame_prototype.dart';
import 'suroy_kaptan_coin_tutorial_progress.dart';
import 'suroy_kaptan_tribute_farewell_progress.dart';
import 'suroy_manifestation.dart';
import 'tribute_transaction.dart';

class SuroyBook1TributeCommit {
  const SuroyBook1TributeCommit({
    required this.campaign,
    required this.tray,
    required this.party,
    required this.runtime,
    required this.participantIds,
  });

  final SuroyCampaignState campaign;
  final SuroyTraySnapshot tray;
  final SuroyPlayerPartyState party;
  final SuroyBook1EndgameDecodedRuntimeState runtime;
  final List<String> participantIds;
}

/// Runs the established transaction against a projection of the live party.
/// The source objects are never mutated. The persistence service publishes
/// this whole result or restores all original owners before a retry.
class SuroyBook1TributeCommitFactory {
  const SuroyBook1TributeCommitFactory();

  static const phase = SuroyBook1EndgamePhase.ch19KaptanTributeCinematic;
  static const completionFlag = 'ch19.kaptan_tribute_committed';

  SuroyBook1TributeCommit commit({
    required SuroyCampaignState campaign,
    required SuroyTraySnapshot tray,
    required SuroyPlayerPartyState party,
    required SuroyBook1EndgameDecodedRuntimeState runtime,
  }) {
    final plan = const SuroyBook1TributePrecommitFactory().prepare(
      campaign: campaign, tray: tray, party: party, runtime: runtime,
    );
    const service = TributeTransactionService();
    final transition = service.startTransition(
      transaction: plan.transaction, encounter: plan.encounter,
    );
    if (!transition.succeeded || transition.transaction == null) {
      throw StateError('The trio could not begin Tribute.');
    }
    final result = service.commit(
      transaction: transition.transaction!, encounter: transition.encounter,
    );
    if (!result.succeeded ||
        result.transaction?.stage != TributeTransactionStage.committed ||
        result.encounter.manifestations.any((being) =>
            being.state != SuroyManifestationState.returnedToCore ||
            being.currentHex != null)) {
      throw StateError('The trio could not complete Tribute.');
    }
    final remaining = <String, SuroyPlayerBeing>{
      for (final entry in party.beings.entries)
        if (!plan.participantIds.contains(entry.key)) entry.key: entry.value,
    };
    final destinationParty = SuroyPlayerPartyState(
      beings: Map<String, SuroyPlayerBeing>.unmodifiable(remaining),
      nextOrdinal: party.nextOrdinal,
    );
    final destinationTray = tray.withQuantity(
      SuroyKaptanCoinTutorialProgress.coinKey, 0,
    );
    final stamped = const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
      campaign: campaign, phase: phase,
    ).copyWith(
      storyFlags: <String>{...campaign.storyFlags, completionFlag},
      consumedCoinIds: <String>{
        ...campaign.consumedCoinIds,
        SuroyEndgamePrototypeIds.goldCoinItemId,
      },
    );
    final destinationCampaign =
        const SuroyBook1EndgameResumeProjection().projectCampaignForResume(
          SuroyKaptanTributeFarewellProgress.begin(
            campaign: stamped, party: party, participantIds: plan.participantIds,
          ),
        )!;
    final destinationRuntime = SuroyBook1EndgameDecodedRuntimeState(
      canonicalPhaseId: phase.name,
      mapId: runtime.mapId,
      traySignature: destinationTray.signature,
      objective: runtime.objective,
      pressure: runtime.pressure,
      pveRuntime: runtime.pveRuntime,
      combatTurn: runtime.combatTurn,
      pveStatus: runtime.pveStatus,
      book1BossSkill: runtime.book1BossSkill,
      aswangSkill: runtime.aswangSkill,
      tikbalangSkill: runtime.tikbalangSkill,
      kapreSkill: runtime.kapreSkill,
      playerManananggalSkill: runtime.playerManananggalSkill,
      sirenaSkill: runtime.sirenaSkill,
      duwendeSkill: runtime.duwendeSkill,
      endgameActionsRemaining: runtime.endgameActionsRemaining,
      consumedOneShotIds: runtime.consumedOneShotIds,
    );
    return SuroyBook1TributeCommit(
      campaign: destinationCampaign,
      tray: destinationTray,
      party: destinationParty,
      runtime: destinationRuntime,
      participantIds: plan.participantIds,
    );
  }
}
