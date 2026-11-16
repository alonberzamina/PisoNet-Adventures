import '../../../../core/enums/affinity_type.dart';
import 'hex_engagement_rules.dart';

/// Court 16 — Davao Region.
///
/// M1 is intentionally additive. It defines the exact 30-hex biome and
/// gameplay-affinity matrix without changing Court 15 or the current registry.
/// The rendering/integration milestones consume this profile later.
enum Court16DavaoBiome {
  lowlandForest,
  foothillVillage,
  mountainLake,
  volcanicClearing,
  highForest,
}

/// Visual scatter is decorative context only. It never grants an affinity by
/// itself; gameplay continues to use [primaryAffinity].
enum Court16DavaoScatter {
  none,
  villageEdge,
  forestGrove,
  lakeEdge,
  villagePath,
  volcanicRock,
  lakeSpring,
  highForestMist,
}

class Court16DavaoHexProfile {
  const Court16DavaoHexProfile({
    required this.column,
    required this.row,
    required this.biome,
    required this.primaryAffinity,
    this.scatter = Court16DavaoScatter.none,
  });

  final int column;
  final int row;
  final Court16DavaoBiome biome;

  /// Explicit gameplay affinity. Artwork/scatter never determines combat rules.
  final AffinityType primaryAffinity;

  /// Decorative transition/scatter cue for later Court 16 rendering.
  final Court16DavaoScatter scatter;

  int get globalHex => HexEngagementRules.globalHexAt(column, row);
}

abstract final class Court16DavaoHexMatrix {
  static const String courtId = 'court_16_davao_region';
  static const String displayName = 'COURT 16 — DAVAO REGION';

  /// Court 15 foundation geometry: 3 columns × 10 rows = 30 exact hexes.
  ///
  /// The five approved Davao identities remain readable from one end of the
  /// Court to the other, but the boundaries step diagonally instead of forming
  /// five rigid horizontal bands.
  ///
  /// Row matrix, left-to-right columns 0..2:
  ///
  /// 0  F F F
  /// 1  F F V
  /// 2  F V V
  /// 3  V V L
  /// 4  V L L
  /// 5  L L X
  /// 6  L X X
  /// 7  X X H
  /// 8  X H H
  /// 9  H H H
  ///
  /// F = Lowland Forest
  /// V = Foothill Village
  /// L = Mountain Lake
  /// X = Volcanic Clearing
  /// H = High Forest
  static const List<Court16DavaoHexProfile> hexes = <Court16DavaoHexProfile>[
    // Row 0 — lowland forest core.
    Court16DavaoHexProfile(column: 0, row: 0, biome: Court16DavaoBiome.lowlandForest, primaryAffinity: AffinityType.forest),
    Court16DavaoHexProfile(column: 1, row: 0, biome: Court16DavaoBiome.lowlandForest, primaryAffinity: AffinityType.forest),
    Court16DavaoHexProfile(column: 2, row: 0, biome: Court16DavaoBiome.lowlandForest, primaryAffinity: AffinityType.forest),

    // Row 1 — first irregular village edge.
    Court16DavaoHexProfile(column: 0, row: 1, biome: Court16DavaoBiome.lowlandForest, primaryAffinity: AffinityType.forest),
    Court16DavaoHexProfile(column: 1, row: 1, biome: Court16DavaoBiome.lowlandForest, primaryAffinity: AffinityType.forest, scatter: Court16DavaoScatter.villageEdge),
    Court16DavaoHexProfile(column: 2, row: 1, biome: Court16DavaoBiome.foothillVillage, primaryAffinity: AffinityType.village, scatter: Court16DavaoScatter.forestGrove),

    // Row 2 — forest fingers into the village.
    Court16DavaoHexProfile(column: 0, row: 2, biome: Court16DavaoBiome.lowlandForest, primaryAffinity: AffinityType.forest, scatter: Court16DavaoScatter.villageEdge),
    Court16DavaoHexProfile(column: 1, row: 2, biome: Court16DavaoBiome.foothillVillage, primaryAffinity: AffinityType.village, scatter: Court16DavaoScatter.forestGrove),
    Court16DavaoHexProfile(column: 2, row: 2, biome: Court16DavaoBiome.foothillVillage, primaryAffinity: AffinityType.village),

    // Row 3 — settlement slopes toward freshwater.
    Court16DavaoHexProfile(column: 0, row: 3, biome: Court16DavaoBiome.foothillVillage, primaryAffinity: AffinityType.village),
    Court16DavaoHexProfile(column: 1, row: 3, biome: Court16DavaoBiome.foothillVillage, primaryAffinity: AffinityType.village, scatter: Court16DavaoScatter.lakeEdge),
    Court16DavaoHexProfile(column: 2, row: 3, biome: Court16DavaoBiome.mountainLake, primaryAffinity: AffinityType.water, scatter: Court16DavaoScatter.villagePath),

    // Row 4 — village path remains visible at the lake shore.
    Court16DavaoHexProfile(column: 0, row: 4, biome: Court16DavaoBiome.foothillVillage, primaryAffinity: AffinityType.village, scatter: Court16DavaoScatter.lakeEdge),
    Court16DavaoHexProfile(column: 1, row: 4, biome: Court16DavaoBiome.mountainLake, primaryAffinity: AffinityType.water, scatter: Court16DavaoScatter.villagePath),
    Court16DavaoHexProfile(column: 2, row: 4, biome: Court16DavaoBiome.mountainLake, primaryAffinity: AffinityType.water),

    // Row 5 — freshwater transitions into geothermal stone.
    Court16DavaoHexProfile(column: 0, row: 5, biome: Court16DavaoBiome.mountainLake, primaryAffinity: AffinityType.water),
    Court16DavaoHexProfile(column: 1, row: 5, biome: Court16DavaoBiome.mountainLake, primaryAffinity: AffinityType.water, scatter: Court16DavaoScatter.volcanicRock),
    Court16DavaoHexProfile(column: 2, row: 5, biome: Court16DavaoBiome.volcanicClearing, primaryAffinity: AffinityType.clearing, scatter: Court16DavaoScatter.lakeSpring),

    // Row 6 — geothermal terrain pushes back into the lake edge.
    Court16DavaoHexProfile(column: 0, row: 6, biome: Court16DavaoBiome.mountainLake, primaryAffinity: AffinityType.water, scatter: Court16DavaoScatter.volcanicRock),
    Court16DavaoHexProfile(column: 1, row: 6, biome: Court16DavaoBiome.volcanicClearing, primaryAffinity: AffinityType.clearing, scatter: Court16DavaoScatter.lakeSpring),
    Court16DavaoHexProfile(column: 2, row: 6, biome: Court16DavaoBiome.volcanicClearing, primaryAffinity: AffinityType.clearing),

    // Row 7 — volcanic clearing rises into cool high forest.
    Court16DavaoHexProfile(column: 0, row: 7, biome: Court16DavaoBiome.volcanicClearing, primaryAffinity: AffinityType.clearing),
    Court16DavaoHexProfile(column: 1, row: 7, biome: Court16DavaoBiome.volcanicClearing, primaryAffinity: AffinityType.clearing, scatter: Court16DavaoScatter.highForestMist),
    Court16DavaoHexProfile(column: 2, row: 7, biome: Court16DavaoBiome.highForest, primaryAffinity: AffinityType.forest, scatter: Court16DavaoScatter.volcanicRock),

    // Row 8 — volcanic rock remains scattered beneath high forest.
    Court16DavaoHexProfile(column: 0, row: 8, biome: Court16DavaoBiome.volcanicClearing, primaryAffinity: AffinityType.clearing, scatter: Court16DavaoScatter.highForestMist),
    Court16DavaoHexProfile(column: 1, row: 8, biome: Court16DavaoBiome.highForest, primaryAffinity: AffinityType.forest, scatter: Court16DavaoScatter.volcanicRock),
    Court16DavaoHexProfile(column: 2, row: 8, biome: Court16DavaoBiome.highForest, primaryAffinity: AffinityType.forest),

    // Row 9 — high forest core.
    Court16DavaoHexProfile(column: 0, row: 9, biome: Court16DavaoBiome.highForest, primaryAffinity: AffinityType.forest),
    Court16DavaoHexProfile(column: 1, row: 9, biome: Court16DavaoBiome.highForest, primaryAffinity: AffinityType.forest),
    Court16DavaoHexProfile(column: 2, row: 9, biome: Court16DavaoBiome.highForest, primaryAffinity: AffinityType.forest),
  ];

  static Court16DavaoHexProfile at(int column, int row) =>
      hexes.firstWhere((hex) => hex.column == column && hex.row == row);

  static Court16DavaoHexProfile atGlobalHex(int globalHex) =>
      hexes.firstWhere((hex) => hex.globalHex == globalHex);

  static Set<int> hexesForBiome(Court16DavaoBiome biome) => hexes
      .where((hex) => hex.biome == biome)
      .map((hex) => hex.globalHex)
      .toSet();

  static Set<AffinityType> _baseAffinitiesAtGlobalHex(int globalHex) =>
      <AffinityType>{atGlobalHex(globalHex).primaryAffinity};

  /// M4.3.1: user-approved mixed-affinity transition hexes.
  /// All unlisted hexes preserve the proven M3 Court16 resolver unchanged.
  static Set<AffinityType> affinitiesAtGlobalHex(int globalHex) {
    final display=HexEngagementRules.displayNumber(globalHex);
    return switch(display){
      4 => <AffinityType>{AffinityType.village,AffinityType.forest},
      15 => <AffinityType>{AffinityType.water,AffinityType.village},
      18 => <AffinityType>{AffinityType.clearing,AffinityType.forest},
      27 => <AffinityType>{AffinityType.clearing},
      _ => _baseAffinitiesAtGlobalHex(globalHex),
    };
  }
}
