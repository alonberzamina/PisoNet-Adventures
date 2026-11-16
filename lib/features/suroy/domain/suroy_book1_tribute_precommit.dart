import '../data/suroy_book1_endgame_runtime_state_codec.dart';
import '../pve/domain/suroy_player_being.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import '../tray/domain/suroy_tray_snapshot.dart';
import 'kaptan_endgame_definition.dart';
import 'suroy_book1_alitaptap_battlefield_reveal.dart';
import 'suroy_book1_balete_coin_discovery.dart';
import 'suroy_book1_endgame_phase.dart';
import 'suroy_book1_revealed_court_refusal.dart';
import 'suroy_campaign_state.dart';
import 'suroy_encounter_state.dart';
import 'suroy_endgame_prototype.dart';
import 'suroy_kaptan_coin_tutorial_progress.dart';
import 'suroy_manifestation.dart';
import 'suroy_revealed_court_refusal_progress.dart';
import 'tribute_transaction.dart';

/// Read-only bridge from the reached live Court to the existing Tribute rules.
/// A locked transaction is a precommit plan: it consumes nothing and cannot
/// replace the authoritative party, battle tray or encounter snapshot.
class SuroyBook1TributePrecommit {
  const SuroyBook1TributePrecommit({
    required this.encounter,
    required this.transaction,
    required this.participantIds,
    required this.traySignature,
  });

  final SuroyEncounterState encounter;
  final TributeTransaction transaction;
  final List<String> participantIds;
  final String traySignature;
}

class SuroyBook1TributePrecommitFactory {
  const SuroyBook1TributePrecommitFactory();

  SuroyBook1TributePrecommit prepare({
    required SuroyCampaignState campaign,
    required SuroyTraySnapshot tray,
    required SuroyPlayerPartyState party,
    required SuroyBook1EndgameDecodedRuntimeState runtime,
  }) {
    final progress = SuroyKaptanCoinTutorialProgress.read(campaign);
    final refusal = SuroyRevealedCourtRefusalProgress.read(campaign);
    if (const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) !=
            SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal ||
        progress?.armed != true ||
        (!refusal.complete &&
            !SuroyRevealedCourtRefusalProgress.hasLegacyCompletion(campaign)) ||
        tray.quantityFor(SuroyKaptanCoinTutorialProgress.coinKey) != 1 ||
        campaign.consumedCoinIds.contains(SuroyEndgamePrototypeIds.goldCoinItemId) ||
        !const SuroyBook1AlitaptapBattlefieldRevealFactory().acceptsResume(
          runtime, traySignature: tray.signature,
        ) ||
        !runtime.consumedOneShotIds.contains(
          SuroyBook1AlitaptapBattlefieldRevealFactory.oneShotId,
        ) ||
        !runtime.consumedOneShotIds.contains(
          SuroyBook1BaleteCoinDiscoveryFactory.oneShotId,
        ) ||
        !runtime.consumedOneShotIds.contains(
          SuroyBook1RevealedCourtRefusalFactory.oneShotId,
        )) {
      throw StateError('The reached Court is not armed for Tribute.');
    }

    const kinds = <SuroyPlayerBeingKind>[
      SuroyPlayerBeingKind.aswang,
      SuroyPlayerBeingKind.tikbalang,
      SuroyPlayerBeingKind.duwende,
    ];
    final trio = <SuroyPlayerBeing>[];
    for (final kind in kinds) {
      final matches = party.beings.values.where((being) => being.kind == kind);
      if (matches.length != 1 || !matches.single.isActive ||
          matches.single.hp <= 0 || matches.single.hex < 0 ||
          matches.single.hex >= 30) {
        throw StateError('The $kind Tribute participant is unavailable.');
      }
      trio.add(matches.single);
    }
    final kapre = party.beings.values.where(
      (being) => being.kind == SuroyPlayerBeingKind.kapre,
    );
    if (kapre.length != 1 || kapre.single.isActive || kapre.single.hp != 0 ||
        party.beings.values.any((being) =>
            being.isActive && !kinds.contains(being.kind))) {
      throw StateError('The reached trio roster has changed.');
    }

    final encounter = SuroyEncounterState(
      encounterId: SuroyEndgamePrototypeIds.encounterId,
      courtId: SuroyEndgamePrototypeIds.courtId,
      locationId: SuroyEndgamePrototypeIds.locationId,
      phase: SuroyEncounterPhase.tributeAvailable,
      manifestations: List<SuroyManifestation>.unmodifiable(
        trio.map((being) => SuroyManifestation(
          instanceId: being.runtimeId,
          identity: SuroyBeingIdentity(
            beingId: being.kind.name,
            manifestationIdentityId: '${being.kind.name}_story_manifestation',
            gameplayIdentityId: '${being.kind.name}_suroy_gameplay',
            storyIdentityId: 'story_${being.kind.name}',
          ),
          state: SuroyManifestationState.battleActive,
          currentHex: being.hex,
          sourceCoinId: 'being:${being.kind.name}',
        )),
      ),
      availableItemIds: const <String>{SuroyEndgamePrototypeIds.goldCoinItemId},
    );
    // Only the eligibility probe receives the prototype's ready flag; the
    // campaign's authoritative cursor remains the confirmed K.10.71 choice.
    final probe = campaign.copyWith(storyFlags: <String>{
      ...campaign.storyFlags,
      SuroyEndgamePrototypeIds.tributeReadyFlag,
    });
    final ids = List<String>.unmodifiable(trio.map((being) => being.runtimeId));
    final outcome = const TributeTransactionService().prepare(
      definition: suroyEndgameKaptanTributeDefinition,
      campaign: probe,
      encounter: encounter,
      participantInstanceIds: ids,
    );
    if (!outcome.succeeded || outcome.transaction == null ||
        outcome.transaction!.stage != TributeTransactionStage.locked ||
        outcome.transaction!.resultIdentity.beingId !=
            kaptanEndgameIdentity.beingId) {
      throw StateError('The reached trio did not qualify for Kaptan Tribute.');
    }
    return SuroyBook1TributePrecommit(
      encounter: encounter,
      transaction: outcome.transaction!,
      participantIds: ids,
      traySignature: tray.signature,
    );
  }
}
