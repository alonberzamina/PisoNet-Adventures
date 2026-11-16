import '../domain/suroy_book1_siquijor_siege_arrival.dart';
import '../domain/suroy_exploration_state.dart';
import '../domain/suroy_book1_endgame_phase.dart';
import '../pve/data/suroy_player_party_repository.dart';
import 'suroy_book1_endgame_runtime_state_repository.dart';
import 'suroy_book1_endgame_runtime_state_codec.dart';
import 'suroy_exploration_repository.dart';
import 'suroy_persistence_repository.dart';

/// Destination preparation precedes the only authoritative checkpoint write.
/// Source Siquijor return saves are retained for retry if any prerequisite fails.
class SuroyBook1SiquijorSiegeArrivalService {
  const SuroyBook1SiquijorSiegeArrivalService({
    this.partyRepository = const SuroyPlayerPartyRepository(),
    this.runtimeRepository = const SuroyBook1EndgameRuntimeStateRepository(),
    this.explorationRepository = const SuroyExplorationRepository(),
    this.campaignRepository = const SuroyPersistenceRepository(),
  });

  final SuroyPlayerPartyRepository partyRepository;
  final SuroyBook1EndgameRuntimeStateRepository runtimeRepository;
  final SuroyExplorationRepository explorationRepository;
  final SuroyPersistenceRepository campaignRepository;

  Future<SuroyBook1EndgameDecodedRuntimeState?> load({required String traySignature,
      bool isEphemeralQa = false}) async {
    if (isEphemeralQa || traySignature.isEmpty) return null;
    final state = await runtimeRepository.loadForPhase(SuroyBook1SiquijorSiegeFactory.phase.name);
    return state != null && const SuroyBook1SiquijorSiegeFactory()
        .acceptsResume(state, traySignature: traySignature) ? state : null;
  }

  Future<void> commit(SuroyBook1SiquijorSiegeArrival arrival,
      {bool isEphemeralQa = false}) async {
    if (isEphemeralQa) throw StateError('Ephemeral QA cannot commit player state.');
    final current = (await campaignRepository.loadCampaign()).value;
    if (current == null || const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(current) !=
        SuroyBook1EndgamePhase.ch16SiquijorReturn) {
      throw StateError('The committed source is no longer the Siquijor return.');
    }
    final runtime = arrival.runtime;
    if (!await partyRepository.saveForMap(
      mapId: SuroyBook1MapIds.siquijor,
      traySignature: runtime.traySignature,
      party: arrival.party,
    )) throw StateError('Siquijor party could not be saved.');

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
    )) throw StateError('Siquijor encounter could not be saved.');

    await explorationRepository.save(arrival.exploration);
    await campaignRepository.saveCampaign(arrival.campaign);
  }
}
