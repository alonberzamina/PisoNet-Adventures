import '../domain/suroy_book1_endgame_phase.dart';
import '../domain/suroy_book1_revealed_court_refusal.dart';
import '../domain/suroy_revealed_court_refusal_progress.dart';
import 'suroy_book1_endgame_runtime_state_codec.dart';
import 'suroy_book1_endgame_runtime_state_repository.dart';
import 'suroy_persistence_repository.dart';

/// Sequential and rollback-safe persistence for K.10.70.
class SuroyBook1RevealedCourtRefusalService {
  const SuroyBook1RevealedCourtRefusalService({
    this.runtimeRepository = const SuroyBook1EndgameRuntimeStateRepository(),
    this.campaignRepository = const SuroyPersistenceRepository(),
  });

  final SuroyBook1EndgameRuntimeStateRepository runtimeRepository;
  final SuroyPersistenceRepository campaignRepository;

  Future<void> commitAdvance(
    SuroyBook1RevealedCourtRefusal next, {
    required SuroyBook1EndgameDecodedRuntimeState previousRuntime,
    bool isEphemeralQa = false,
  }) async {
    if (isEphemeralQa) {
      throw StateError('Ephemeral QA cannot commit player state.');
    }
    final current = (await campaignRepository.loadCampaign()).value;
    if (current == null ||
        const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(current) !=
            SuroyBook1RevealedCourtRefusalFactory.phase ||
        const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(next.campaign) !=
            SuroyBook1RevealedCourtRefusalFactory.phase) {
      throw StateError('The revealed-Court checkpoint is not authoritative.');
    }
    final before = SuroyRevealedCourtRefusalProgress.read(current);
    final after = SuroyRevealedCourtRefusalProgress.read(next.campaign);
    if (before.complete || after.line != before.line + 1) {
      throw StateError('Revealed-Court dialogue progress is not sequential.');
    }
    if (!after.complete) {
      await campaignRepository.saveCampaign(next.campaign);
      return;
    }
    try {
      if (!await _writeRuntime(next.runtime)) {
        throw StateError('The revealed-Court one-shot could not be saved.');
      }
      await campaignRepository.saveCampaign(next.campaign);
    } on Object {
      await _writeRuntime(previousRuntime);
      rethrow;
    }
  }

  Future<bool> _writeRuntime(SuroyBook1EndgameDecodedRuntimeState runtime) =>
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
