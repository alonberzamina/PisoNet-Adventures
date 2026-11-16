class SuroyPveSpawnPolicy {
  const SuroyPveSpawnPolicy();

  List<int> chooseSpawnHexes({
    required List<int> candidates,
    required int count,
    required int seed,
    Set<int> occupiedHexes = const <int>{},
  }) {
    final available = candidates
        .where((hex) => !occupiedHexes.contains(hex))
        .toList()
      ..sort();

    if (count <= 0 || available.isEmpty) return const <int>[];

    // Deterministic rotation instead of Random keeps tests stable across Dart
    // runtime changes while still distributing authored wave spawns by seed.
    final offset = seed.abs() % available.length;
    final rotated = <int>[
      ...available.skip(offset),
      ...available.take(offset),
    ];

    final result = <int>[];
    for (var index = 0; index < count; index++) {
      result.add(rotated[index % rotated.length]);
    }
    return result;
  }
}
