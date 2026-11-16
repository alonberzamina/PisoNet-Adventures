import '../../domain/suroy_exploration_state.dart';

enum SuroyHexAffinity {
  village,
  forest,
  clearing,
  water,
  coast,
}

class SuroyBook1HexAffinityRegistry {
  const SuroyBook1HexAffinityRegistry._();

  static const Map<int, Set<SuroyHexAffinity>> _siquijor =
      <int, Set<SuroyHexAffinity>>{
    3: <SuroyHexAffinity>{SuroyHexAffinity.village},
    5: <SuroyHexAffinity>{SuroyHexAffinity.forest},
    13: <SuroyHexAffinity>{SuroyHexAffinity.forest},
    15: <SuroyHexAffinity>{SuroyHexAffinity.clearing},
    19: <SuroyHexAffinity>{SuroyHexAffinity.water},
    21: <SuroyHexAffinity>{
      SuroyHexAffinity.forest,
      SuroyHexAffinity.village,
    },
    23: <SuroyHexAffinity>{
      SuroyHexAffinity.village,
      SuroyHexAffinity.forest,
    },
    27: <SuroyHexAffinity>{SuroyHexAffinity.clearing},
    28: <SuroyHexAffinity>{SuroyHexAffinity.coast},
  };

  static Set<SuroyHexAffinity> affinitiesFor({
    required String mapId,
    required int hex,
  }) {
    if (mapId == SuroyBook1MapIds.siquijor) {
      return _siquijor[hex] ?? const <SuroyHexAffinity>{};
    }
    return const <SuroyHexAffinity>{};
  }

  static bool hasForest({
    required String mapId,
    required int hex,
  }) =>
      affinitiesFor(mapId: mapId, hex: hex)
          .contains(SuroyHexAffinity.forest);

  static bool hasVillageOrForest({
    required String mapId,
    required int hex,
  }) {
    final affinities = affinitiesFor(mapId: mapId, hex: hex);
    return affinities.contains(SuroyHexAffinity.village) ||
        affinities.contains(SuroyHexAffinity.forest);
  }
}
