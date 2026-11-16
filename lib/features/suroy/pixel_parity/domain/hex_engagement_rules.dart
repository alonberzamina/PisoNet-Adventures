import '../../../../core/models/being_attack.dart';
import '../core/approved_court_3x10_foundation.dart';
import '../../../../core/enums/affinity_type.dart';

class HexTerrainDefinition {
  const HexTerrainDefinition({
    required this.displayNumber,
    required this.primaryAffinity,
    this.secondaryAffinities=const <AffinityType>{},
  });
  final int displayNumber;
  final AffinityType primaryAffinity;
  final Set<AffinityType> secondaryAffinities;
  Set<AffinityType> get affinities=><AffinityType>{primaryAffinity,...secondaryAffinities};
}

/// Court 15's exact-hex rules. The legacy renderer stores six hexes per zone;
/// these helpers expose them as a connected pointy-top, odd-row 3 x 10 court.
class HexEngagementRules {
  HexEngagementRules._();

  static const courtId = 'siquijor_hex_15';
  static const rowCount = SuroyPixelCourt3x10Foundation.rowCount;
  static const columnCount = SuroyPixelCourt3x10Foundation.columnCount;
  static const hexCount = SuroyPixelCourt3x10Foundation.hexCount;

  static bool isValidHex(int hex) =>
      SuroyPixelCourt3x10Foundation.isValidHex(hex);

  static (int row, int column) coordinates(int globalHex) =>
      SuroyPixelCourt3x10Foundation.coordinates(globalHex);

  static int globalHexAt(int row, int column) =>
      SuroyPixelCourt3x10Foundation.globalHexAt(row, column);

  static int displayNumber(int globalHex) {
    final point = coordinates(globalHex);
    return point.$1 * 10 + point.$2 + 1;
  }

  /// Court 15's approved immutable affinity map, keyed by visible 1–30 labels.
  static HexTerrainDefinition terrainAt(int globalHex) {
    final display=displayNumber(globalHex);
    return switch(display){
      1=>const HexTerrainDefinition(displayNumber:1,primaryAffinity:AffinityType.forest,secondaryAffinities:<AffinityType>{AffinityType.village}),
      2=>const HexTerrainDefinition(displayNumber:2,primaryAffinity:AffinityType.village),
      3=>const HexTerrainDefinition(displayNumber:3,primaryAffinity:AffinityType.village),
      4=>const HexTerrainDefinition(displayNumber:4,primaryAffinity:AffinityType.forest),
      5=>const HexTerrainDefinition(displayNumber:5,primaryAffinity:AffinityType.forest),
      6=>const HexTerrainDefinition(displayNumber:6,primaryAffinity:AffinityType.clearing),
      7=>const HexTerrainDefinition(displayNumber:7,primaryAffinity:AffinityType.coast,secondaryAffinities:<AffinityType>{AffinityType.clearing}),
      8=>const HexTerrainDefinition(displayNumber:8,primaryAffinity:AffinityType.water,secondaryAffinities:<AffinityType>{AffinityType.coast}),
      9=>const HexTerrainDefinition(displayNumber:9,primaryAffinity:AffinityType.water),
      10=>const HexTerrainDefinition(displayNumber:10,primaryAffinity:AffinityType.water),
      11=>const HexTerrainDefinition(displayNumber:11,primaryAffinity:AffinityType.village),
      12=>const HexTerrainDefinition(displayNumber:12,primaryAffinity:AffinityType.village),
      13=>const HexTerrainDefinition(displayNumber:13,primaryAffinity:AffinityType.forest),
      14=>const HexTerrainDefinition(displayNumber:14,primaryAffinity:AffinityType.forest),
      15=>const HexTerrainDefinition(displayNumber:15,primaryAffinity:AffinityType.clearing),
      16=>const HexTerrainDefinition(displayNumber:16,primaryAffinity:AffinityType.clearing),
      17=>const HexTerrainDefinition(displayNumber:17,primaryAffinity:AffinityType.clearing,secondaryAffinities:<AffinityType>{AffinityType.coast}),
      18=>const HexTerrainDefinition(displayNumber:18,primaryAffinity:AffinityType.coast,secondaryAffinities:<AffinityType>{AffinityType.water}),
      19=>const HexTerrainDefinition(displayNumber:19,primaryAffinity:AffinityType.water),
      20=>const HexTerrainDefinition(displayNumber:20,primaryAffinity:AffinityType.water),
      21=>const HexTerrainDefinition(displayNumber:21,primaryAffinity:AffinityType.forest,secondaryAffinities:<AffinityType>{AffinityType.village}),
      22=>const HexTerrainDefinition(displayNumber:22,primaryAffinity:AffinityType.village,secondaryAffinities:<AffinityType>{AffinityType.forest}),
      23=>const HexTerrainDefinition(displayNumber:23,primaryAffinity:AffinityType.village,secondaryAffinities:<AffinityType>{AffinityType.forest}),
      24=>const HexTerrainDefinition(displayNumber:24,primaryAffinity:AffinityType.forest),
      25=>const HexTerrainDefinition(displayNumber:25,primaryAffinity:AffinityType.clearing,secondaryAffinities:<AffinityType>{AffinityType.forest}),
      26=>const HexTerrainDefinition(displayNumber:26,primaryAffinity:AffinityType.clearing),
      27=>const HexTerrainDefinition(displayNumber:27,primaryAffinity:AffinityType.clearing),
      28=>const HexTerrainDefinition(displayNumber:28,primaryAffinity:AffinityType.coast),
      29=>const HexTerrainDefinition(displayNumber:29,primaryAffinity:AffinityType.water,secondaryAffinities:<AffinityType>{AffinityType.coast}),
      30=>const HexTerrainDefinition(displayNumber:30,primaryAffinity:AffinityType.water),
      _=>throw RangeError.range(display,1,30,'displayNumber'),
    };
  }

  static Set<int> adjacentHexes(int globalHex) =>
      SuroyPixelCourt3x10Foundation.adjacentHexes(globalHex);

  static int distance(int from, int to) {
    if (!isValidHex(from) || !isValidHex(to)) return 999;
    final a = coordinates(from);
    final b = coordinates(to);
    final aq = a.$2 - ((a.$1 - (a.$1 & 1)) ~/ 2);
    final bq = b.$2 - ((b.$1 - (b.$1 & 1)) ~/ 2);
    final ax = aq, az = a.$1, ay = -ax - az;
    final bx = bq, bz = b.$1, by = -bx - bz;
    return ((ax - bx).abs() + (ay - by).abs() + (az - bz).abs()) ~/ 2;
  }

  static bool isEngagedAt(int hex, Set<int> enemyHexes) =>
      adjacentHexes(hex).any(enemyHexes.contains);

  static bool sirenaWaterTravelIsActive({
    required String beingId,
    required int origin,
    bool temporaryWaterAffinity = false,
  }) => beingId == 'sirena' &&
      isValidHex(origin) &&
      (temporaryWaterAffinity ||
          terrainAt(origin).affinities.contains(AffinityType.water));

  static bool hexHasWaterAffinity(
    int hex, {
    Set<int> temporaryWaterHexes = const <int>{},
  }) =>
      isValidHex(hex) &&
      (temporaryWaterHexes.contains(hex) ||
          terrainAt(hex).affinities.contains(AffinityType.water));

  /// Water Travel follows an unbroken chain of Water-affinity hexes.
  /// Occupied hexes block both entry and traversal.
  static Set<int> reachableWaterHexes({
    required int origin,
    required int move,
    required Set<int> occupiedHexes,
    Set<int> temporaryWaterHexes = const <int>{},
  }) {
    if (move < 1 ||
        !hexHasWaterAffinity(
          origin,
          temporaryWaterHexes: temporaryWaterHexes,
        )) {
      return const <int>{};
    }
    final result = <int>{};
    var frontier = <int>{origin};
    final visited = <int>{origin};
    for (var step = 1; step <= move; step++) {
      final next = <int>{};
      for (final current in frontier) {
        for (final candidate in adjacentHexes(current)) {
          if (visited.contains(candidate) ||
              occupiedHexes.contains(candidate) ||
              !hexHasWaterAffinity(
                candidate,
                temporaryWaterHexes: temporaryWaterHexes,
              )) {
            continue;
          }
          visited.add(candidate);
          result.add(candidate);
          next.add(candidate);
        }
      }
      frontier = next;
      if (frontier.isEmpty) break;
    }
    return result;
  }

  static int movementAllowance({
    required String beingId,
    required int origin,
    required int baseMove,
    required bool newlySummoned,
    bool temporaryWaterAffinity = false,
  }) {
    if (newlySummoned) return 1;
    return sirenaWaterTravelIsActive(
          beingId: beingId,
          origin: origin,
          temporaryWaterAffinity: temporaryWaterAffinity,
        )
        ? 3
        : baseMove;
  }

  /// Court 15 movement authority shared by presentation, AI, and LAN host.
  /// Sirena Water Travel ignores engagement path-stopping only across a
  /// connected Water-affinity route. Occupied hexes block entry and traversal.
  static Set<int> legalMovementHexes({
    required String beingId,
    required int origin,
    required int baseMove,
    required bool newlySummoned,
    required Set<int> occupiedHexes,
    required Set<int> enemyHexes,
    bool temporaryWaterAffinity = false,
    Set<int> temporaryWaterHexes = const <int>{},
  }) {
    final waterTravel = sirenaWaterTravelIsActive(
      beingId: beingId,
      origin: origin,
      temporaryWaterAffinity:
          temporaryWaterAffinity || temporaryWaterHexes.contains(origin),
    );
    final ordinaryMove = newlySummoned ? 1 : baseMove;
    final ordinary = isEngagedAt(origin, enemyHexes)
        ? disengageHexes(
            origin: origin,
            occupiedHexes: occupiedHexes,
            enemyHexes: enemyHexes,
          )
        : reachableHexes(
            origin: origin,
            move: ordinaryMove,
            occupiedHexes: occupiedHexes,
            enemyHexes: enemyHexes,
          );
    if (waterTravel && !newlySummoned) {
      final waterDestinations = reachableWaterHexes(
        origin: origin,
        move: 3,
        occupiedHexes: occupiedHexes,
        temporaryWaterHexes: temporaryWaterHexes,
      );
      return ordinary..addAll(waterDestinations);
    }
    return ordinary;
  }

  /// Breadth-first movement. Occupied hexes block entry and traversal. Once a
  /// mover enters enemy adjacency, that hex is legal but the path ends there.
  static Set<int> reachableHexes({
    required int origin,
    required int move,
    required Set<int> occupiedHexes,
    required Set<int> enemyHexes,
  }) {
    if (!isValidHex(origin) || move < 1) return const <int>{};
    final result = <int>{};
    var frontier = <int>{origin};
    final visited = <int>{origin};
    for (var step = 1; step <= move; step++) {
      final next = <int>{};
      for (final current in frontier) {
        for (final candidate in adjacentHexes(current)) {
          if (visited.contains(candidate) || occupiedHexes.contains(candidate)) continue;
          visited.add(candidate);
          result.add(candidate);
          if (!isEngagedAt(candidate, enemyHexes)) next.add(candidate);
        }
      }
      frontier = next;
      if (frontier.isEmpty) break;
    }
    return result;
  }

  static Set<int> disengageHexes({
    required int origin,
    required Set<int> occupiedHexes,
    required Set<int> enemyHexes,
  }) => adjacentHexes(origin)
      .where((hex) => !occupiedHexes.contains(hex) && !isEngagedAt(hex, enemyHexes))
      .toSet();

  static int maximumAttackDistance(BeingAttack attack) => switch (attack.range) {
        AttackRange.melee => 1,
        // Legacy Range 1 reaches the next Zone beyond close combat. On the
        // exact-hex Court, Melee already consumes distance 1, so ranged tiers
        // continue outward at distances 2 and 3.
        AttackRange.range1 => 2,
        AttackRange.range2 => 3,
      };

  static bool canAttack({
    required int attackerHex,
    required int targetHex,
    required BeingAttack attack,
  }) => distance(attackerHex, targetHex) <= maximumAttackDistance(attack);

  static Set<int> hexesWithinRadius(int center,int radius){
    if(!isValidHex(center) || radius<0)return <int>{};
    final result=<int>{center};
    var frontier=<int>{center};
    for(var step=0;step<radius;step++){
      final next=<int>{};
      for(final hex in frontier){
        for(final neighbor in adjacentHexes(hex)){
          if(result.add(neighbor))next.add(neighbor);
        }
      }
      frontier=next;
      if(frontier.isEmpty)break;
    }
    return result;
  }

  /// Exact-hex replacement for legacy Zone AOE. Zone becomes radius 1;
  /// Zone + Adjacent becomes radius 2, clipped naturally by Court edges.
  static Set<int> affectedHexes({required int primaryHex,required AreaPattern area})=>switch(area){
    AreaPattern.single=><int>{primaryHex},
    AreaPattern.zone=>hexesWithinRadius(primaryHex,1),
    AreaPattern.zoneAndAdjacent=>hexesWithinRadius(primaryHex,2),
  };

  /// Court 15 Player Gates sit immediately beyond columns 0 and 9. Every
  /// attack can reach from the opposing HOME edge; ranged and ranged-AOE
  /// attacks can also reach from the adjacent NEAR column, but never CENTER.
  static bool canDirectlyAttackPlayer({
    required int attackerHex,
    required String targetPlayerId,
    required BeingAttack attack,
  }) {
    if (!isValidHex(attackerHex)) return false;
    if (targetPlayerId!='player_a' && targetPlayerId!='player_b') return false;
    final column=coordinates(attackerHex).$2;
    final edgeColumn=targetPlayerId=='player_a'?0:9;
    final rangedColumn=targetPlayerId=='player_a'?1:8;
    if (column==edgeColumn) return true;
    return attack.range!=AttackRange.melee && column==rangedColumn;
  }
}
