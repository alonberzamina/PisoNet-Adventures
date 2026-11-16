import 'suroy_objective_definition.dart';

enum SuroyBook1EndgameCourt {
  davao,
  biringan,
  siquijor,
}

enum SuroyBook1EndgameBoss {
  tiyanak,
  manananggal,
  sirena,
}

/// Canonical Book 1 endgame siege contract.
///
/// This is integration glue over the existing Suroy objective, fog, wave,
/// exact-hex, party, and PvE systems. It is intentionally not a parallel
/// encounter engine.
class SuroyBook1EndgameSiegeContract {
  const SuroyBook1EndgameSiegeContract();

  static const int requiredHoldRounds = 3;

  static const Set<String> storyPartyBeingKinds = <String>{
    'aswang',
    'tikbalang',
    'duwende',
  };

  static const String protectedKapreKind = 'kapre';

  static const List<SuroyBook1EndgameCourt> courtOrder =
      <SuroyBook1EndgameCourt>[
    SuroyBook1EndgameCourt.davao,
    SuroyBook1EndgameCourt.biringan,
    SuroyBook1EndgameCourt.siquijor,
  ];

  static const Map<SuroyBook1EndgameCourt, String> mapIds =
      <SuroyBook1EndgameCourt, String>{
    SuroyBook1EndgameCourt.davao: 'davao',
    SuroyBook1EndgameCourt.biringan: 'biringan',
    SuroyBook1EndgameCourt.siquijor: 'siquijor',
  };

  static const Map<SuroyBook1EndgameCourt, SuroyBook1EndgameBoss> bosses =
      <SuroyBook1EndgameCourt, SuroyBook1EndgameBoss>{
    SuroyBook1EndgameCourt.davao: SuroyBook1EndgameBoss.tiyanak,
    SuroyBook1EndgameCourt.biringan: SuroyBook1EndgameBoss.manananggal,
    SuroyBook1EndgameCourt.siquijor: SuroyBook1EndgameBoss.sirena,
  };

  /// Builds the authored Hold Ground definition around the existing objective
  /// engine. The actual anchor hex is supplied by the active Court profile.
  SuroyObjectiveDefinition objectiveFor({
    required SuroyBook1EndgameCourt court,
    required int kapreAnchorHex,
  }) {
    return SuroyObjectiveDefinition(
      id: 'book1.endgame.${mapIds[court]}.hold_ground',
      kind: SuroyObjectiveKind.holdGround,
      title: 'Hold the Ground',
      source: SuroyObjectiveSource.book1Story,
      holdHexes: <int>{kapreAnchorHex},
      holdRounds: requiredHoldRounds,
      wavesEnabled: true,
    );
  }

  /// Offensive players progress by uncovering the hidden boss through fog.
  /// Defensive players progress by surviving the complete 3-wave hold.
  bool shouldTriggerCourtClimax({
    required bool bossFogRevealed,
    required int completedHoldRounds,
  }) =>
      bossFogRevealed || completedHoldRounds >= requiredHoldRounds;

  /// Story-only fail rule before the authored Bakunawa overwhelm begins.
  ///
  /// Once the authored Bakunawa sequence starts, Kapre/trio overwhelm and
  /// Tribute are narrative events and must not be interpreted as combat loss.
  bool isStoryFailure({
    required bool kapreDefeated,
    required Set<String> defeatedBeingKinds,
    required bool authoredBakunawaSequenceActive,
  }) {
    if (authoredBakunawaSequenceActive) return false;
    if (kapreDefeated) return true;
    return defeatedBeingKinds.any(storyPartyBeingKinds.contains);
  }

  /// Kapre's defensive affinity uses the existing exact-hex adjacency data:
  /// anchor + every directly adjacent hex. GABA never receive this affinity.
  Set<int> healingAffinityHexes({
    required int kapreAnchorHex,
    required Iterable<int> adjacentHexes,
  }) =>
      <int>{kapreAnchorHex, ...adjacentHexes};

  SuroyBook1EndgameCourt? nextCourt(SuroyBook1EndgameCourt court) => switch (
        court
      ) {
        SuroyBook1EndgameCourt.davao => SuroyBook1EndgameCourt.biringan,
        SuroyBook1EndgameCourt.biringan => SuroyBook1EndgameCourt.siquijor,
        SuroyBook1EndgameCourt.siquijor => null,
      };
}
