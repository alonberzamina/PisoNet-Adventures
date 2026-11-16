import 'suroy_tikbalang_skill_contract.dart';

class SuroyTikbalangSkillState {
  const SuroyTikbalangSkillState({
    this.paikotIkotAppliedRoundByEnemy = const <String, int>{},
    this.ikotIkotLastUsedRoundByBeing = const <String, int>{},
  });

  final Map<String, int> paikotIkotAppliedRoundByEnemy;
  final Map<String, int> ikotIkotLastUsedRoundByBeing;

  Set<String> get activePaikotEnemyIds =>
      Set<String>.unmodifiable(paikotIkotAppliedRoundByEnemy.keys);

  bool hasPaikotIkot(String enemyId) =>
      paikotIkotAppliedRoundByEnemy.containsKey(enemyId);

  bool isIkotIkotOnCooldown(String runtimeId, int round) {
    final used = ikotIkotLastUsedRoundByBeing[runtimeId];
    if (used == null) return false;
    return round < used + SuroyTikbalangSkillContract.ikotIkotReuseRounds;
  }

  int? ikotIkotReadyRound(String runtimeId) {
    final used = ikotIkotLastUsedRoundByBeing[runtimeId];
    if (used == null) return null;
    return used + SuroyTikbalangSkillContract.ikotIkotReuseRounds;
  }

  SuroyTikbalangSkillState useIkotIkot({
    required String runtimeId,
    required int round,
    required Iterable<String> enemyIds,
  }) {
    final paikot = <String, int>{...paikotIkotAppliedRoundByEnemy};
    for (final enemyId in enemyIds) {
      // Reapplication never extends an existing Paikot-ikot lifetime.
      paikot.putIfAbsent(enemyId, () => round);
    }

    return SuroyTikbalangSkillState(
      paikotIkotAppliedRoundByEnemy: Map.unmodifiable(paikot),
      ikotIkotLastUsedRoundByBeing: Map.unmodifiable(
        <String, int>{
          ...ikotIkotLastUsedRoundByBeing,
          runtimeId: round,
        },
      ),
    );
  }

  SuroyTikbalangSkillState consumePaikotForMoves(
    Iterable<String> movedEnemyIds,
  ) {
    final moved = movedEnemyIds.toSet();
    if (moved.isEmpty) return this;

    final paikot = <String, int>{
      for (final entry in paikotIkotAppliedRoundByEnemy.entries)
        if (!moved.contains(entry.key)) entry.key: entry.value,
    };

    return SuroyTikbalangSkillState(
      paikotIkotAppliedRoundByEnemy: Map.unmodifiable(paikot),
      ikotIkotLastUsedRoundByBeing: ikotIkotLastUsedRoundByBeing,
    );
  }

  SuroyTikbalangSkillState beginPlayerRound(int round) {
    final paikot = <String, int>{
      for (final entry in paikotIkotAppliedRoundByEnemy.entries)
        if (round <
            entry.value + SuroyTikbalangSkillContract.paikotIkotLifetimeRounds)
          entry.key: entry.value,
    };

    return SuroyTikbalangSkillState(
      paikotIkotAppliedRoundByEnemy: Map.unmodifiable(paikot),
      ikotIkotLastUsedRoundByBeing: ikotIkotLastUsedRoundByBeing,
    );
  }
}
