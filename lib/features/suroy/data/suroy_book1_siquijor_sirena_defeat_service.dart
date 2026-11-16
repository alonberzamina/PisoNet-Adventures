import '../domain/suroy_book1_endgame_phase.dart';
import '../domain/suroy_book1_siquijor_sirena_defeat.dart';
import '../domain/suroy_exploration_state.dart';
import '../pve/data/suroy_player_party_repository.dart';
import 'suroy_book1_endgame_runtime_state_codec.dart';
import 'suroy_book1_endgame_runtime_state_repository.dart';
import 'suroy_persistence_repository.dart';

/// Writes the complete post-Sirena destination before advancing its checkpoint.
/// A failed prerequisite leaves the reached Sirena-boss checkpoint authoritative.
class SuroyBook1SiquijorSirenaDefeatService {
  const SuroyBook1SiquijorSirenaDefeatService({
    this.partyRepository = const SuroyPlayerPartyRepository(),
    this.runtimeRepository = const SuroyBook1EndgameRuntimeStateRepository(),
    this.campaignRepository = const SuroyPersistenceRepository(),
  });

  final SuroyPlayerPartyRepository partyRepository;
  final SuroyBook1EndgameRuntimeStateRepository runtimeRepository;
  final SuroyPersistenceRepository campaignRepository;

  Future<SuroyBook1EndgameDecodedRuntimeState?> load({
    required String traySignature,
    bool isEphemeralQa = false,
  }) async {
    if (isEphemeralQa || traySignature.isEmpty) return null;
    final state = await runtimeRepository.loadForPhase(
      SuroyBook1SiquijorSirenaDefeatFactory.phase.name,
    );
    return state != null &&
            const SuroyBook1SiquijorSirenaDefeatFactory().acceptsResume(
              state,
              traySignature: traySignature,
            )
        ? state
        : null;
  }

  Future<void> commit(
    SuroyBook1SiquijorSirenaDefeat checkpoint, {
    bool isEphemeralQa = false,
  }) async {
    if (isEphemeralQa) {
      throw StateError('Ephemeral QA cannot commit player state.');
    }
    final current = (await campaignRepository.loadCampaign()).value;
    if (current == null ||
        const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(current) !=
            SuroyBook1SiquijorSirenaDefeatFactory.sourcePhase) {
      throw StateError('The committed source is no longer the Sirena fight.');
    }

    final runtime = checkpoint.runtime;
    if (!await partyRepository.saveForMap(
      mapId: SuroyBook1MapIds.siquijor,
      traySignature: runtime.traySignature,
      party: checkpoint.party,
    )) {
      throw StateError('The reached Siquijor party could not be saved.');
    }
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
    )) {
      throw StateError('The post-Sirena encounter could not be saved.');
    }
    await campaignRepository.saveCampaign(checkpoint.campaign);
  }
}
