import '../domain/suroy_book1_endgame_phase.dart';
import '../domain/suroy_book1_kapre_defeat_cinematic.dart';
import '../domain/suroy_campaign_state.dart';
import '../domain/suroy_exploration_state.dart';
import '../domain/suroy_kapre_defeat_progress.dart';
import '../pve/data/suroy_player_party_repository.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import 'suroy_book1_endgame_runtime_state_codec.dart';
import 'suroy_book1_endgame_runtime_state_repository.dart';
import 'suroy_persistence_repository.dart';

/// Ordered persistence for the Chapter 17 Kapre defeat one-shot.
class SuroyBook1KapreDefeatCinematicService {
  const SuroyBook1KapreDefeatCinematicService({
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
      SuroyBook1KapreDefeatCinematicFactory.phase.name,
    );
    return state != null &&
            const SuroyBook1KapreDefeatCinematicFactory().acceptsResume(
              state,
              traySignature: traySignature,
            )
        ? state
        : null;
  }

  Future<void> commitEntry(
    SuroyBook1KapreDefeatCinematic scene, {
    bool isEphemeralQa = false,
  }) async {
    if (isEphemeralQa) {
      throw StateError('Ephemeral QA cannot commit player state.');
    }
    final current = (await campaignRepository.loadCampaign()).value;
    if (current == null ||
        const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(current) !=
            SuroyBook1KapreDefeatCinematicFactory.sourcePhase) {
      throw StateError('The committed source is no longer post-Sirena.');
    }
    await _writeDestination(scene);
    await campaignRepository.saveCampaign(scene.campaign);
  }

  Future<void> saveProgress(SuroyCampaignState campaign) async {
    final current = (await campaignRepository.loadCampaign()).value;
    if (current == null ||
        const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(current) !=
            SuroyBook1KapreDefeatCinematicFactory.phase ||
        const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) !=
            SuroyBook1KapreDefeatCinematicFactory.phase) {
      throw StateError('The Kapre cinematic checkpoint is not authoritative.');
    }
    final previous = SuroyKapreDefeatProgress.read(current);
    final next = SuroyKapreDefeatProgress.read(campaign);
    if (previous.complete ||
        next.stage != previous.stage + 1 ||
        next.complete) {
      throw StateError('Kapre cinematic progress is not sequential.');
    }
    await campaignRepository.saveCampaign(campaign);
  }

  Future<void> commitCompletion(
    SuroyBook1KapreDefeatCinematic completed, {
    required SuroyPlayerPartyState previousParty,
    required SuroyBook1EndgameDecodedRuntimeState previousRuntime,
    bool isEphemeralQa = false,
  }) async {
    if (isEphemeralQa) {
      throw StateError('Ephemeral QA cannot commit player state.');
    }
    final current = (await campaignRepository.loadCampaign()).value;
    if (current == null ||
        const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(current) !=
            SuroyBook1KapreDefeatCinematicFactory.phase ||
        !SuroyKapreDefeatProgress.read(current).ambushArmed) {
      throw StateError('The Kapre water-blast ambush is not armed.');
    }
    try {
      await _writeDestination(completed);
      await campaignRepository.saveCampaign(completed.campaign);
    } on Object {
      // Best-effort restore keeps a failed final commit retryable.
      await partyRepository.saveForMap(
        mapId: SuroyBook1MapIds.siquijor,
        traySignature: previousRuntime.traySignature,
        party: previousParty,
      );
      await _writeRuntime(previousRuntime);
      rethrow;
    }
  }

  Future<void> _writeDestination(
    SuroyBook1KapreDefeatCinematic scene,
  ) async {
    final runtime = scene.runtime;
    if (!await partyRepository.saveForMap(
      mapId: SuroyBook1MapIds.siquijor,
      traySignature: runtime.traySignature,
      party: scene.party,
    )) {
      throw StateError('The Siquijor party could not be saved.');
    }
    if (!await _writeRuntime(runtime)) {
      throw StateError('The Kapre cinematic runtime could not be saved.');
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
