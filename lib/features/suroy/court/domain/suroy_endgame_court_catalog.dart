import 'suroy_hex_rules.dart';

/// Minimal Court metadata owned by Suroy endgame presentation.
class SuroyEndgameCourtDefinition {
  const SuroyEndgameCourtDefinition({
    required this.id,
    required this.location,
    required this.mapId,
    required this.mapAsset,
    required this.hexAffinityNames,
  });

  final String id;
  final String location;
  final String mapId;
  final String mapAsset;
  final Map<int, Set<String>> hexAffinityNames;

  bool get usesHexEngagement => true;
  int get playableHexCount => SuroyHexRules.hexCount;

  Set<String> affinitiesAt(int globalHex) =>
      hexAffinityNames[globalHex] ?? const <String>{};
}

/// Suroy-owned endgame Court catalog.
///
/// The prototype keeps the existing visible 1-30 affinity behavior, but the
/// data is copied here so Suroy no longer resolves Dula Court definitions.
abstract final class SuroyEndgameCourtCatalog {
  static const SuroyEndgameCourtDefinition siquijor =
      SuroyEndgameCourtDefinition(
    id: 'siquijor_hex_15',
    location: 'Siquijor',
    mapId: 'siquijor',
    mapAsset: 'assets/courts/approved_siquijor_map_v2.png',
    hexAffinityNames: <int, Set<String>>{
      // Keyed by legacy global hex ID. Comments show the visible 1-30 label.
      0: <String>{'forest', 'village'}, // 21
      1: <String>{'village', 'forest'}, // 22
      2: <String>{'village'}, // 11
      3: <String>{'village'}, // 12
      4: <String>{'forest', 'village'}, // 1
      5: <String>{'village'}, // 2
      6: <String>{'village', 'forest'}, // 23
      7: <String>{'forest'}, // 24
      8: <String>{'forest'}, // 13
      9: <String>{'forest'}, // 14
      10: <String>{'village'}, // 3
      11: <String>{'forest'}, // 4
      12: <String>{'clearing', 'forest'}, // 25
      13: <String>{'clearing'}, // 26
      14: <String>{'clearing'}, // 15
      15: <String>{'clearing'}, // 16
      16: <String>{'forest'}, // 5
      17: <String>{'clearing'}, // 6
      18: <String>{'clearing'}, // 27
      19: <String>{'coast'}, // 28
      20: <String>{'clearing', 'coast'}, // 17
      21: <String>{'coast', 'water'}, // 18
      22: <String>{'coast', 'clearing'}, // 7
      23: <String>{'water', 'coast'}, // 8
      24: <String>{'water', 'coast'}, // 29
      25: <String>{'water'}, // 30
      26: <String>{'water'}, // 19
      27: <String>{'water'}, // 20
      28: <String>{'water'}, // 9
      29: <String>{'water'}, // 10
    },
  );

  static const List<SuroyEndgameCourtDefinition> all =
      <SuroyEndgameCourtDefinition>[siquijor];

  static SuroyEndgameCourtDefinition byId(String id) =>
      all.firstWhere((court) => court.id == id);
}
