import '../../../../core/models/being_attack.dart';
import '../../../../data/prototype_combat_profiles.dart';
import 'suroy_player_being.dart';
import 'suroy_pve_combat_runtime.dart';

/// Suroy-owned copy of the exact-hex movement/attack rules used by Dula.
///
/// M76.16.6 rule: copy Dula behavior first, then rewire only ownership/state.
/// This file intentionally preserves Dula's exact movement and attack-distance
/// semantics rather than approximating them with Suroy-only rules.
class SuroyDulaPveCombatRules extends SuroyPveCombatRules {
  const SuroyDulaPveCombatRules();

  @override
  int hexDistance3x10(int a, int b) {
    if (a < 0 || a >= 30 || b < 0 || b >= 30) return 999;

    final zoneA = a ~/ 6;
    final localA = a % 6;
    final rowA = 2 - (localA ~/ 2);
    final colA = zoneA * 2 + (localA % 2);

    final zoneB = b ~/ 6;
    final localB = b % 6;
    final rowB = 2 - (localB ~/ 2);
    final colB = zoneB * 2 + (localB % 2);

    final aq = colA - ((rowA - (rowA & 1)) ~/ 2);
    final bq = colB - ((rowB - (rowB & 1)) ~/ 2);

    final ax = aq;
    final az = rowA;
    final ay = -ax - az;

    final bx = bq;
    final bz = rowB;
    final by = -bx - bz;

    return ((ax - bx).abs() + (ay - by).abs() + (az - bz).abs()) ~/ 2;
  }
}

class SuroyDulaGameplayParity {
  const SuroyDulaGameplayParity._();

  static int moveAllowance(SuroyPlayerBeing being) =>
      combatProfileFor(being.kind.name).move;

  // M77.36F.2.2: expose copied-profile contract lookup without exporting the
  // internal combatProfileFor helper itself.
  static String? attackIdMatchingContract({
    required SuroyPlayerBeingKind kind,
    required int damage,
    required int maximumDistance,
  }) {
    for (final attack in combatProfileFor(kind.name).attacks) {
      if (attack.damage == damage &&
          maximumAttackDistance(attack) == maximumDistance) {
        return attack.id;
      }
    }
    return null;
  }

  static int maximumAttackDistance(BeingAttack attack) {
    switch (attack.range) {
      case AttackRange.melee:
        return 1;
      case AttackRange.range1:
        return 2;
      case AttackRange.range2:
        return 3;
    }
  }

  static BeingAttack attackFor({
    required SuroyPlayerBeingKind kind,
    required String attackId,
  }) =>
      combatProfileFor(kind.name)
          .attacks
          .firstWhere((attack) => attack.id == attackId);

  static bool canAttack({
    required int attackerHex,
    required int targetHex,
    required BeingAttack attack,
    required Map<int, Set<int>> adjacency,
  }) =>
      distance(
        attackerHex: attackerHex,
        targetHex: targetHex,
        adjacency: adjacency,
      ) <= maximumAttackDistance(attack);

  static int distance({
    required int attackerHex,
    required int targetHex,
    required Map<int, Set<int>> adjacency,
  }) {
    if (attackerHex == targetHex) return 0;
    var frontier = <int>{attackerHex};
    final visited = <int>{attackerHex};
    var steps = 0;

    while (frontier.isNotEmpty) {
      steps++;
      final next = <int>{};
      for (final hex in frontier) {
        for (final neighbor in adjacency[hex] ?? const <int>{}) {
          if (!visited.add(neighbor)) continue;
          if (neighbor == targetHex) return steps;
          next.add(neighbor);
        }
      }
      frontier = next;
    }
    return 999;
  }

  static bool isEngagedAt({
    required int hex,
    required Set<int> enemyHexes,
    required Map<int, Set<int>> adjacency,
  }) =>
      (adjacency[hex] ?? const <int>{}).any(enemyHexes.contains);

  /// Literal copy of Dula's exact-hex movement behavior:
  /// occupied hexes block entry/traversal; entering enemy adjacency ends the
  /// path; an already engaged Being may only disengage to a non-engaged
  /// adjacent empty hex.
  static Set<int> legalMovementHexes({
    required SuroyPlayerBeing being,
    required Map<int, Set<int>> adjacency,
    required Set<int> occupiedHexes,
    required Set<int> enemyHexes,
    bool newlySummoned = false,
    Set<int> additionalLegalHexes = const <int>{},
  }) {
    final origin = being.hex;
    final move = newlySummoned ? 1 : moveAllowance(being);

    final result = isEngagedAt(
      hex: origin,
      enemyHexes: enemyHexes,
      adjacency: adjacency,
    )
        ? _disengageHexes(
            origin: origin,
            adjacency: adjacency,
            occupiedHexes: occupiedHexes,
            enemyHexes: enemyHexes,
          )
        : _reachableHexes(
            origin: origin,
            move: move,
            adjacency: adjacency,
            occupiedHexes: occupiedHexes,
            enemyHexes: enemyHexes,
          );

    result.addAll(additionalLegalHexes.where(
      (hex) => !occupiedHexes.contains(hex),
    ));
    return result;
  }

  static Set<int> _reachableHexes({
    required int origin,
    required int move,
    required Map<int, Set<int>> adjacency,
    required Set<int> occupiedHexes,
    required Set<int> enemyHexes,
  }) {
    if (move < 1) return <int>{};

    final result = <int>{};
    var frontier = <int>{origin};
    final visited = <int>{origin};

    for (var step = 1; step <= move; step++) {
      final next = <int>{};
      for (final current in frontier) {
        for (final candidate in adjacency[current] ?? const <int>{}) {
          if (visited.contains(candidate) ||
              occupiedHexes.contains(candidate)) {
            continue;
          }
          visited.add(candidate);
          result.add(candidate);
          if (!isEngagedAt(
            hex: candidate,
            enemyHexes: enemyHexes,
            adjacency: adjacency,
          )) {
            next.add(candidate);
          }
        }
      }
      frontier = next;
      if (frontier.isEmpty) break;
    }
    return result;
  }

  static Set<int> _disengageHexes({
    required int origin,
    required Map<int, Set<int>> adjacency,
    required Set<int> occupiedHexes,
    required Set<int> enemyHexes,
  }) =>
      (adjacency[origin] ?? const <int>{})
          .where(
            (hex) =>
                !occupiedHexes.contains(hex) &&
                !isEngagedAt(
                  hex: hex,
                  enemyHexes: enemyHexes,
                  adjacency: adjacency,
                ),
          )
          .toSet();
}
