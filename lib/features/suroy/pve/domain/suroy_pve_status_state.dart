class SuroyPveUnitStatusEffect {
  const SuroyPveUnitStatusEffect({
    this.attackDisabledTurns = 0,
    this.movementDisabledTurns = 0,
  });

  final int attackDisabledTurns;
  final int movementDisabledTurns;

  bool get attackDisabled => attackDisabledTurns > 0;
  bool get movementDisabled => movementDisabledTurns > 0;

  SuroyPveUnitStatusEffect afterUnitTurn() {
    if (attackDisabledTurns <= 0 && movementDisabledTurns <= 0) return this;
    return SuroyPveUnitStatusEffect(
      attackDisabledTurns:
          attackDisabledTurns > 0 ? attackDisabledTurns - 1 : 0,
      movementDisabledTurns:
          movementDisabledTurns > 0 ? movementDisabledTurns - 1 : 0,
    );
  }

  SuroyPveUnitStatusEffect withAttackDisabledForAtLeast(int turns) {
    if (turns <= attackDisabledTurns) return this;
    return SuroyPveUnitStatusEffect(
      attackDisabledTurns: turns,
      movementDisabledTurns: movementDisabledTurns,
    );
  }

  SuroyPveUnitStatusEffect withMovementDisabledForAtLeast(int turns) {
    if (turns <= movementDisabledTurns) return this;
    return SuroyPveUnitStatusEffect(
      attackDisabledTurns: attackDisabledTurns,
      movementDisabledTurns: turns,
    );
  }
}

class SuroyPveStatusState {
  const SuroyPveStatusState({
    this.byEnemyId = const <String, SuroyPveUnitStatusEffect>{},
  });

  final Map<String, SuroyPveUnitStatusEffect> byEnemyId;

  SuroyPveUnitStatusEffect forEnemy(String runtimeId) =>
      byEnemyId[runtimeId] ?? const SuroyPveUnitStatusEffect();

  bool attackDisabled(String runtimeId) => forEnemy(runtimeId).attackDisabled;
  bool movementDisabled(String runtimeId) =>
      forEnemy(runtimeId).movementDisabled;

  SuroyPveStatusState disableMovementForTurns(
    String runtimeId,
    int turns,
  ) {
    if (turns <= 0) return this;
    final current = forEnemy(runtimeId);
    return SuroyPveStatusState(
      byEnemyId: Map.unmodifiable(
        <String, SuroyPveUnitStatusEffect>{
          ...byEnemyId,
          runtimeId: current.withMovementDisabledForAtLeast(turns),
        },
      ),
    );
  }

  SuroyPveStatusState disableAttackForTurns(
    String runtimeId,
    int turns,
  ) {
    if (turns <= 0) return this;
    final current = forEnemy(runtimeId);
    return SuroyPveStatusState(
      byEnemyId: Map.unmodifiable(
        <String, SuroyPveUnitStatusEffect>{
          ...byEnemyId,
          runtimeId: current.withAttackDisabledForAtLeast(turns),
        },
      ),
    );
  }

  SuroyPveStatusState afterEnemyTurn(String runtimeId) {
    final current = byEnemyId[runtimeId];
    if (current == null) return this;

    final next = current.afterUnitTurn();
    final updated = <String, SuroyPveUnitStatusEffect>{...byEnemyId};
    if (next.attackDisabledTurns <= 0 && next.movementDisabledTurns <= 0) {
      updated.remove(runtimeId);
    } else {
      updated[runtimeId] = next;
    }

    return SuroyPveStatusState(byEnemyId: Map.unmodifiable(updated));
  }

  SuroyPveStatusState withoutEnemy(String runtimeId) {
    if (!byEnemyId.containsKey(runtimeId)) return this;
    final updated = <String, SuroyPveUnitStatusEffect>{...byEnemyId}
      ..remove(runtimeId);
    return SuroyPveStatusState(byEnemyId: Map.unmodifiable(updated));
  }
}
