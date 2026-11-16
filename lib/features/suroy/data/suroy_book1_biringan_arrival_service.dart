import '../domain/suroy_book1_biringan_arrival.dart';
import '../domain/suroy_exploration_state.dart';
import '../pve/data/suroy_player_party_repository.dart';
import 'suroy_book1_endgame_runtime_state_repository.dart';
import 'suroy_exploration_repository.dart';
import 'suroy_persistence_repository.dart';

/// Destination preparation precedes the only authoritative checkpoint write.
/// Source Davao saves are retained for retry if any prerequisite fails.
class SuroyBook1BiringanArrivalService {
  const SuroyBook1BiringanArrivalService({
    this.partyRepository = const SuroyPlayerPartyRepository(),
    this.runtimeRepository = const SuroyBook1EndgameRuntimeStateRepository(),
    this.explorationRepository = const SuroyExplorationRepository(),
    this.campaignRepository = const SuroyPersistenceRepository(),
  });

  final SuroyPlayerPartyRepository partyRepository;
  final SuroyBook1EndgameRuntimeStateRepository runtimeRepository;
  final SuroyExplorationRepository explorationRepository;
  final SuroyPersistenceRepository campaignRepository;

  Future<void> commit(SuroyBook1BiringanArrival arrival) async {
    final runtime = arrival.runtime;
    if (!await partyRepository.saveForMap(
      mapId: SuroyBook1MapIds.biringan,
      traySignature: runtime.traySignature,
      party: arrival.party,
    )) throw StateError('Biringan party could not be saved.');

    if (!await runtimeRepository.saveRuntime(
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
    )) throw StateError('Biringan encounter could not be saved.');

    await explorationRepository.save(arrival.exploration);
    await campaignRepository.saveCampaign(arrival.campaign);
  }
}
