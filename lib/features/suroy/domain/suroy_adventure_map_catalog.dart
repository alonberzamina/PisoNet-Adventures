import 'suroy_exploration_state.dart';
import 'suroy_hex_access.dart';

class SuroyAdventureMapDefinition {
  const SuroyAdventureMapDefinition({
    required this.mapId,
    required this.displayName,
    required this.assetPath,
    required this.startHex,
    required this.initialAccessibleHexes,
  });

  final String mapId;
  final String displayName;
  final String assetPath;
  final int startHex;
  final Set<int> initialAccessibleHexes;

  SuroyHexAccessProfile initialProfile() => SuroyHexAccessProfile(
        id: 'book1.$mapId.initial_exploration',
        mapId: mapId,
        accessibleHexes: initialAccessibleHexes,
      );
}

class SuroyBook1AdventureMapCatalog {
  const SuroyBook1AdventureMapCatalog._();

  static const siquijor = SuroyAdventureMapDefinition(
    mapId: SuroyBook1MapIds.siquijor,
    displayName: 'SIQUIJOR',
    assetPath: 'assets/courts/approved_siquijor_map_v2.png',
    startHex: 0,
    initialAccessibleHexes: <int>{0, 1, 3, 4, 6, 7, 9, 10},
  );

  static const davao = SuroyAdventureMapDefinition(
    mapId: SuroyBook1MapIds.davao,
    displayName: 'DAVAO',
    assetPath: 'assets/courts/davao_region_court_16.png',
    startHex: 0,
    initialAccessibleHexes: <int>{0, 1, 3, 4, 6, 7, 9, 10},
  );

  static const biringan = SuroyAdventureMapDefinition(
    mapId: SuroyBook1MapIds.biringan,
    displayName: 'BIRINGAN',
    assetPath: 'assets/courts/biringan_court_17.png',
    startHex: 0,
    initialAccessibleHexes: <int>{0, 1, 3, 4, 6, 7, 9, 10},
  );

  static const all = <SuroyAdventureMapDefinition>[
    siquijor,
    davao,
    biringan,
  ];

  static SuroyAdventureMapDefinition byId(String mapId) =>
      all.firstWhere((map) => map.mapId == mapId);
}
