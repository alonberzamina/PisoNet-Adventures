class SuroyBook1MapIds {
  const SuroyBook1MapIds._();

  static const String siquijor = 'siquijor';
  static const String davao = 'davao';
  static const String biringan = 'biringan';

  static const Set<String> all = <String>{
    siquijor,
    davao,
    biringan,
  };
}

/// Persistent exploration for one reusable Adventure map.
///
/// [discoveredHexes] is durable fog-of-war memory.
/// [currentHex] is optional navigation context and may be updated independently
/// of Story progression. "Visible now" is intentionally not persisted because
/// it is derived from current position + reveal rules at runtime.
class SuroyMapExplorationState {
  const SuroyMapExplorationState({
    required this.mapId,
    this.discoveredHexes = const <int>{},
    this.currentHex,
  });

  final String mapId;
  final Set<int> discoveredHexes;
  final int? currentHex;

  SuroyMapExplorationState copyWith({
    Set<int>? discoveredHexes,
    int? currentHex,
    bool clearCurrentHex = false,
  }) =>
      SuroyMapExplorationState(
        mapId: mapId,
        discoveredHexes: discoveredHexes ?? this.discoveredHexes,
        currentHex:
            clearCurrentHex ? null : (currentHex ?? this.currentHex),
      );

  SuroyMapExplorationState discover(Iterable<int> hexes) =>
      copyWith(discoveredHexes: <int>{
        ...discoveredHexes,
        ...hexes.where((hex) => hex >= 0),
      });
}

/// Versioned Book 1 exploration state for all reusable maps.
class SuroyBook1ExplorationState {
  const SuroyBook1ExplorationState({
    this.maps = const <String, SuroyMapExplorationState>{},
  });

  static const int schemaVersion = 1;
  static const String persistenceNamespace = 'pisonet.suroy.exploration.v1';

  final Map<String, SuroyMapExplorationState> maps;

  SuroyMapExplorationState forMap(String mapId) =>
      maps[mapId] ?? SuroyMapExplorationState(mapId: mapId);

  SuroyBook1ExplorationState updateMap(SuroyMapExplorationState value) =>
      SuroyBook1ExplorationState(
        maps: <String, SuroyMapExplorationState>{
          ...maps,
          value.mapId: value,
        },
      );
}
