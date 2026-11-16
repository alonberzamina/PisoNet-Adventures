import '../../court/domain/suroy_hex_rules.dart';
import 'suroy_book1_boss_combatant.dart';
import 'suroy_book1_boss_skill_state.dart';
import 'suroy_kapre_nakaugat.dart';
import 'suroy_player_being.dart';
import 'suroy_player_party_runtime.dart';

class SuroyBook1BossPagaspasResult {
  const SuroyBook1BossPagaspasResult({
    required this.applied,
    required this.partyState,
    required this.skillState,
    required this.affectedHexes,
    required this.pushedBeingIds,
    required this.blockedBeingIds,
    required this.movedFromHexByBeingId,
    required this.movedToHexByBeingId,
  });

  final bool applied;
  final SuroyPlayerPartyState partyState;
  final SuroyBook1BossSkillState skillState;
  final Set<int> affectedHexes;
  final Set<String> pushedBeingIds;
  final Set<String> blockedBeingIds;
  final Map<String, int> movedFromHexByBeingId;
  final Map<String, int> movedToHexByBeingId;
}

class SuroyBook1BossPagaspasRuntime {
  const SuroyBook1BossPagaspasRuntime();

  SuroyBook1BossPagaspasResult resolve({
    required SuroyBook1BossCombatant boss,
    required SuroyPlayerPartyState partyState,
    required SuroyBook1BossSkillState skillState,
    required int round,
    required String mapId,
    required Iterable<int> accessibleHexes,
    required Set<int> hostileOccupiedHexes,
  }) {
    final affected = <int>{boss.hex, ...SuroyHexRules.adjacentHexes(boss.hex)};

    SuroyBook1BossPagaspasResult unchanged() =>
        SuroyBook1BossPagaspasResult(
          applied: false,
          partyState: partyState,
          skillState: skillState,
          affectedHexes: Set<int>.unmodifiable(affected),
          pushedBeingIds: const <String>{},
          blockedBeingIds: const <String>{},
          movedFromHexByBeingId: const <String, int>{},
          movedToHexByBeingId: const <String, int>{},
        );

    if (!boss.isActive ||
        skillState.isPagaspasOnCooldown(boss.runtimeId, round)) {
      return unchanged();
    }

    final accessible = accessibleHexes.toSet();
    final next = <String, SuroyPlayerBeing>{...partyState.beings};
    final pushed = <String>{};
    final blocked = <String>{};
    final movedFrom = <String, int>{};
    final movedTo = <String, int>{};
    final allies = partyState.activeBeings.toList()
      ..sort((a, b) => a.runtimeId.compareTo(b.runtimeId));

    var anyAffected = false;

    for (final original in allies) {
      final upperAffected = affected.contains(original.hex);
      final lowerAffected =
          original.hasSplitBody && affected.contains(original.secondaryHex);
      if (!upperAffected && !lowerAffected) continue;
      anyAffected = true;

      final moveUpper = upperAffected;
      final fromHex = moveUpper ? original.hex : original.secondaryHex!;

      if (original.kind == SuroyPlayerBeingKind.kapre &&
          const SuroyKapreNakaugat().isActive(
            being: original,
            mapId: mapId,
          )) {
        blocked.add(original.runtimeId);
        continue;
      }

      final occupied = <int>{...hostileOccupiedHexes};
      for (final other in next.values) {
        if (!other.isActive || other.runtimeId == original.runtimeId) continue;
        occupied.addAll(other.occupiedHexes);
      }
      if (original.hasSplitBody) {
        occupied.add(moveUpper ? original.secondaryHex! : original.hex);
      }

      final currentDistance = SuroyHexRules.distance(boss.hex, fromHex);
      final destinations = SuroyHexRules.adjacentHexes(fromHex)
          .where(accessible.contains)
          .where((hex) =>
              SuroyHexRules.distance(boss.hex, hex) == currentDistance + 1)
          .where((hex) => !occupied.contains(hex))
          .toList()
        ..sort();

      if (destinations.isEmpty) {
        blocked.add(original.runtimeId);
        continue;
      }

      final destination = destinations.first;
      final current = next[original.runtimeId] ?? original;
      next[original.runtimeId] = moveUpper
          ? current.copyWith(hex: destination)
          : current.copyWith(secondaryHex: destination);
      pushed.add(original.runtimeId);
      movedFrom[original.runtimeId] = fromHex;
      movedTo[original.runtimeId] = destination;
    }

    if (!anyAffected) return unchanged();

    return SuroyBook1BossPagaspasResult(
      applied: true,
      partyState: SuroyPlayerPartyState(
        beings: Map<String, SuroyPlayerBeing>.unmodifiable(next),
      ),
      skillState: skillState.usePagaspas(
        runtimeId: boss.runtimeId,
        round: round,
      ),
      affectedHexes: Set<int>.unmodifiable(affected),
      pushedBeingIds: Set<String>.unmodifiable(pushed),
      blockedBeingIds: Set<String>.unmodifiable(blocked),
      movedFromHexByBeingId: Map<String, int>.unmodifiable(movedFrom),
      movedToHexByBeingId: Map<String, int>.unmodifiable(movedTo),
    );
  }
}
