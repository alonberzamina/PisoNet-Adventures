import '../domain/suroy_book1_endgame_phase.dart';
import '../domain/suroy_book1_trio_last_stand.dart';
import '../domain/suroy_exploration_state.dart';
import '../domain/suroy_trio_last_stand_endurance.dart';
import '../domain/suroy_trio_last_stand_progress.dart';
import '../pve/data/suroy_player_party_repository.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import 'suroy_book1_endgame_runtime_state_codec.dart';
import 'suroy_book1_endgame_runtime_state_repository.dart';
import 'suroy_persistence_repository.dart';

/// Atomic destination-first persistence for Chapter 18's trio Last Stand.
class SuroyBook1TrioLastStandService {
  const SuroyBook1TrioLastStandService({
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
      SuroyBook1TrioLastStandFactory.phase.name,
    );
    return state != null &&
            const SuroyBook1TrioLastStandFactory().acceptsResume(
              state,
              traySignature: traySignature,
            )
        ? state
        : null;
  }

  Future<void> commitEntry(
    SuroyBook1TrioLastStand lastStand, {
    bool isEphemeralQa = false,
  }) async {
    if (isEphemeralQa) {
      throw StateError('Ephemeral QA cannot commit player state.');
    }
    final current = (await campaignRepository.loadCampaign()).value;
    if (current == null ||
        const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(current) !=
            SuroyBook1TrioLastStandFactory.sourcePhase) {
      throw StateError('The completed Kapre ambush is no longer current.');
    }
    await _writeDestination(lastStand);
    await campaignRepository.saveCampaign(lastStand.campaign);
  }

  /// Persists an ordinary hostile phase inside the same pressure beat.
  Future<void> commitCombatRound(
    SuroyBook1TrioLastStand next, {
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
            SuroyBook1TrioLastStandFactory.phase ||
        const SuroyBook1EndgamePhaseCatalog()
                .phaseForCampaign(next.campaign) !=
            SuroyBook1TrioLastStandFactory.phase) {
      throw StateError('The trio Last Stand checkpoint is not authoritative.');
    }
    final previous = SuroyTrioLastStandProgress.read(current);
    final advanced = SuroyTrioLastStandProgress.read(next.campaign);
    final previousEndurance =
        SuroyTrioLastStandEnduranceProgress.read(current);
    final advancedEndurance =
        SuroyTrioLastStandEnduranceProgress.read(next.campaign);
    if (previous.responsesCompleted != advanced.responsesCompleted ||
        previousEndurance.activeResponse !=
            advancedEndurance.activeResponse ||
        previousEndurance.activePressureBeat !=
            advancedEndurance.activePressureBeat ||
        previousEndurance.nanaiHintsDelivered !=
            advancedEndurance.nanaiHintsDelivered) {
      throw StateError('A combat round cannot skip Last Stand pressure.');
    }
    await _writeWithRollback(
      next,
      previousParty: previousParty,
      previousRuntime: previousRuntime,
    );
  }

  /// Commits one defeated K.10.64 pressure beat or authored overwhelm.
  Future<void> commitPressureBeat(
    SuroyBook1TrioLastStand next, {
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
            SuroyBook1TrioLastStandFactory.phase ||
        const SuroyBook1EndgamePhaseCatalog()
                .phaseForCampaign(next.campaign) !=
            SuroyBook1TrioLastStandFactory.phase) {
      throw StateError('The trio Last Stand checkpoint is not authoritative.');
    }
    final previous = SuroyTrioLastStandProgress.read(current);
    final advanced = SuroyTrioLastStandProgress.read(next.campaign);
    final before = SuroyTrioLastStandEnduranceProgress.read(current);
    final after = SuroyTrioLastStandEnduranceProgress.read(next.campaign);

    final secondBeatOpened =
        advanced.responsesCompleted == previous.responsesCompleted &&
        before.activePressureBeat == 1 &&
        after.activeResponse == before.activeResponse &&
        after.activePressureBeat == 2 &&
        after.nanaiHintsDelivered == before.nanaiHintsDelivered;
    final nextResponseOpened =
        advanced.responsesCompleted == previous.responsesCompleted + 1 &&
        !advanced.complete &&
        before.activePressureBeat == 2 &&
        after.activeResponse == before.activeResponse + 1 &&
        after.activePressureBeat == 1 &&
        after.nanaiHintsDelivered == before.nanaiHintsDelivered + 1;
    final finalBeatCompleted =
        advanced.responsesCompleted == previous.responsesCompleted + 1 &&
        advanced.complete &&
        before.activeResponse ==
            SuroyTrioLastStandProgress.requiredResponses &&
        before.activePressureBeat ==
            SuroyTrioLastStandEnduranceProgress
                .requiredPressureBeatsPerResponse &&
        after.activeResponse == before.activeResponse &&
        after.activePressureBeat == before.activePressureBeat &&
        after.nanaiHintsDelivered == before.nanaiHintsDelivered;
    final authoredOverwhelm = advanced.complete &&
        next.party.activeBeings.isEmpty &&
        advanced.responsesCompleted > previous.responsesCompleted;
    if (previous.complete ||
        !(secondBeatOpened ||
            nextResponseOpened ||
            finalBeatCompleted ||
            authoredOverwhelm)) {
      throw StateError('Trio Last Stand pressure is not sequential.');
    }
    await _writeWithRollback(
      next,
      previousParty: previousParty,
      previousRuntime: previousRuntime,
      saveCampaign: true,
    );
  }

  Future<void> commitResponse(
    SuroyBook1TrioLastStand next, {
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
            SuroyBook1TrioLastStandFactory.phase ||
        const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(next.campaign) !=
            SuroyBook1TrioLastStandFactory.phase) {
      throw StateError('The trio Last Stand checkpoint is not authoritative.');
    }
    final previous = SuroyTrioLastStandProgress.read(current);
    final advanced = SuroyTrioLastStandProgress.read(next.campaign);
    final sequential = advanced.responsesCompleted ==
        previous.responsesCompleted + 1;
    final authoredOverwhelm = advanced.complete &&
        next.party.activeBeings.isEmpty &&
        advanced.responsesCompleted > previous.responsesCompleted;
    if (previous.complete || (!sequential && !authoredOverwhelm)) {
      throw StateError('Trio Last Stand progress is not sequential.');
    }
    try {
      await _writeDestination(next);
      await campaignRepository.saveCampaign(next.campaign);
    } on Object {
      await partyRepository.saveForMap(
        mapId: SuroyBook1MapIds.siquijor,
        traySignature: previousRuntime.traySignature,
        party: previousParty,
      );
      await _writeRuntime(previousRuntime);
      rethrow;
    }
  }

  Future<void> _writeWithRollback(
    SuroyBook1TrioLastStand next, {
    required SuroyPlayerPartyState previousParty,
    required SuroyBook1EndgameDecodedRuntimeState previousRuntime,
    bool saveCampaign = false,
  }) async {
    try {
      await _writeDestination(next);
      if (saveCampaign) {
        await campaignRepository.saveCampaign(next.campaign);
      }
    } on Object {
      await partyRepository.saveForMap(
        mapId: SuroyBook1MapIds.siquijor,
        traySignature: previousRuntime.traySignature,
        party: previousParty,
      );
      await _writeRuntime(previousRuntime);
      rethrow;
    }
  }

  Future<void> _writeDestination(SuroyBook1TrioLastStand lastStand) async {
    final runtime = lastStand.runtime;
    if (!await partyRepository.saveForMap(
      mapId: SuroyBook1MapIds.siquijor,
      traySignature: runtime.traySignature,
      party: lastStand.party,
    )) {
      throw StateError('The Siquijor trio could not be saved.');
    }
    if (!await _writeRuntime(runtime)) {
      throw StateError('The trio Last Stand runtime could not be saved.');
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
