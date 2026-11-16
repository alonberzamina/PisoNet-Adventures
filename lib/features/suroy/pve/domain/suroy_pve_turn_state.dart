enum SuroyPveTurnPhase {
  player,
  gaba,
}

class SuroyPlayerActionUsage {
  const SuroyPlayerActionUsage({
    this.moveUsed = false,
    this.attackUsed = false,
  });

  final bool moveUsed;
  final bool attackUsed;

  SuroyPlayerActionUsage copyWith({
    bool? moveUsed,
    bool? attackUsed,
  }) {
    return SuroyPlayerActionUsage(
      moveUsed: moveUsed ?? this.moveUsed,
      attackUsed: attackUsed ?? this.attackUsed,
    );
  }
}

class SuroyPveTurnState {
  const SuroyPveTurnState({
    this.round = 1,
    this.phase = SuroyPveTurnPhase.player,
    this.usageByBeingId = const <String, SuroyPlayerActionUsage>{},
  });

  final int round;
  final SuroyPveTurnPhase phase;
  final Map<String, SuroyPlayerActionUsage> usageByBeingId;

  static SuroyPveTurnState begin(Iterable<String> activeBeingIds) {
    return SuroyPveTurnState(
      round: 1,
      phase: SuroyPveTurnPhase.player,
      usageByBeingId: Map.unmodifiable(
        <String, SuroyPlayerActionUsage>{
          for (final id in activeBeingIds) id: const SuroyPlayerActionUsage(),
        },
      ),
    );
  }

  SuroyPlayerActionUsage usageFor(String runtimeId) =>
      usageByBeingId[runtimeId] ?? const SuroyPlayerActionUsage();

  bool canMove(String runtimeId) =>
      phase == SuroyPveTurnPhase.player && !usageFor(runtimeId).moveUsed;

  bool canAttack(String runtimeId) =>
      phase == SuroyPveTurnPhase.player && !usageFor(runtimeId).attackUsed;

  SuroyPveTurnState consumeMove(String runtimeId) {
    if (!canMove(runtimeId)) return this;
    return _withUsage(
      runtimeId,
      usageFor(runtimeId).copyWith(moveUsed: true),
    );
  }

  SuroyPveTurnState consumeAttack(String runtimeId) {
    if (!canAttack(runtimeId)) return this;
    return _withUsage(
      runtimeId,
      usageFor(runtimeId).copyWith(attackUsed: true),
    );
  }

  SuroyPveTurnState beginGabaPhase() {
    if (phase == SuroyPveTurnPhase.gaba) return this;
    return SuroyPveTurnState(
      round: round,
      phase: SuroyPveTurnPhase.gaba,
      usageByBeingId: usageByBeingId,
    );
  }

  SuroyPveTurnState beginNextRound(Iterable<String> activeBeingIds) {
    return SuroyPveTurnState(
      round: round + 1,
      phase: SuroyPveTurnPhase.player,
      usageByBeingId: Map.unmodifiable(
        <String, SuroyPlayerActionUsage>{
          for (final id in activeBeingIds) id: const SuroyPlayerActionUsage(),
        },
      ),
    );
  }

  SuroyPveTurnState _withUsage(
    String runtimeId,
    SuroyPlayerActionUsage usage,
  ) {
    return SuroyPveTurnState(
      round: round,
      phase: phase,
      usageByBeingId: Map.unmodifiable(
        <String, SuroyPlayerActionUsage>{
          ...usageByBeingId,
          runtimeId: usage,
        },
      ),
    );
  }
}
