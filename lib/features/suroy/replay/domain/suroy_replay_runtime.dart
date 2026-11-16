import '../../objectives/domain/suroy_objective_definition.dart';
import '../../objectives/domain/suroy_objective_engine.dart';
import '../../objectives/domain/suroy_objective_pressure.dart';
import '../../objectives/domain/suroy_objective_pressure_engine.dart';
import '../../pve/domain/suroy_book1_pve_spawn_catalog.dart';
import '../../pve/domain/suroy_encounter_difficulty.dart';
import '../../pve/domain/suroy_pve_runtime.dart';
import 'suroy_replay_completion_audit.dart';
import 'suroy_replay_scenario.dart';
import 'suroy_replay_session.dart';

class SuroyReplayActionResult {
  const SuroyReplayActionResult({
    required this.session,
    required this.message,
    this.spawnedEnemyIds = const <String>{},
  });

  final SuroyReplaySession session;
  final String message;
  final Set<String> spawnedEnemyIds;
}

class SuroyReplayRuntime {
  const SuroyReplayRuntime({
    this.objectives = const SuroyObjectiveEngine(),
    this.pressure = const SuroyObjectivePressureEngine(),
    this.pve = const SuroyPveRuntime(),
  });

  final SuroyObjectiveEngine objectives;
  final SuroyObjectivePressureEngine pressure;
  final SuroyPveRuntime pve;

  SuroyReplaySession beginLostKey({
    required int seed,
    SuroyEncounterDifficulty difficulty = SuroyEncounterDifficulty.normal,
  }) =>
      beginScenario(
        scenario: SuroyReplayScenarioCatalog.lostKey(
          difficulty: difficulty,
        ),
        seed: seed,
        difficulty: difficulty,
      );

  SuroyReplaySession beginById({
    required String scenarioId,
    required int seed,
    SuroyEncounterDifficulty difficulty = SuroyEncounterDifficulty.normal,
  }) =>
      beginScenario(
        scenario: SuroyReplayScenarioCatalog.byId(
          scenarioId,
          difficulty: difficulty,
        ),
        seed: seed,
        difficulty: difficulty,
      );

  SuroyReplaySession beginScenario({
    required SuroyReplayScenarioDefinition scenario,
    required int seed,
    required SuroyEncounterDifficulty difficulty,
  }) {
    const SuroyReplayCompletionAudit().requirePlayable(scenario);

    var session = SuroyReplaySession(
      scenario: scenario,
      difficulty: difficulty,
      seed: seed,
      objectiveState: objectives.begin(scenario.objective, seed: seed),
      pressureState: const SuroyObjectivePressureState(),
      pveState: const SuroyPveRuntimeState(),
    );

    session = _emit(
      session,
      trigger: SuroyObjectivePressureTrigger.onObjectiveStart,
      sequences: const <int>[1],
      reservedHexes: const <int>{},
    ).session;
    return session;
  }

  SuroyReplayActionResult searchAtHex({
    required SuroyReplaySession session,
    required int hex,
    required String? carrierBeingId,
  }) {
    if (session.completed || session.failed) {
      return SuroyReplayActionResult(
        session: session,
        message: 'Replay run is already finished.',
      );
    }
    if (carrierBeingId == null || carrierBeingId.isEmpty) {
      return SuroyReplayActionResult(
        session: session,
        message: 'An active allied Being must carry the key.',
      );
    }

    final before = session.objectiveState.foundItems.length;
    final inspected = objectives.inspectHex(
      session.scenario.objective,
      session.objectiveState,
      hex,
    );
    if (inspected.foundItems.length == before) {
      return SuroyReplayActionResult(
        session: session.copyWith(objectiveState: inspected),
        message: 'Nothing found here.',
      );
    }

    var next = session.copyWith(
      objectiveState: inspected,
      carrierBeingId: carrierBeingId,
    );
    final emitted = _emit(
      next,
      trigger: SuroyObjectivePressureTrigger.onItemFound,
      sequences: const <int>[1, 2],
      reservedHexes: <int>{hex},
    );
    next = emitted.session;

    return SuroyReplayActionResult(
      session: next,
      message: 'Lost Key recovered. Reach extraction with the carrier.',
      spawnedEnemyIds: emitted.spawnedEnemyIds,
    );
  }

  SuroyReplayActionResult reachExtraction({
    required SuroyReplaySession session,
    required int hex,
    required String carrierBeingId,
  }) {
    if (!session.hasKey) {
      return SuroyReplayActionResult(
        session: session,
        message: 'Recover the Lost Key before extracting.',
      );
    }
    if (session.carrierBeingId != carrierBeingId) {
      return SuroyReplayActionResult(
        session: session,
        message: 'The Key carrier must reach extraction.',
      );
    }
    if (session.scenario.objective.extractionHex != hex) {
      return SuroyReplayActionResult(
        session: session,
        message: 'This is not the extraction hex.',
      );
    }

    final completed = objectives.reachExtraction(
      session.scenario.objective,
      session.objectiveState,
      hex,
    );
    var next = session.copyWith(objectiveState: completed);
    final emitted = _emit(
      next,
      trigger: SuroyObjectivePressureTrigger.onExtractionReached,
      sequences: const <int>[1],
      reservedHexes: <int>{hex},
    );
    next = emitted.session;

    return SuroyReplayActionResult(
      session: next,
      message: next.completed
          ? 'Lost Key extracted. Replay complete.'
          : 'Extraction reached.',
      spawnedEnemyIds: emitted.spawnedEnemyIds,
    );
  }

  SuroyReplayActionResult defeatEnemy({
    required SuroyReplaySession session,
    required String enemyId,
  }) {
    final before = session.pveState.enemies[enemyId];
    final nextState = pve.defeatEnemy(session.pveState, enemyId);
    final changed =
        before != null && before.isActive && !(nextState.enemies[enemyId]?.isActive ?? true);
    var nextObjective = session.objectiveState;
    if (changed) {
      nextObjective = objectives.registerElimination(
        session.scenario.objective,
        nextObjective,
        targetId: enemyId,
      );
    }

    return SuroyReplayActionResult(
      session: session.copyWith(
        pveState: nextState,
        objectiveState: nextObjective,
      ),
      message: changed ? 'GABA Being defeated.' : 'No active GABA target.',
    );
  }

  SuroyReplayActionResult defeatCarrier({
    required SuroyReplaySession session,
    required String beingId,
  }) {
    if (session.carrierBeingId != beingId ||
        !session.scenario.objective.carrierRules.dropOnDefeat) {
      return SuroyReplayActionResult(
        session: session,
        message: 'No carried replay item was dropped.',
      );
    }

    final dropped = session.objectiveState.copyWith(
      foundItems: const <String>{},
      reachedExtraction: false,
    );
    return SuroyReplayActionResult(
      session: session.copyWith(
        objectiveState: dropped,
        clearCarrier: true,
      ),
      message: 'Lost Key dropped. Search the marked location again.',
    );
  }


  SuroyReplayActionResult advanceObjectiveRound({
    required SuroyReplaySession session,
    bool playerHoldingRequiredHex = false,
    bool defenseIntact = true,
  }) {
    if (session.completed || session.failed) {
      return SuroyReplayActionResult(
        session: session,
        message: 'Replay run is already finished.',
      );
    }

    var nextObjective = defenseIntact
        ? session.objectiveState
        : objectives.failDefense(session.objectiveState);

    if (!nextObjective.finished) {
      nextObjective = objectives.advanceRound(
        session.scenario.objective,
        nextObjective,
        playerHoldingRequiredHex: playerHoldingRequiredHex,
      );
    }

    var next = session.copyWith(objectiveState: nextObjective);
    if (!next.failed) {
      final progressSequence = _progressSequence(next);
      if (progressSequence > 0) {
        next = _emit(
          next,
          trigger: SuroyObjectivePressureTrigger.onHoldProgress,
          sequences: <int>[progressSequence],
          reservedHexes: const <int>{},
        ).session;
      }
    }

    return SuroyReplayActionResult(
      session: next,
      message: next.completed
          ? 'Replay objective complete.'
          : next.failed
              ? 'Replay objective failed.'
              : 'Replay objective advanced.',
    );
  }

  SuroyReplayActionResult holdAtHex({
    required SuroyReplaySession session,
    required int hex,
  }) {
    final definition = session.scenario.objective;
    final holding = definition.holdHexes.contains(hex);
    return advanceObjectiveRound(
      session: session,
      playerHoldingRequiredHex: holding,
    );
  }

  SuroyReplayActionResult reachEscape({
    required SuroyReplaySession session,
    required int hex,
  }) {
    final nextObjective = objectives.reachExtraction(
      session.scenario.objective,
      session.objectiveState,
      hex,
    );
    return SuroyReplayActionResult(
      session: session.copyWith(objectiveState: nextObjective),
      message: nextObjective.finished
          ? 'Escape complete.'
          : 'The escape point has not been reached.',
    );
  }

  SuroyReplayActionResult disruptRitual({
    required SuroyReplaySession session,
    required int hex,
  }) {
    final before = session.objectiveState.ritualsDisrupted;
    final nextObjective = objectives.registerRitualDisruption(
      session.scenario.objective,
      session.objectiveState,
      hex,
    );
    var next = session.copyWith(objectiveState: nextObjective);

    if (nextObjective.ritualsDisrupted > before && !next.failed) {
      next = _emit(
        next,
        trigger: SuroyObjectivePressureTrigger.onHoldProgress,
        sequences: <int>[nextObjective.ritualsDisrupted],
        reservedHexes: <int>{hex},
      ).session;
    }

    return SuroyReplayActionResult(
      session: next,
      message: nextObjective.ritualsDisrupted > before
          ? nextObjective.finished
              ? 'Final GABA knot disrupted. Replay complete.'
              : 'GABA knot disrupted.'
          : 'There is no active ritual to disrupt here.',
    );
  }

  SuroyReplayActionResult failDefense(SuroyReplaySession session) {
    final failed = objectives.failDefense(session.objectiveState);
    return SuroyReplayActionResult(
      session: session.copyWith(objectiveState: failed),
      message: 'Defense objective failed.',
    );
  }

  int _progressSequence(SuroyReplaySession session) {
    switch (session.scenario.objective.kind) {
      case SuroyObjectiveKind.holdGround:
        return session.objectiveState.heldRounds;
      case SuroyObjectiveKind.ritualDisruption:
        return session.objectiveState.ritualsDisrupted;
      case SuroyObjectiveKind.survival:
      case SuroyObjectiveKind.defense:
      case SuroyObjectiveKind.escape:
        return session.objectiveState.survivalRounds;
      case SuroyObjectiveKind.searchRetrieval:
      case SuroyObjectiveKind.hunt:
      case SuroyObjectiveKind.extermination:
      case SuroyObjectiveKind.bossObjective:
        return 0;
    }
  }

  SuroyReplaySession retry(SuroyReplaySession session) =>
      beginScenario(
        scenario: session.scenario,
        seed: session.seed,
        difficulty: session.difficulty,
      );

  bool mayCommitCanonicalStory(SuroyReplaySession session) =>
      session.scenario.canonicalStoryMutationAllowed;

  SuroyReplayActionResult _emit(
    SuroyReplaySession session, {
    required SuroyObjectivePressureTrigger trigger,
    required List<int> sequences,
    required Set<int> reservedHexes,
  }) {
    var pressureState = session.pressureState;
    var pveState = session.pveState;
    final spawnedIds = <String>{};

    for (final sequence in sequences) {
      final resolved = pressure.resolve(
        profile: session.scenario.pressure,
        state: pressureState,
        trigger: trigger,
        progressSequence: sequence,
      );
      pressureState = resolved.state;

      for (final directive in resolved.directives) {
        final spawn = pve.applyDirective(
          state: pveState,
          directive: directive,
          spawnCandidates:
              SuroyBook1PveSpawnCatalog.defaultEdgeCandidates,
          seed: session.seed,
          reservedHexes: reservedHexes,
        );
        pveState = spawn.state;
        spawnedIds.addAll(spawn.spawned.map((enemy) => enemy.runtimeId));
      }
    }

    return SuroyReplayActionResult(
      session: session.copyWith(
        pressureState: pressureState,
        pveState: pveState,
      ),
      message: spawnedIds.isEmpty
          ? 'No replay pressure emitted.'
          : 'Replay pressure emitted.',
      spawnedEnemyIds: Set<String>.unmodifiable(spawnedIds),
    );
  }
}
