import '../data/suroy_book1_endgame_runtime_state_codec.dart';
import '../objectives/domain/suroy_book1_trio_last_stand_profile.dart';
import '../objectives/domain/suroy_objective_pressure.dart';
import '../objectives/domain/suroy_objective_pressure_engine.dart';
import '../pve/domain/suroy_player_being.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import '../pve/domain/suroy_pve_runtime.dart';
import '../pve/domain/suroy_story_gaba_spawn_runtime.dart';
import 'suroy_book1_endgame_phase.dart';
import 'suroy_book1_endgame_resume_projection.dart';
import 'suroy_book1_kapre_defeat_cinematic.dart';
import 'suroy_campaign_state.dart';
import 'suroy_exploration_state.dart';
import 'suroy_kapre_defeat_progress.dart';
import 'suroy_trio_last_stand_endurance.dart';
import 'suroy_trio_last_stand_progress.dart';

class SuroyBook1TrioLastStand {
  const SuroyBook1TrioLastStand({
    required this.campaign,
    required this.party,
    required this.runtime,
  });

  final SuroyCampaignState campaign;
  final SuroyPlayerPartyState party;
  final SuroyBook1EndgameDecodedRuntimeState runtime;
}

class _SuroyTrioLastStandPressureResult {
  const _SuroyTrioLastStandPressureResult({
    required this.pressure,
    required this.pve,
  });

  final SuroyObjectivePressureState pressure;
  final SuroyPveRuntimeState pve;
}

/// Chapter 18 continuation from the completed Kapre ambush.
///
/// The trio keeps the reached combat owners and fights three escalating GABA
/// responses on the live Siquijor Court. The endpoint is authored progression:
/// it never invokes the pre-climax Kapre/trio Story-failure rule and it does
/// not reveal Bakunawa or begin the Coin Shine cinematic.
class SuroyBook1TrioLastStandFactory {
  const SuroyBook1TrioLastStandFactory();

  static const sourcePhase =
      SuroyBook1EndgamePhase.ch17KapreDefeatCinematic;
  static const phase =
      SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand;

  bool hasCompleteOwners(SuroyBook1EndgameDecodedRuntimeState state) =>
      state.pressure != null &&
      state.pveRuntime != null &&
      state.combatTurn != null &&
      state.pveStatus != null &&
      state.book1BossSkill != null &&
      state.aswangSkill != null &&
      state.tikbalangSkill != null &&
      state.kapreSkill != null &&
      state.playerManananggalSkill != null &&
      state.sirenaSkill != null &&
      state.duwendeSkill != null &&
      state.endgameActionsRemaining != null;

  bool _hasAuthoredParty(
    SuroyPlayerPartyState party, {
    required bool requireActiveTrio,
  }) {
    final byKind = <SuroyPlayerBeingKind, List<SuroyPlayerBeing>>{};
    for (final being in party.beings.values) {
      byKind.putIfAbsent(being.kind, () => <SuroyPlayerBeing>[]).add(being);
    }
    const requiredKinds = <SuroyPlayerBeingKind>{
      SuroyPlayerBeingKind.aswang,
      SuroyPlayerBeingKind.tikbalang,
      SuroyPlayerBeingKind.duwende,
      SuroyPlayerBeingKind.kapre,
    };
    if (!byKind.keys.toSet().containsAll(requiredKinds) ||
        requiredKinds.any((kind) => byKind[kind]!.length != 1)) {
      return false;
    }
    final kapre = byKind[SuroyPlayerBeingKind.kapre]!.single;
    if (kapre.isActive || kapre.hp != 0) return false;
    if (!requireActiveTrio) return true;
    return <SuroyPlayerBeingKind>{
      SuroyPlayerBeingKind.aswang,
      SuroyPlayerBeingKind.tikbalang,
      SuroyPlayerBeingKind.duwende,
    }.every((kind) => byKind[kind]!.single.isActive);
  }

  bool canEnter({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required SuroyBook1EndgameDecodedRuntimeState reached,
  }) {
    try {
      return const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) ==
              sourcePhase &&
          SuroyKapreDefeatProgress.read(campaign).complete &&
          reached.canonicalPhaseId == sourcePhase.name &&
          reached.mapId == SuroyBook1MapIds.siquijor &&
          reached.traySignature.isNotEmpty &&
          hasCompleteOwners(reached) &&
          reached.objective == null &&
          reached.pveRuntime!.activeEnemies.isEmpty &&
          reached.pveRuntime!.activeBook1Bosses.isEmpty &&
          reached.consumedOneShotIds.contains(
            SuroyBook1KapreDefeatCinematicFactory.oneShotId,
          ) &&
          _hasAuthoredParty(party, requireActiveTrio: true);
    } on FormatException {
      return false;
    }
  }

  bool acceptsResume(
    SuroyBook1EndgameDecodedRuntimeState state, {
    required String traySignature,
  }) =>
      traySignature.isNotEmpty &&
      state.traySignature == traySignature &&
      state.canonicalPhaseId == phase.name &&
      state.mapId == SuroyBook1MapIds.siquijor &&
      state.objective == null &&
      hasCompleteOwners(state) &&
      state.pveRuntime!.activeBook1Bosses.isEmpty &&
      state.pveRuntime!.waves.containsKey(
        SuroyBook1TrioLastStandProfile.pressure.waves.first.id,
      );

  SuroyBook1TrioLastStand prepare({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required SuroyBook1EndgameDecodedRuntimeState reached,
    required int seed,
  }) {
    if (!canEnter(campaign: campaign, party: party, reached: reached)) {
      throw StateError('A completed Kapre ambush checkpoint is required.');
    }
    final nextCampaign = SuroyTrioLastStandEnduranceProgress.initial.stamp(
      const SuroyTrioLastStandProgress().stamp(
        const SuroyBook1EndgameResumeProjection().projectCampaignForResume(
          const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
            campaign: campaign,
            phase: phase,
          ),
        )!,
      ),
    );
    final pressure = _spawnPressureBeat(
      reached: reached,
      party: party,
      response: 1,
      pressureBeat: 1,
      seed: seed,
    );
    return SuroyBook1TrioLastStand(
      campaign: nextCampaign,
      party: party,
      runtime: _copyRuntime(
        reached,
        pressure: pressure.pressure,
        pve: pressure.pve,
      ),
    );
  }

  /// Historical K.10.62/K.10.63 authoring helper retained for existing
  /// checkpoint builders and regression fixtures.
  ///
  /// Live K.10.64 gameplay must use [completePressureBeat], which requires the
  /// current wave to be defeated and cannot skip either authored beat.
  SuroyBook1TrioLastStand completeResponse({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required SuroyBook1EndgameDecodedRuntimeState reached,
    required int seed,
  }) {
    if (const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) !=
            phase ||
        !acceptsResume(reached, traySignature: reached.traySignature) ||
        !_hasAuthoredParty(party, requireActiveTrio: false)) {
      throw StateError('A valid trio Last Stand response is required.');
    }
    final current = SuroyTrioLastStandProgress.read(campaign);
    if (current.complete) {
      throw StateError('The trio Last Stand has already completed.');
    }
    final activeTrio = party.activeBeings.where(
      (being) => being.kind != SuroyPlayerBeingKind.kapre,
    );
    final next = current.advance(overwhelmed: activeTrio.isEmpty);
    final endurance = next.complete
        ? const SuroyTrioLastStandEnduranceProgress(
            activeResponse: 3,
            activePressureBeat: 2,
            nanaiHintsDelivered: 3,
          )
        : SuroyTrioLastStandEnduranceProgress(
            activeResponse: next.responsesCompleted + 1,
            activePressureBeat: 1,
            nanaiHintsDelivered: next.responsesCompleted + 1,
          );
    var pressure = _SuroyTrioLastStandPressureResult(
      pressure: reached.pressure!,
      pve: reached.pveRuntime!,
    );
    if (!next.complete) {
      pressure = _spawnPressureBeat(
        reached: reached,
        party: party,
        response: next.responsesCompleted + 1,
        pressureBeat: 1,
        seed: seed,
      );
    }
    return SuroyBook1TrioLastStand(
      campaign: endurance.stamp(next.stamp(campaign)),
      party: party,
      runtime: _copyRuntime(
        reached,
        pressure: pressure.pressure,
        pve: pressure.pve,
      ),
    );
  }

  /// Advances exactly one K.10.64 pressure beat after its complete wave has
  /// been defeated. Each response therefore requires two separate GABA
  /// groups; ordinary movement, attacks, damage and hostile cadence remain in
  /// the existing Court turn runtime.
  SuroyBook1TrioLastStand completePressureBeat({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required SuroyBook1EndgameDecodedRuntimeState reached,
    required int seed,
  }) {
    if (const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) !=
            phase ||
        !acceptsResume(reached, traySignature: reached.traySignature) ||
        !_hasAuthoredParty(party, requireActiveTrio: false)) {
      throw StateError('A valid trio Last Stand pressure beat is required.');
    }
    final current = SuroyTrioLastStandProgress.read(campaign);
    if (current.complete) {
      throw StateError('The trio Last Stand has already completed.');
    }
    final endurance = SuroyTrioLastStandEnduranceProgress.read(campaign);
    final activeTrio = party.activeBeings.where(
      (being) => being.kind != SuroyPlayerBeingKind.kapre,
    );
    if (activeTrio.isEmpty) {
      final completed = current.advance(overwhelmed: true);
      const completedEndurance = SuroyTrioLastStandEnduranceProgress(
        activeResponse: SuroyTrioLastStandProgress.requiredResponses,
        activePressureBeat:
            SuroyTrioLastStandEnduranceProgress
                .requiredPressureBeatsPerResponse,
        nanaiHintsDelivered: SuroyTrioLastStandProgress.requiredResponses,
      );
      return SuroyBook1TrioLastStand(
        campaign: completedEndurance.stamp(completed.stamp(campaign)),
        party: party,
        runtime: _copyRuntime(
          reached,
          pressure: reached.pressure!,
          pve: reached.pveRuntime!,
        ),
      );
    }

    final activeWaveId = SuroyBook1TrioLastStandProfile.waveIdFor(
      response: endurance.activeResponse,
      pressureBeat: endurance.activePressureBeat,
    );
    if (reached.pveRuntime!.activeEnemies.isNotEmpty ||
        !reached.pveRuntime!.isWaveComplete(activeWaveId)) {
      throw StateError(
        'The current Last Stand pressure must be defeated first.',
      );
    }

    late final SuroyTrioLastStandProgress next;
    late final SuroyTrioLastStandEnduranceProgress nextEndurance;
    var pressure = _SuroyTrioLastStandPressureResult(
      pressure: reached.pressure!,
      pve: reached.pveRuntime!,
    );
    if (endurance.activePressureBeat == 1) {
      next = current;
      nextEndurance = endurance.openSecondPressureBeat();
      pressure = _spawnPressureBeat(
        reached: reached,
        party: party,
        response: endurance.activeResponse,
        pressureBeat: 2,
        seed: seed,
      );
    } else {
      next = current.advance();
      if (next.complete) {
        nextEndurance = endurance;
      } else {
        nextEndurance = endurance.openNextResponse();
        pressure = _spawnPressureBeat(
          reached: reached,
          party: party,
          response: nextEndurance.activeResponse,
          pressureBeat: 1,
          seed: seed,
        );
      }
    }

    return SuroyBook1TrioLastStand(
      campaign: nextEndurance.stamp(next.stamp(campaign)),
      party: party,
      runtime: _copyRuntime(
        reached,
        pressure: pressure.pressure,
        pve: pressure.pve,
      ),
    );
  }

  bool isComplete({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required SuroyBook1EndgameDecodedRuntimeState runtime,
  }) {
    try {
      return const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(campaign) ==
              phase &&
          acceptsResume(runtime, traySignature: runtime.traySignature) &&
          _hasAuthoredParty(party, requireActiveTrio: false) &&
          SuroyTrioLastStandProgress.read(campaign).complete;
    } on FormatException {
      return false;
    }
  }

  _SuroyTrioLastStandPressureResult _spawnPressureBeat({
    required SuroyBook1EndgameDecodedRuntimeState reached,
    required SuroyPlayerPartyState party,
    required int response,
    required int pressureBeat,
    required int seed,
  }) {
    final pressureResult = const SuroyObjectivePressureEngine().resolve(
      profile: SuroyBook1TrioLastStandProfile.pressure,
      state: reached.pressure!,
      trigger: SuroyObjectivePressureTrigger.onHoldProgress,
      progressSequence: SuroyBook1TrioLastStandProfile.sequenceFor(
        response: response,
        pressureBeat: pressureBeat,
      ),
    );
    if (pressureResult.directives.length != 1) {
      throw StateError('The next Last Stand pressure is unavailable.');
    }
    final spawn = const SuroyStoryGabaSpawnRuntime().applyDirective(
      state: reached.pveRuntime!,
      directive: pressureResult.directives.single,
      spawnCandidates: SuroyBook1TrioLastStandProfile.spawnCandidates,
      seed: seed,
      reservedHexes: <int>{
        for (final being in party.activeBeings) ...being.occupiedHexes,
      },
    );
    if (!spawn.state.waves.containsKey(
      pressureResult.directives.single.waveId,
    )) {
      throw StateError('The Last Stand entry hexes are blocked.');
    }
    return _SuroyTrioLastStandPressureResult(
      pressure: pressureResult.state,
      pve: spawn.state,
    );
  }

  SuroyBook1EndgameDecodedRuntimeState _copyRuntime(
    SuroyBook1EndgameDecodedRuntimeState reached, {
    required SuroyObjectivePressureState pressure,
    required SuroyPveRuntimeState pve,
  }) =>
      SuroyBook1EndgameDecodedRuntimeState(
        canonicalPhaseId: phase.name,
        mapId: reached.mapId,
        traySignature: reached.traySignature,
        objective: null,
        pressure: pressure,
        pveRuntime: pve,
        combatTurn: reached.combatTurn,
        pveStatus: reached.pveStatus,
        book1BossSkill: reached.book1BossSkill,
        aswangSkill: reached.aswangSkill,
        tikbalangSkill: reached.tikbalangSkill,
        kapreSkill: reached.kapreSkill,
        playerManananggalSkill: reached.playerManananggalSkill,
        sirenaSkill: reached.sirenaSkill,
        duwendeSkill: reached.duwendeSkill,
        endgameActionsRemaining: reached.endgameActionsRemaining,
        consumedOneShotIds: reached.consumedOneShotIds,
      );
}
