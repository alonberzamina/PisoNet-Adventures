class SuroyTerrainDispersion {
  const SuroyTerrainDispersion({
    required this.affectedHexes,
  });

  final Set<int> affectedHexes;

  bool overlaps(Set<int> terrainHexes) =>
      terrainHexes.any(affectedHexes.contains);
}
