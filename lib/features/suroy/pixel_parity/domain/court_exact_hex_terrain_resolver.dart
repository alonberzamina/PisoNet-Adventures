import '../../../../core/enums/affinity_type.dart';
import 'court16_davao_hex_matrix.dart';
import 'court17_biringan_hex_matrix.dart';
import 'court_definition.dart';
import 'hex_engagement_rules.dart';

/// Shared exact-hex terrain authority.
///
/// Court 15 keeps its approved immutable HexEngagementRules terrain map.
/// Court 16 supplies its own approved scattered 30-hex matrix.
/// Geometry, adjacency, distance, engagement, attack range, and Player Gates
/// remain inherited from the Court 15 HexEngagementRules foundation.
abstract final class CourtExactHexTerrainResolver {
  static Set<AffinityType> baseAffinitiesAt({
    required CourtDefinition court,
    required int globalHex,
  }) {
    if (!court.usesHexEngagement || !HexEngagementRules.isValidHex(globalHex)) {
      return const <AffinityType>{};
    }

    if (court.id == Court16DavaoHexMatrix.courtId) {
      return Court16DavaoHexMatrix.affinitiesAtGlobalHex(globalHex);
    }
    if (court.id == Court17BiringanHexMatrix.courtId) {
      return Court17BiringanHexMatrix.affinitiesAtGlobalHex(globalHex);
    }

    return HexEngagementRules.terrainAt(globalHex).affinities;
  }

  static bool hasAffinity({
    required CourtDefinition court,
    required int globalHex,
    required AffinityType affinity,
  }) =>
      baseAffinitiesAt(court: court, globalHex: globalHex).contains(affinity);

  static Set<int> waterHexesFor(CourtDefinition court) => <int>{
        for (var hex = 0; hex < HexEngagementRules.hexCount; hex++)
          if (hasAffinity(
            court: court,
            globalHex: hex,
            affinity: AffinityType.water,
          ))
            hex,
      };

  static bool sirenaWaterTravelIsActive({
    required CourtDefinition court,
    required String beingId,
    required int origin,
    Set<int> temporaryWaterHexes = const <int>{},
  }) =>
      beingId == 'sirena' &&
      HexEngagementRules.isValidHex(origin) &&
      (temporaryWaterHexes.contains(origin) ||
          hasAffinity(
            court: court,
            globalHex: origin,
            affinity: AffinityType.water,
          ));

  static Set<int> reachableWaterHexes({
    required CourtDefinition court,
    required int origin,
    required int move,
    required Set<int> occupiedHexes,
    Set<int> temporaryWaterHexes = const <int>{},
  }) {
    bool isWater(int hex) =>
        temporaryWaterHexes.contains(hex) ||
        hasAffinity(court: court, globalHex: hex, affinity: AffinityType.water);

    if (move < 1 || !HexEngagementRules.isValidHex(origin) || !isWater(origin)) {
      return const <int>{};
    }

    final result = <int>{};
    var frontier = <int>{origin};
    final visited = <int>{origin};

    for (var step = 1; step <= move; step++) {
      final next = <int>{};
      for (final current in frontier) {
        for (final candidate in HexEngagementRules.adjacentHexes(current)) {
          if (visited.contains(candidate) ||
              occupiedHexes.contains(candidate) ||
              !isWater(candidate)) {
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

  /// Court-aware exact-hex movement authority.
  ///
  /// Court15 geometry remains authoritative for adjacency, ordinary movement,
  /// engagement and disengage. Terrain-dependent Sirena Water Travel resolves
  /// through the active Court's exact-hex affinity map.
  static Set<int> legalMovementHexes({
    required CourtDefinition court,
    required String beingId,
    required int origin,
    required int baseMove,
    required bool newlySummoned,
    required Set<int> occupiedHexes,
    required Set<int> enemyHexes,
    bool temporaryWaterAffinity = false,
    Set<int> temporaryWaterHexes = const <int>{},
  }) {
    final effectiveTemporaryWaterHexes = <int>{
      ...temporaryWaterHexes,
      if (temporaryWaterAffinity) origin,
    };
    final waterTravel = sirenaWaterTravelIsActive(
      court: court,
      beingId: beingId,
      origin: origin,
      temporaryWaterHexes: effectiveTemporaryWaterHexes,
    );
    final ordinaryMove = newlySummoned ? 1 : baseMove;
    final ordinary = HexEngagementRules.isEngagedAt(origin, enemyHexes)
        ? HexEngagementRules.disengageHexes(
            origin: origin,
            occupiedHexes: occupiedHexes,
            enemyHexes: enemyHexes,
          )
        : HexEngagementRules.reachableHexes(
            origin: origin,
            move: ordinaryMove,
            occupiedHexes: occupiedHexes,
            enemyHexes: enemyHexes,
          );

    if (waterTravel && !newlySummoned) {
      ordinary.addAll(
        reachableWaterHexes(
          court: court,
          origin: origin,
          move: 3,
          occupiedHexes: occupiedHexes,
          temporaryWaterHexes: effectiveTemporaryWaterHexes,
        ),
      );
    }
    return ordinary;
  }
  static int movementAllowance({
    required CourtDefinition court,
    required String beingId,
    required int origin,
    required int baseMove,
    required bool newlySummoned,
    Set<int> temporaryWaterHexes = const <int>{},
  }) {
    if (newlySummoned) return 1;
    return sirenaWaterTravelIsActive(
      court: court,
      beingId: beingId,
      origin: origin,
      temporaryWaterHexes: temporaryWaterHexes,
    )
        ? 3
        : baseMove;
  }
}
