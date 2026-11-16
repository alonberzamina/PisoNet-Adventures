class SuroyBook1StoryGates {
  const SuroyBook1StoryGates._();

  /// Gate used by the final KAPTAN / Leviathan access profile on Siquijor.
  ///
  /// Siquijor itself remains reusable before this flag exists; only the exact
  /// endgame hex profile is gated.
  static const String kaptanEndgame = 'book1.kaptan_endgame_hex_access';
}

class SuroyHexAccessProfile {
  const SuroyHexAccessProfile({
    required this.id,
    required this.mapId,
    required this.accessibleHexes,
    this.forcedRevealHexes = const <int>{},
    this.requiredStoryFlags = const <String>{},
  });

  final String id;
  final String mapId;
  final Set<int> accessibleHexes;
  final Set<int> forcedRevealHexes;
  final Set<String> requiredStoryFlags;

  bool isEnabledBy(Set<String> storyFlags) =>
      storyFlags.containsAll(requiredStoryFlags);

  bool canEnter(int hex, Set<String> storyFlags) =>
      isEnabledBy(storyFlags) && accessibleHexes.contains(hex);
}

/// Book 1 does not bind chapters to maps. Story nodes select access profiles.
///
/// The same Siquijor, Davao, or Biringan map can therefore be revisited at any
/// point with a different set of accessible/revealed hexes.
class SuroyBook1HexAccessRegistry {
  const SuroyBook1HexAccessRegistry({
    this.profiles = const <String, SuroyHexAccessProfile>{},
  });

  final Map<String, SuroyHexAccessProfile> profiles;

  SuroyHexAccessProfile? profile(String id) => profiles[id];

  SuroyBook1HexAccessRegistry register(SuroyHexAccessProfile value) =>
      SuroyBook1HexAccessRegistry(
        profiles: <String, SuroyHexAccessProfile>{
          ...profiles,
          value.id: value,
        },
      );

  static SuroyHexAccessProfile kaptanEndgameProfile({
    required String mapId,
    required Set<int> accessibleHexes,
    Set<int> forcedRevealHexes = const <int>{},
  }) =>
      SuroyHexAccessProfile(
        id: 'book1.kaptan_endgame',
        mapId: mapId,
        accessibleHexes: accessibleHexes,
        forcedRevealHexes: forcedRevealHexes,
        requiredStoryFlags: const <String>{
          SuroyBook1StoryGates.kaptanEndgame,
        },
      );
}
