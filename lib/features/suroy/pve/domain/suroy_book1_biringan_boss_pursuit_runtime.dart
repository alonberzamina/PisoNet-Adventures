import '../../court/domain/suroy_hex_rules.dart';
import '../../objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'suroy_book1_boss_combatant.dart';
import 'suroy_player_party_runtime.dart';
import 'suroy_pve_runtime.dart';

class SuroyBook1BossPursuitResult {
  const SuroyBook1BossPursuitResult({
    required this.moved,
    required this.fromHex,
    required this.toHex,
    this.targetBeingId,
    this.targetHex,
  });

  final bool moved;
  final int fromHex;
  final int toHex;
  final String? targetBeingId;
  final int? targetHex;
}

/// Story-owned Biringan Manananggal pursuit.
///
/// Dula parity evidence:
/// - Upper Body moves; Lower Body is stationary.
/// - Upper Body movement allowance is 3.
/// - occupied hexes block traversal.
/// - entering enemy adjacency ends that path.
///
/// This runtime intentionally owns no generic GABA identity/state.
class SuroyBook1BiringanBossPursuitRuntime {
  const SuroyBook1BiringanBossPursuitRuntime();

  static const int manananggalUpperMoveAllowance = 3;

  SuroyBook1BossPursuitResult resolve({
    required SuroyBook1BossCombatant boss,
    required SuroyPlayerPartyState partyState,
    required Set<int> accessibleHexes,
    required Set<int> occupiedHexes,
  }) {
    final origin = boss.hex;
    if (!boss.isActive ||
        boss.boss != SuroyBook1EndgameBoss.manananggal) {
      return SuroyBook1BossPursuitResult(
        moved: false,
        fromHex: origin,
        toHex: origin,
      );
    }

    final physicalTargets = <_PursuitTarget>[];
    for (final being in partyState.activeBeings) {
      physicalTargets.add(
        _PursuitTarget(
          beingId: being.runtimeId,
          hex: being.hex,
          bodyOrder: 0,
        ),
      );
      if (being.hasSplitBody) {
        physicalTargets.add(
          _PursuitTarget(
            beingId: being.runtimeId,
            hex: being.secondaryHex!,
            bodyOrder: 1,
          ),
        );
      }
    }

    if (physicalTargets.isEmpty) {
      return SuroyBook1BossPursuitResult(
        moved: false,
        fromHex: origin,
        toHex: origin,
      );
    }

    physicalTargets.sort((a, b) {
      final distanceCompare = SuroyHexRules.distance(origin, a.hex)
          .compareTo(SuroyHexRules.distance(origin, b.hex));
      if (distanceCompare != 0) return distanceCompare;
      final idCompare = a.beingId.compareTo(b.beingId);
      if (idCompare != 0) return idCompare;
      final bodyCompare = a.bodyOrder.compareTo(b.bodyOrder);
      if (bodyCompare != 0) return bodyCompare;
      return a.hex.compareTo(b.hex);
    });
    final target = physicalTargets.first;

    final accessible = accessibleHexes
        .where(SuroyHexRules.isValidHex)
        .toSet()
      ..add(origin);
    final occupied = occupiedHexes.where((hex) => hex != origin).toSet();
    final alliedPhysicalHexes = physicalTargets.map((target) => target.hex).toSet();

    final stepsByHex = <int, int>{origin: 0};
    var frontier = <int>{origin};

    for (var step = 1;
        step <= manananggalUpperMoveAllowance && frontier.isNotEmpty;
        step++) {
      final next = <int>{};
      final orderedFrontier = frontier.toList()..sort();
      for (final current in orderedFrontier) {
        final neighbors = SuroyHexRules.adjacentHexes(current).toList()..sort();
        for (final candidate in neighbors) {
          if (!accessible.contains(candidate) ||
              occupied.contains(candidate) ||
              stepsByHex.containsKey(candidate)) {
            continue;
          }
          stepsByHex[candidate] = step;
          next.add(candidate);
        }
      }

      // Literal engagement behavior: once a path enters enemy adjacency, that
      // destination remains legal but may not be traversed through.
      frontier = <int>{
        for (final hex in next)
          if (!_isAdjacentToAny(hex, alliedPhysicalHexes)) hex,
      };
    }

    final candidates = stepsByHex.keys.where((hex) => hex != origin).toList();
    if (candidates.isEmpty) {
      return SuroyBook1BossPursuitResult(
        moved: false,
        fromHex: origin,
        toHex: origin,
        targetBeingId: target.beingId,
        targetHex: target.hex,
      );
    }

    candidates.sort((a, b) {
      final targetDistanceCompare = SuroyHexRules.distance(a, target.hex)
          .compareTo(SuroyHexRules.distance(b, target.hex));
      if (targetDistanceCompare != 0) return targetDistanceCompare;

      // If two destinations close equally, prefer the farther legal advance.
      final stepCompare = (stepsByHex[b] ?? 0).compareTo(stepsByHex[a] ?? 0);
      if (stepCompare != 0) return stepCompare;
      return a.compareTo(b);
    });

    final destination = candidates.first;
    final beforeDistance = SuroyHexRules.distance(origin, target.hex);
    final afterDistance = SuroyHexRules.distance(destination, target.hex);

    if (afterDistance >= beforeDistance) {
      return SuroyBook1BossPursuitResult(
        moved: false,
        fromHex: origin,
        toHex: origin,
        targetBeingId: target.beingId,
        targetHex: target.hex,
      );
    }

    return SuroyBook1BossPursuitResult(
      moved: true,
      fromHex: origin,
      toHex: destination,
      targetBeingId: target.beingId,
      targetHex: target.hex,
    );
  }


  SuroyPveRuntimeState applyMove({
    required SuroyPveRuntimeState state,
    required String runtimeId,
    required int destinationHex,
  }) {
    final boss = state.book1Bosses[runtimeId];
    if (boss == null ||
        !boss.isActive ||
        !SuroyHexRules.isValidHex(destinationHex) ||
        boss.hex == destinationHex) {
      return state;
    }
    final nextBosses = <String, SuroyBook1BossCombatant>{
      ...state.book1Bosses,
      runtimeId: boss.copyWith(hex: destinationHex),
    };
    return SuroyPveRuntimeState(
      enemies: state.enemies,
      book1Bosses: Map<String, SuroyBook1BossCombatant>.unmodifiable(nextBosses),
      waves: state.waves,
      completedWaveIds: state.completedWaveIds,
      nextRuntimeOrdinal: state.nextRuntimeOrdinal,
    );
  }
  bool _isAdjacentToAny(int hex, Set<int> enemyHexes) =>
      SuroyHexRules.adjacentHexes(hex).any(enemyHexes.contains);
}

class _PursuitTarget {
  const _PursuitTarget({
    required this.beingId,
    required this.hex,
    required this.bodyOrder,
  });

  final String beingId;
  final int hex;
  final int bodyOrder;
}
