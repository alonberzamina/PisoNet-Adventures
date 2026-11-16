import '../domain/suroy_balete_coin_discovery_progress.dart';
import '../domain/suroy_book1_balete_coin_discovery.dart';
import '../domain/suroy_book1_endgame_phase.dart';
import 'suroy_book1_endgame_runtime_state_codec.dart';
import 'suroy_book1_endgame_runtime_state_repository.dart';
import 'suroy_persistence_repository.dart';

/// Sequential and rollback-safe persistence for K.10.69.
class SuroyBook1BaleteCoinDiscoveryService {
  const SuroyBook1BaleteCoinDiscoveryService({
    this.runtimeRepository = const SuroyBook1EndgameRuntimeStateRepository(),
    this.campaignRepository = const SuroyPersistenceRepository(),
  });

  final SuroyBook1EndgameRuntimeStateRepository runtimeRepository;
  final SuroyPersistenceRepository campaignRepository;

  Future<void> commitAdvance(
    SuroyBook1BaleteCoinDiscovery next, {
    required SuroyBook1EndgameDecodedRuntimeState previousRuntime,
    bool isEphemeralQa = false,
  }) async {
    if (isEphemeralQa) {
      throw StateError('Ephemeral QA cannot commit player state.');
    }
    final current = (await campaignRepository.loadCampaign()).value;
    if (current == null ||
        const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(current) !=
            SuroyBook1BaleteCoinDiscoveryFactory.phase ||
        const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(next.campaign) !=
            SuroyBook1BaleteCoinDiscoveryFactory.phase) {
      throw StateError('The Balete discovery checkpoint is not authoritative.');
    }
    final before = SuroyBaleteCoinDiscoveryProgress.read(current);
    final after = SuroyBaleteCoinDiscoveryProgress.read(next.campaign);
    if (before.complete || after.panel != before.panel + 1) {
      throw StateError('Balete discovery progress is not sequential.');
    }
    if (!after.complete) {
      await campaignRepository.saveCampaign(next.campaign);
      return;
    }
    try {
      if (!await _writeRuntime(next.runtime)) {
        throw StateError('The Balete discovery one-shot could not be saved.');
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
