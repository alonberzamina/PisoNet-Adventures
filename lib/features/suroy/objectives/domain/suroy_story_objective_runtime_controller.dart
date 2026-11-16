import 'suroy_objective_definition.dart';
import 'suroy_objective_pressure.dart';
import 'suroy_objective_engine.dart';

enum SuroyStoryObjectiveActionKind {
  none,
  progressed,
  itemFound,
  completed,
  failed,
}

class SuroyStoryObjectiveActionResult {
  const SuroyStoryObjectiveActionResult({
    required this.state,
    required this.kind,
    this.message,
    this.pressureTrigger,
    this.pressureSequence = 0,
  });

  final SuroyObjectiveState state;
  final SuroyStoryObjectiveActionKind kind;
  final String? message;
  final SuroyObjectivePressureTrigger? pressureTrigger;
  final int pressureSequence;
}

class SuroyStoryObjectiveRuntimeController {
  const SuroyStoryObjectiveRuntimeController({
    this.engine = const SuroyObjectiveEngine(),
  });

  final SuroyObjectiveEngine engine;

  SuroyObjectiveState begin(
    SuroyObjectiveDefinition definition, {
    int seed = 1,
  }) =>
      engine.begin(definition, seed: seed);

  SuroyStoryObjectiveActionResult interactAtHex({
    required SuroyObjectiveDefinition definition,
    required SuroyObjectiveState state,
    required int currentHex,
  }) {
    if (state.finished) {
      return SuroyStoryObjectiveActionResult(
        state: state,
        kind: SuroyStoryObjectiveActionKind.none,
      );
    }

    var next = state;
    final beforeFound = state.foundItems.length;

    if (definition.kind == SuroyObjectiveKind.searchRetrieval) {
      next = engine.inspectHex(definition, next, currentHex);
    }

    if (definition.extractionHex == currentHex) {
      next = engine.reachExtraction(definition, next, currentHex);
    }

    if (next.status == SuroyObjectiveStatus.completed) {
      return SuroyStoryObjectiveActionResult(
        state: next,
        kind: SuroyStoryObjectiveActionKind.completed,
        message: 'Objective complete.',
      );
    }

    if (next.status == SuroyObjectiveStatus.failed) {
      return SuroyStoryObjectiveActionResult(
        state: next,
        kind: SuroyStoryObjectiveActionKind.failed,
        message: 'Objective failed.',
      );
    }

    if (next.foundItems.length > beforeFound) {
      return SuroyStoryObjectiveActionResult(
        state: next,
        kind: SuroyStoryObjectiveActionKind.itemFound,
        message: 'Item found. Reach the extraction point.',
        pressureTrigger: SuroyObjectivePressureTrigger.onItemFound,
        pressureSequence: 1,
      );
    }

    return SuroyStoryObjectiveActionResult(
      state: next,
      kind: SuroyStoryObjectiveActionKind.none,
      message: 'Nothing found here.',
    );
  }

  /// Evaluates one completed combat round using the existing Hold Ground rule.
  /// state.round is already serialized and records the next unprocessed round.
  /// Older saves can lag combat time; process one new event, never a catch-up loop.
  SuroyStoryObjectiveActionResult completeHoldCombatRound({
    required SuroyObjectiveDefinition definition,
    required SuroyObjectiveState state,
    required int completedCombatRound,
    required int currentHex,
  }) {
    if (definition.kind != SuroyObjectiveKind.holdGround ||
        definition.id != state.definitionId ||
        state.finished ||
        completedCombatRound < 1) {
      return SuroyStoryObjectiveActionResult(
        state: state,
        kind: SuroyStoryObjectiveActionKind.none,
      );
    }
    // Legacy wave-3 QA seeds already contain all three hold steps and waves.
    // Finish that state without adding a fourth step or re-emitting pressure.
    if (state.heldRounds >= definition.holdRounds) {
      return SuroyStoryObjectiveActionResult(
        state: state.copyWith(status: SuroyObjectiveStatus.completed),
        kind: SuroyStoryObjectiveActionKind.completed,
      );
    }
    if (completedCombatRound < state.round ||
        !definition.holdHexes.contains(currentHex)) {
      return SuroyStoryObjectiveActionResult(
        state: state,
        kind: SuroyStoryObjectiveActionKind.none,
      );
    }
    return holdPosition(
      definition: definition,
      state: state.copyWith(round: completedCombatRound),
      currentHex: currentHex,
    );
  }

  SuroyStoryObjectiveActionResult holdPosition({
    required SuroyObjectiveDefinition definition,
    required SuroyObjectiveState state,
    required int currentHex,
  }) {
    if (state.finished) {
      return SuroyStoryObjectiveActionResult(
        state: state,
        kind: SuroyStoryObjectiveActionKind.none,
      );
    }

    final holding = definition.holdHexes.contains(currentHex);
    if (!holding) {
      return SuroyStoryObjectiveActionResult(
        state: state,
        kind: SuroyStoryObjectiveActionKind.none,
        message: 'Move onto the objective ground before holding position.',
      );
    }

    final next = engine.advanceRound(
      definition,
      state,
      playerHoldingRequiredHex: true,
    );

    if (next.status == SuroyObjectiveStatus.completed) {
      return SuroyStoryObjectiveActionResult(
        state: next,
        kind: SuroyStoryObjectiveActionKind.completed,
        message: 'Objective complete.',
        pressureTrigger: SuroyObjectivePressureTrigger.onHoldProgress,
        pressureSequence: next.heldRounds,
      );
    }

    if (next.status == SuroyObjectiveStatus.failed) {
      return SuroyStoryObjectiveActionResult(
        state: next,
        kind: SuroyStoryObjectiveActionKind.failed,
        message: 'Objective failed.',
      );
    }

    return SuroyStoryObjectiveActionResult(
      state: next,
      kind: SuroyStoryObjectiveActionKind.progressed,
      message: 'Position held for another round.',
      pressureTrigger: SuroyObjectivePressureTrigger.onHoldProgress,
      pressureSequence: next.heldRounds,
    );
  }
}
