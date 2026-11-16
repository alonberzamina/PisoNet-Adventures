import '../../../../core/enums/affinity_type.dart';
import 'hex_engagement_rules.dart';

/// Court 17 - Biringan.
///
/// M1 is intentionally additive. It defines the exact 30-hex biome and
/// gameplay-affinity matrix only. It does not register Court 17, add artwork,
/// alter Court 15/16, or change Local Dula / AI routing.
enum Court17BiringanBiome {
  ancientBaleteForest,
  vanishingRoad,
  hiddenCity,
  mirrorRiver,
  vanishingCemetery,
}

/// Decorative transition cue only. Gameplay affinity is explicit and never
/// inferred from artwork.
enum Court17BiringanScatter {
  none,
  baleteRoots,
  roadMist,
  cityLanterns,
  mirrorReflection,
  cemeteryHaze,
  roadCityEdge,
  riverCityEdge,
}

class Court17BiringanHexProfile {
  const Court17BiringanHexProfile({
    required this.column,
    required this.row,
    required this.biome,
    required this.primaryAffinity,
    this.scatter = Court17BiringanScatter.none,
  });

  final int column;
  final int row;
  final Court17BiringanBiome biome;
  final AffinityType primaryAffinity;
  final Court17BiringanScatter scatter;

  int get globalHex => HexEngagementRules.globalHexAt(column, row);
}

abstract final class Court17BiringanHexMatrix {
  static const String courtId = 'court_17_biringan';
  static const String displayName = 'COURT 17 - BIRINGAN';

  /// Court 15 literal foundation geometry:
  /// 3 columns x 10 rows = 30 exact hexes.
  ///
  /// Row matrix, left-to-right columns 0..2:
  ///
  /// 0  B B B
  /// 1  B B R
  /// 2  B R R
  /// 3  R R C
  /// 4  R C C
  /// 5  C C W
  /// 6  C W W
  /// 7  W W M
  /// 8  W M M
  /// 9  M M M
  ///
  /// B = Ancient Balete Forest
  /// R = Vanishing Road
  /// C = Hidden City
  /// W = Mirror River
  /// M = Vanishing Cemetery
  ///
  /// Exactly one Forest identity is used. No Coast is present.
  static const List<Court17BiringanHexProfile> hexes =
      <Court17BiringanHexProfile>[
    // Row 0 - Ancient Balete Forest core.
    Court17BiringanHexProfile(column: 0, row: 0, biome: Court17BiringanBiome.ancientBaleteForest, primaryAffinity: AffinityType.forest, scatter: Court17BiringanScatter.baleteRoots),
    Court17BiringanHexProfile(column: 1, row: 0, biome: Court17BiringanBiome.ancientBaleteForest, primaryAffinity: AffinityType.forest, scatter: Court17BiringanScatter.baleteRoots),
    Court17BiringanHexProfile(column: 2, row: 0, biome: Court17BiringanBiome.ancientBaleteForest, primaryAffinity: AffinityType.forest, scatter: Court17BiringanScatter.baleteRoots),

    // Row 1 - Forest to Vanishing Road.
    Court17BiringanHexProfile(column: 0, row: 1, biome: Court17BiringanBiome.ancientBaleteForest, primaryAffinity: AffinityType.forest, scatter: Court17BiringanScatter.baleteRoots),
    Court17BiringanHexProfile(column: 1, row: 1, biome: Court17BiringanBiome.ancientBaleteForest, primaryAffinity: AffinityType.forest, scatter: Court17BiringanScatter.roadMist),
    Court17BiringanHexProfile(column: 2, row: 1, biome: Court17BiringanBiome.vanishingRoad, primaryAffinity: AffinityType.village, scatter: Court17BiringanScatter.roadMist),

    // Row 2 - Vanishing Road transition.
    Court17BiringanHexProfile(column: 0, row: 2, biome: Court17BiringanBiome.ancientBaleteForest, primaryAffinity: AffinityType.forest, scatter: Court17BiringanScatter.roadMist),
    Court17BiringanHexProfile(column: 1, row: 2, biome: Court17BiringanBiome.vanishingRoad, primaryAffinity: AffinityType.village, scatter: Court17BiringanScatter.roadMist),
    Court17BiringanHexProfile(column: 2, row: 2, biome: Court17BiringanBiome.vanishingRoad, primaryAffinity: AffinityType.village, scatter: Court17BiringanScatter.roadCityEdge),

    // Row 3 - Road to Hidden City.
    Court17BiringanHexProfile(column: 0, row: 3, biome: Court17BiringanBiome.vanishingRoad, primaryAffinity: AffinityType.village, scatter: Court17BiringanScatter.roadMist),
    Court17BiringanHexProfile(column: 1, row: 3, biome: Court17BiringanBiome.vanishingRoad, primaryAffinity: AffinityType.village, scatter: Court17BiringanScatter.roadCityEdge),
    Court17BiringanHexProfile(column: 2, row: 3, biome: Court17BiringanBiome.hiddenCity, primaryAffinity: AffinityType.clearing, scatter: Court17BiringanScatter.cityLanterns),

    // Row 4 - Hidden City grows across the Court.
    Court17BiringanHexProfile(column: 0, row: 4, biome: Court17BiringanBiome.vanishingRoad, primaryAffinity: AffinityType.village, scatter: Court17BiringanScatter.roadCityEdge),
    Court17BiringanHexProfile(column: 1, row: 4, biome: Court17BiringanBiome.hiddenCity, primaryAffinity: AffinityType.clearing, scatter: Court17BiringanScatter.cityLanterns),
    Court17BiringanHexProfile(column: 2, row: 4, biome: Court17BiringanBiome.hiddenCity, primaryAffinity: AffinityType.clearing, scatter: Court17BiringanScatter.cityLanterns),

    // Row 5 - Hidden City to Mirror River.
    Court17BiringanHexProfile(column: 0, row: 5, biome: Court17BiringanBiome.hiddenCity, primaryAffinity: AffinityType.clearing, scatter: Court17BiringanScatter.cityLanterns),
    Court17BiringanHexProfile(column: 1, row: 5, biome: Court17BiringanBiome.hiddenCity, primaryAffinity: AffinityType.clearing, scatter: Court17BiringanScatter.riverCityEdge),
    Court17BiringanHexProfile(column: 2, row: 5, biome: Court17BiringanBiome.mirrorRiver, primaryAffinity: AffinityType.water, scatter: Court17BiringanScatter.mirrorReflection),

    // Row 6 - Mirror River transition.
    Court17BiringanHexProfile(column: 0, row: 6, biome: Court17BiringanBiome.hiddenCity, primaryAffinity: AffinityType.clearing, scatter: Court17BiringanScatter.riverCityEdge),
    Court17BiringanHexProfile(column: 1, row: 6, biome: Court17BiringanBiome.mirrorRiver, primaryAffinity: AffinityType.water, scatter: Court17BiringanScatter.mirrorReflection),
    Court17BiringanHexProfile(column: 2, row: 6, biome: Court17BiringanBiome.mirrorRiver, primaryAffinity: AffinityType.water, scatter: Court17BiringanScatter.mirrorReflection),

    // Row 7 - Mirror River to Vanishing Cemetery.
    Court17BiringanHexProfile(column: 0, row: 7, biome: Court17BiringanBiome.mirrorRiver, primaryAffinity: AffinityType.water, scatter: Court17BiringanScatter.mirrorReflection),
    Court17BiringanHexProfile(column: 1, row: 7, biome: Court17BiringanBiome.mirrorRiver, primaryAffinity: AffinityType.water, scatter: Court17BiringanScatter.cemeteryHaze),
    Court17BiringanHexProfile(column: 2, row: 7, biome: Court17BiringanBiome.vanishingCemetery, primaryAffinity: AffinityType.enchanted, scatter: Court17BiringanScatter.cemeteryHaze),

    // Row 8 - Cemetery transition.
    Court17BiringanHexProfile(column: 0, row: 8, biome: Court17BiringanBiome.mirrorRiver, primaryAffinity: AffinityType.water, scatter: Court17BiringanScatter.cemeteryHaze),
    Court17BiringanHexProfile(column: 1, row: 8, biome: Court17BiringanBiome.vanishingCemetery, primaryAffinity: AffinityType.enchanted, scatter: Court17BiringanScatter.cemeteryHaze),
    Court17BiringanHexProfile(column: 2, row: 8, biome: Court17BiringanBiome.vanishingCemetery, primaryAffinity: AffinityType.enchanted, scatter: Court17BiringanScatter.cemeteryHaze),

    // Row 9 - Vanishing Cemetery core.
    Court17BiringanHexProfile(column: 0, row: 9, biome: Court17BiringanBiome.vanishingCemetery, primaryAffinity: AffinityType.enchanted, scatter: Court17BiringanScatter.cemeteryHaze),
    Court17BiringanHexProfile(column: 1, row: 9, biome: Court17BiringanBiome.vanishingCemetery, primaryAffinity: AffinityType.enchanted, scatter: Court17BiringanScatter.cemeteryHaze),
    Court17BiringanHexProfile(column: 2, row: 9, biome: Court17BiringanBiome.vanishingCemetery, primaryAffinity: AffinityType.enchanted, scatter: Court17BiringanScatter.cemeteryHaze),
  ];

  static Court17BiringanHexProfile at(int column, int row) =>
      hexes.firstWhere((hex) => hex.column == column && hex.row == row);

  static Court17BiringanHexProfile atGlobalHex(int globalHex) =>
      hexes.firstWhere((hex) => hex.globalHex == globalHex);

  static Court17BiringanBiome biomeAtGlobalHex(int globalHex) =>
      atGlobalHex(globalHex).biome;

  static Set<int> hexesForBiome(Court17BiringanBiome biome) => hexes
      .where((hex) => hex.biome == biome)
      .map((hex) => hex.globalHex)
      .toSet();

  static Set<AffinityType> affinitiesAtGlobalHex(int globalHex) {
    // COURT17_M6_APPROVED_MIXED_AFFINITIES
    final approvedMixedAffinities = switch (globalHex) {
      8 => const <AffinityType>{AffinityType.village, AffinityType.forest}, // visible 13
      9 => const <AffinityType>{AffinityType.forest, AffinityType.water}, // visible 14
      14 => const <AffinityType>{AffinityType.water, AffinityType.village}, // visible 15
      15 => const <AffinityType>{AffinityType.water, AffinityType.clearing}, // visible 16
      21 => const <AffinityType>{AffinityType.village, AffinityType.forest}, // visible 18
      12 => const <AffinityType>{AffinityType.village, AffinityType.forest}, // visible 25
      13 => const <AffinityType>{AffinityType.village, AffinityType.water}, // visible 26
      18 => const <AffinityType>{AffinityType.village, AffinityType.water}, // visible 27
      19 => const <AffinityType>{AffinityType.village, AffinityType.forest}, // visible 28
      _ => null,
    };
    if (approvedMixedAffinities != null) return approvedMixedAffinities;    return <AffinityType>{atGlobalHex(globalHex).primaryAffinity};
  }
}
