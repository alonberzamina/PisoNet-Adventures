import '../domain/suroy_book1_alitaptap_battlefield_reveal.dart';
import '../domain/suroy_book1_endgame_phase.dart';
import '../domain/suroy_exploration_state.dart';
import '../pve/data/suroy_player_party_repository.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import 'suroy_book1_endgame_runtime_state_codec.dart';
import 'suroy_book1_endgame_runtime_state_repository.dart';
import 'suroy_exploration_repository.dart';
import 'suroy_persistence_repository.dart';

/// Destination-first persistence for Nanai's K.10.68 Alitaptap reveal.
class SuroyBook1AlitaptapBattlefieldRevealService {
  const SuroyBook1AlitaptapBattlefieldRevealService({
    this.partyRepository = const SuroyPlayerPartyRepository(),
    this.runtimeRepository = const SuroyBook1EndgameRuntimeStateRepository(),
    this.explorationRepository = const SuroyExplorationRepository(),
    this.campaignRepository = const SuroyPersistenceRepository(),
  });

  final SuroyPlayerPartyRepository partyRepository;
  final SuroyBook1EndgameRuntimeStateRepository runtimeRepository;
  final SuroyExplorationRepository explorationRepository;
  final SuroyPersistenceRepository campaignRepository;

  Future<SuroyBook1EndgameDecodedRuntimeState?> load({
    required String traySignature,
    bool isEphemeralQa = false,
  }) async {
    if (isEphemeralQa || traySignature.isEmpty) return null;
    final state = await runtimeRepository.loadForPhase(
      SuroyBook1AlitaptapBattlefieldRevealFactory.phase.name,
    );
    return state != null &&
            const SuroyBook1AlitaptapBattlefieldRevealFactory().acceptsResume(
              state,
              traySignature: traySignature,
            )
        ? state
        : null;
  }

  Future<void> commitEntry(
    SuroyBook1AlitaptapBattlefieldReveal reveal, {
    bool isEphemeralQa = false,
  }) async {
    if (isEphemeralQa) {
      throw StateError('Ephemeral QA cannot commit player state.');
    }
    final current = (await campaignRepository.loadCampaign()).value;
    final currentPhase = current == null
        ? null
        : const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(current);
    if (current == null ||
        (currentPhase !=
                SuroyBook1AlitaptapBattlefieldRevealFactory.sourcePhase &&
            currentPhase !=
                SuroyBook1AlitaptapBattlefieldRevealFactory.legacyPhase)) {
      throw StateError('The committed reveal source is no longer current.');
    }
    await _writeDestination(reveal);
    await campaignRepository.saveCampaign(reveal.campaign);
  }

  Future<void> commitCompletion(
    SuroyBook1AlitaptapBattlefieldReveal completed, {
    required SuroyPlayerPartyState previousParty,
    required SuroyBook1EndgameDecodedRuntimeState previousRuntime,
    required SuroyBook1ExplorationState previousExploration,
    bool isEphemeralQa = false,
  }) async {
    if (isEphemeralQa) {
      throw StateError('Ephemeral QA cannot commit player state.');
    }
    final current = (await campaignRepository.loadCampaign()).value;
    if (current == null ||
        const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(current) !=
            SuroyBook1AlitaptapBattlefieldRevealFactory.phase ||
        previousRuntime.consumedOneShotIds.contains(
          SuroyBook1AlitaptapBattlefieldRevealFactory.oneShotId,
        )) {
      throw StateError('The Alitaptap reveal is not armed.');
    }
    try {
      await _writeDestination(completed);
      await explorationRepository.save(completed.exploration);
      await campaignRepository.saveCampaign(completed.campaign);
    } on Object {
      await partyRepository.saveForMap(
        mapId: SuroyBook1MapIds.siquijor,
        traySignature: previousRuntime.traySignature,
        party: previousParty,
      );
      await _writeRuntime(previousRuntime);
      await explorationRepository.save(previousExploration);
      rethrow;
    }
  }

  Future<void> _writeDestination(
    SuroyBook1AlitaptapBattlefieldReveal reveal,
  ) async {
    final runtime = reveal.runtime;
    if (!await partyRepository.saveForMap(
      mapId: SuroyBook1MapIds.siquijor,
      traySignature: runtime.traySignature,
      party: reveal.party,
    )) {
      throw StateError('The Siquijor party could not be saved.');
    }
    if (!await _writeRuntime(runtime)) {
      throw StateError('The Alitaptap reveal runtime could not be saved.');
    }
  }

  Future<bool> _writeRuntime(
    SuroyBook1EndgameDecodedRuntimeState runtime,
  ) =>
      runtimeRepository.saveRuntime(
        canonicalPhaseId: runtime.canonicalPhaseId,
        mapId: runtime.mapId,
        traySignature: runtime.traySignature,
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
}
