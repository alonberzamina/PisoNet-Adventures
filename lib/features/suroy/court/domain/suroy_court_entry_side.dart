enum SuroyCourtEntrySide {
  mayaEdge,
  diegoEdge,
}

/// Internal Suroy Court orientation contract.
///
/// The Maya/Diego names describe the two established Court edges only.
/// They are never player identity in Suroy and should not be shown to the
/// player as "you are Maya/Diego".
class SuroyCourtEntryPlacement {
  const SuroyCourtEntryPlacement({
    required this.side,
    required this.startHex,
    required this.entryEdgeHexes,
    required this.opposingEdgeHexes,
  });

  final SuroyCourtEntrySide side;
  final int startHex;
  final Set<int> entryEdgeHexes;
  final Set<int> opposingEdgeHexes;

  bool get entersFromBottom => side == SuroyCourtEntrySide.mayaEdge;
  bool get entersFromTop => side == SuroyCourtEntrySide.diegoEdge;

  static const maya = SuroyCourtEntryPlacement(
    side: SuroyCourtEntrySide.mayaEdge,
    startHex: 28,
    entryEdgeHexes: <int>{27, 28, 29},
    opposingEdgeHexes: <int>{0, 1, 2},
  );

  static const diego = SuroyCourtEntryPlacement(
    side: SuroyCourtEntrySide.diegoEdge,
    startHex: 1,
    entryEdgeHexes: <int>{0, 1, 2},
    opposingEdgeHexes: <int>{27, 28, 29},
  );

  static SuroyCourtEntryPlacement forSide(SuroyCourtEntrySide side) {
    switch (side) {
      case SuroyCourtEntrySide.mayaEdge:
        return maya;
      case SuroyCourtEntrySide.diegoEdge:
        return diego;
    }
  }

  /// Mirrors one exact hex between the two Court entry orientations while
  /// preserving its column. Useful for later authored Story encounters that
  /// want the same encounter geometry approached from the opposite side.
  static int mirrorHex3x10(int hex) {
    if (hex < 0 || hex >= 30) {
      throw RangeError.range(hex, 0, 29, 'hex');
    }
    final row = hex ~/ 3;
    final column = hex % 3;
    return ((9 - row) * 3) + column;
  }
}

class SuroyReplayEntrySideRuntime {
  const SuroyReplayEntrySideRuntime();

  SuroyCourtEntryPlacement resolve({
    required String scenarioId,
    required int seed,
    SuroyCourtEntrySide? override,
  }) {
    if (override != null) {
      return SuroyCourtEntryPlacement.forSide(override);
    }

    final parity = (seed + _stableParity(scenarioId)) & 1;
    return parity == 0
        ? SuroyCourtEntryPlacement.maya
        : SuroyCourtEntryPlacement.diego;
  }

  int _stableParity(String value) {
    var hash = 0;
    for (final codeUnit in value.codeUnits) {
      hash = ((hash * 31) + codeUnit) & 0x7fffffff;
    }
    return hash & 1;
  }
}
