import 'dart:math' as math;

import 'suroy_objective_definition.dart';

enum SuroyObjectiveStatus {
  active,
  completed,
  failed,
}

class SuroyObjectiveState {
  const SuroyObjectiveState({
    required this.definitionId,
    required this.status,
    required this.round,
    required this.heldRounds,
    required this.foundItems,
    required this.itemHexes,
    required this.eliminations,
    required this.ritualsDisrupted,
    required this.survivalRounds,
    required this.reachedExtraction,
    required this.reachedEscape,
    required this.defenseIntact,
  });

  final String definitionId;
  final SuroyObjectiveStatus status;
  final int round;
  final int heldRounds;
  final Set<String> foundItems;
  final Map<String, int> itemHexes;
  final int eliminations;
  final int ritualsDisrupted;
  final int survivalRounds;
  final bool reachedExtraction;
  final bool reachedEscape;
  final bool defenseIntact;

  bool get finished => status != SuroyObjectiveStatus.active;

  SuroyObjectiveState copyWith({
    SuroyObjectiveStatus? status,
    int? round,
    int? heldRounds,
    Set<String>? foundItems,
    Map<String, int>? itemHexes,
    int? eliminations,
    int? ritualsDisrupted,
    int? survivalRounds,
    bool? reachedExtraction,
    bool? reachedEscape,
    bool? defenseIntact,
  }) =>
      SuroyObjectiveState(
        definitionId: definitionId,
        status: status ?? this.status,
        round: round ?? this.round,
        heldRounds: heldRounds ?? this.heldRounds,
        foundItems: foundItems ?? this.foundItems,
        itemHexes: itemHexes ?? this.itemHexes,
        eliminations: eliminations ?? this.eliminations,
        ritualsDisrupted: ritualsDisrupted ?? this.ritualsDisrupted,
        survivalRounds: survivalRounds ?? this.survivalRounds,
        reachedExtraction: reachedExtraction ?? this.reachedExtraction,
        reachedEscape: reachedEscape ?? this.reachedEscape,
        defenseIntact: defenseIntact ?? this.defenseIntact,
      );
}

class SuroyObjectiveEngine {
  const SuroyObjectiveEngine();

  SuroyObjectiveState begin(
    SuroyObjectiveDefinition definition, {
    int seed = 1,
  }) {
    final itemHexes = <String, int>{};

    if (definition.kind == SuroyObjectiveKind.searchRetrieval &&
        definition.itemId != null &&
        definition.possibleItemHexes.isNotEmpty) {
      final candidates = definition.possibleItemHexes.toList()..sort();
      final random = math.Random(seed);
      final required = definition.requiredItemCount <= 0
          ? 1
          : definition.requiredItemCount;

      for (var index = 0; index < required; index++) {
        final hex = definition.randomizedPlacement
            ? candidates[random.nextInt(candidates.length)]
            : candidates[index % candidates.length];
        final itemKey = required == 1
            ? definition.itemId!
            : '${definition.itemId}.$index';
        itemHexes[itemKey] = hex;
      }
    }

    return SuroyObjectiveState(
      definitionId: definition.id,
      status: SuroyObjectiveStatus.active,
      round: 1,
      heldRounds: 0,
      foundItems: const <String>{},
      itemHexes: itemHexes,
      eliminations: 0,
      ritualsDisrupted: 0,
      survivalRounds: 0,
      reachedExtraction: false,
      reachedEscape: false,
      defenseIntact: true,
    );
  }

  SuroyObjectiveState advanceRound(
    SuroyObjectiveDefinition definition,
    SuroyObjectiveState state, {
    bool playerHoldingRequiredHex = false,
  }) {
    if (state.finished) return state;

    final nextRound = state.round + 1;
    var next = state.copyWith(
      round: nextRound,
      survivalRounds: state.survivalRounds + 1,
      heldRounds: playerHoldingRequiredHex
          ? state.heldRounds + 1
          : state.heldRounds,
    );

    final limit = definition.timeLimitRounds;
    if (limit != null && next.round > limit && !_isComplete(definition, next)) {
      return next.copyWith(status: SuroyObjectiveStatus.failed);
    }

    if (_isComplete(definition, next)) {
      return next.copyWith(status: SuroyObjectiveStatus.completed);
    }

    return next;
  }

  SuroyObjectiveState inspectHex(
    SuroyObjectiveDefinition definition,
    SuroyObjectiveState state,
    int hex,
  ) {
    if (state.finished) return state;

    final found = <String>{...state.foundItems};
    for (final entry in state.itemHexes.entries) {
      if (entry.value == hex) {
        found.add(entry.key);
      }
    }

    final next = state.copyWith(foundItems: found);

    if (_isComplete(definition, next)) {
      return next.copyWith(status: SuroyObjectiveStatus.completed);
    }

    return next;
  }

  SuroyObjectiveState reachExtraction(
    SuroyObjectiveDefinition definition,
    SuroyObjectiveState state,
    int hex,
  ) {
    if (state.finished) return state;

    final reached = definition.extractionHex != null &&
        hex == definition.extractionHex;

    final next = state.copyWith(
      reachedExtraction: reached || state.reachedExtraction,
      reachedEscape: reached || state.reachedEscape,
    );

    if (_isComplete(definition, next)) {
      return next.copyWith(status: SuroyObjectiveStatus.completed);
    }

    return next;
  }

  SuroyObjectiveState registerElimination(
    SuroyObjectiveDefinition definition,
    SuroyObjectiveState state, {
    String? targetId,
  }) {
    if (state.finished) return state;

    final qualifies = definition.kind != SuroyObjectiveKind.hunt ||
        targetId == null ||
        definition.huntTargetIds.contains(targetId);

    if (!qualifies) return state;

    final next = state.copyWith(
      eliminations: state.eliminations + 1,
    );

    return _isComplete(definition, next)
        ? next.copyWith(status: SuroyObjectiveStatus.completed)
        : next;
  }

  SuroyObjectiveState registerRitualDisruption(
    SuroyObjectiveDefinition definition,
    SuroyObjectiveState state,
    int hex,
  ) {
    if (state.finished || !definition.ritualHexes.contains(hex)) {
      return state;
    }

    final next = state.copyWith(
      ritualsDisrupted: state.ritualsDisrupted + 1,
    );

    return _isComplete(definition, next)
        ? next.copyWith(status: SuroyObjectiveStatus.completed)
        : next;
  }

  SuroyObjectiveState failDefense(
    SuroyObjectiveState state,
  ) {
    if (state.finished) return state;
    return state.copyWith(
      defenseIntact: false,
      status: SuroyObjectiveStatus.failed,
    );
  }

  bool _isComplete(
    SuroyObjectiveDefinition definition,
    SuroyObjectiveState state,
  ) {
    switch (definition.kind) {
      case SuroyObjectiveKind.holdGround:
        return state.heldRounds >= definition.holdRounds;

      case SuroyObjectiveKind.searchRetrieval:
        final required = definition.requiredItemCount <= 0
            ? 1
            : definition.requiredItemCount;
        final foundEnough = state.foundItems.length >= required;
        final extractionRequired = definition.extractionHex != null ||
            definition.carrierRules.carrierMustReachExtraction;
        return foundEnough &&
            (!extractionRequired || state.reachedExtraction);

      case SuroyObjectiveKind.survival:
        return state.survivalRounds >= definition.requiredSurvivalRounds;

      case SuroyObjectiveKind.defense:
        return state.defenseIntact &&
            state.survivalRounds >= definition.requiredSurvivalRounds;

      case SuroyObjectiveKind.escape:
        return state.reachedEscape;

      case SuroyObjectiveKind.hunt:
        return state.eliminations >=
            (definition.requiredEliminations <= 0
                ? definition.huntTargetIds.length
                : definition.requiredEliminations);

      case SuroyObjectiveKind.extermination:
        return state.eliminations >= definition.requiredEliminations;

      case SuroyObjectiveKind.ritualDisruption:
        return state.ritualsDisrupted >=
            definition.requiredRitualDisruptions;

      case SuroyObjectiveKind.bossObjective:
        return false;
    }
  }
}
