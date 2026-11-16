import 'dart:collection';

import 'suroy_exploration_state.dart';
import 'suroy_hex_access.dart';

class SuroyHexFogProjection {
  const SuroyHexFogProjection({
    required this.hex,
    required this.discovered,
    required this.visibleNow,
    required this.accessible,
    required this.markerVisible,
  });

  final int hex;
  final bool discovered;
  final bool visibleNow;
  final bool accessible;
  final bool markerVisible;

  bool get fullyFogged => !discovered && !visibleNow;
}

/// Computes runtime visibility from a caller-supplied adjacency graph.
///
/// This keeps fog-of-war independent from any one Court geometry. Court15,
/// Davao, and Biringan may each provide their own exact-hex adjacency data.
class SuroyHexVisibilityService {
  const SuroyHexVisibilityService();

  Set<int> visibleWithin({
    required int originHex,
    required int radius,
    required Map<int, Set<int>> adjacency,
  }) {
    if (radius < 0) return <int>{};

    final visible = <int>{originHex};
    final queue = Queue<(int hex, int distance)>()
      ..add((originHex, 0));

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      if (current.$2 >= radius) continue;

      for (final next in adjacency[current.$1] ?? const <int>{}) {
        if (visible.add(next)) {
          queue.add((next, current.$2 + 1));
        }
      }
    }

    return visible;
  }
}

class SuroyFogOfWarProjector {
  const SuroyFogOfWarProjector();

  SuroyHexFogProjection project({
    required int hex,
    required SuroyMapExplorationState exploration,
    required SuroyHexAccessProfile accessProfile,
    required Set<String> storyFlags,
    required Set<int> visibleNow,
    bool hasHiddenMarker = false,
  }) {
    final forced = accessProfile.isEnabledBy(storyFlags) &&
        accessProfile.forcedRevealHexes.contains(hex);
    final visible = visibleNow.contains(hex) || forced;
    final discovered = exploration.discoveredHexes.contains(hex) || forced;
    final accessible = accessProfile.canEnter(hex, storyFlags);

    return SuroyHexFogProjection(
      hex: hex,
      discovered: discovered,
      visibleNow: visible,
      accessible: accessible,
      markerVisible: hasHiddenMarker && (visible || discovered),
    );
  }

  SuroyMapExplorationState commitVisibleDiscovery({
    required SuroyMapExplorationState exploration,
    required Set<int> visibleNow,
  }) =>
      exploration.discover(visibleNow);
}
