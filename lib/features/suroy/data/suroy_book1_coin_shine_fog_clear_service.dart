import '../domain/suroy_book1_coin_shine_fog_clear.dart';
import '../domain/suroy_book1_endgame_phase.dart';
import '../domain/suroy_exploration_state.dart';
import '../pve/data/suroy_player_party_repository.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import 'suroy_book1_endgame_runtime_state_codec.dart';
import 'suroy_book1_endgame_runtime_state_repository.dart';
import 'suroy_exploration_repository.dart';
import 'suroy_persistence_repository.dart';

/// Ordered persistence for the Chapter 18 Coin Shine/fog-clear one-shot.
class SuroyBook1CoinShineFogClearService {
  const SuroyBook1CoinShineFogClearService({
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
      SuroyBook1CoinShineFogClearFactory.phase.name,
    );
    return state != null &&
            const SuroyBook1CoinShineFogClearFactory().acceptsResume(
              state,
              traySignature: traySignature,
            )
        ? state
        : null;
  }

  Future<void> commitEntry(
    SuroyBook1CoinShineFogClear scene, {
    bool isEphemeralQa = false,
  }) async {
    if (isEphemeralQa) {
      throw StateError('Ephemeral QA cannot commit player state.');
    }
    final current = (await campaignRepository.loadCampaign()).value;
    if (current == null ||
        const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(current) !=
            SuroyBook1CoinShineFogClearFactory.sourcePhase) {
      throw StateError('The committed source is no longer the Last Stand.');
    }
    await _writeDestination(scene);
    await campaignRepository.saveCampaign(scene.campaign);
  }

  Future<void> commitCompletion(
    SuroyBook1CoinShineFogClear completed, {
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
            SuroyBook1CoinShineFogClearFactory.phase ||
        previousRuntime.consumedOneShotIds.contains(
          SuroyBook1CoinShineFogClearFactory.oneShotId,
        )) {
      throw StateError('The Coin Shine scene is not armed.');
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

  Future<void> _writeDestination(SuroyBook1CoinShineFogClear scene) async {
    final runtime = scene.runtime;
    if (!await partyRepository.saveForMap(
      mapId: SuroyBook1MapIds.siquijor,
      traySignature: runtime.traySignature,
      party: scene.party,
    )) {
      throw StateError('The Siquijor party could not be saved.');
    }
    if (!await _writeRuntime(runtime)) {
      throw StateError('The Coin Shine runtime could not be saved.');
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
