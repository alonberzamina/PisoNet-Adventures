import 'suroy_player_party_runtime.dart';

enum SuroyPlayerBeingMoveStatus {
  moved,
  noActiveBeing,
  inaccessible,
  notAdjacent,
  occupied,
}

class SuroyPlayerBeingMoveResult {
  const SuroyPlayerBeingMoveResult({
    required this.status,
    required this.party,
    required this.message,
  });

  final SuroyPlayerBeingMoveStatus status;
  final SuroyPlayerPartyState party;
  final String message;

  bool get moved => status == SuroyPlayerBeingMoveStatus.moved;
}

class SuroyPlayerBeingMovementService {
  const SuroyPlayerBeingMovementService();

  SuroyPlayerBeingMoveResult move({
    required SuroyPlayerPartyState party,
    required String runtimeId,
    required int targetHex,
    required Map<int, Set<int>> adjacency,
    required bool targetAccessible,
    required Set<int> hostileOccupiedHexes,
    Set<int> specialReachableHexes = const <int>{},
  }) {
    final being = party.beings[runtimeId];

    if (being == null || !being.isActive) {
      return SuroyPlayerBeingMoveResult(
        status: SuroyPlayerBeingMoveStatus.noActiveBeing,
        party: party,
        message: 'No active allied Being is selected.',
      );
    }

    if (!targetAccessible) {
      return SuroyPlayerBeingMoveResult(
        status: SuroyPlayerBeingMoveStatus.inaccessible,
        party: party,
        message: 'That hex is not accessible in the current story.',
      );
    }

    final normallyAdjacent =
        (adjacency[being.hex] ?? const <int>{}).contains(targetHex);
    final specialReachable = specialReachableHexes.contains(targetHex);

    if (!normallyAdjacent && !specialReachable) {
      return SuroyPlayerBeingMoveResult(
        status: SuroyPlayerBeingMoveStatus.notAdjacent,
        party: party,
        message: 'Move the Being one adjacent hex at a time.',
      );
    }

    final alliedOccupied = <int>{
      for (final other in party.activeBeings)
        if (other.runtimeId != runtimeId) ...other.occupiedHexes,
    };

    final ownLowerBodyOccupied =
        being.hasSplitBody &&
        being.secondaryHex != being.hex &&
        being.secondaryHex == targetHex;

    if (alliedOccupied.contains(targetHex) ||
        ownLowerBodyOccupied ||
        hostileOccupiedHexes.contains(targetHex)) {
      return SuroyPlayerBeingMoveResult(
        status: SuroyPlayerBeingMoveStatus.occupied,
        party: party,
        message: 'That hex is occupied.',
      );
    }

    final next = const SuroyPlayerPartyRuntime().move(
      state: party,
      runtimeId: runtimeId,
      destinationHex: targetHex,
    );

    return SuroyPlayerBeingMoveResult(
      status: SuroyPlayerBeingMoveStatus.moved,
      party: next,
      message: '${being.kind.name.toUpperCase()} moved.',
    );
  }
}
