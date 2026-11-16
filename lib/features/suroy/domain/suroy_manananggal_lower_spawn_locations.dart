import '../court/domain/suroy_court_3x10_foundation.dart';

/// Authored DISPLAYED labels, not legacy internal IDs. Only new boss entries
/// use this list; persisted historical locations remain authoritative.
abstract final class SuroyManananggalLowerSpawnLocations {
  static const displayed = <int>[1, 10, 11, 20, 21, 30];
  static List<int> get internalHexes => List<int>.unmodifiable([
    for (final label in displayed)
      SuroyCourt3x10Foundation.globalHexAt((label - 1) ~/ 10, (label - 1) % 10),
  ]);
}
