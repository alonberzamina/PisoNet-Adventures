import 'suroy_objective_definition.dart';

class SuroyBook1ObjectiveCatalog {
  const SuroyBook1ObjectiveCatalog._();

  static const holdGroundSample = SuroyObjectiveDefinition(
    id: 'book1.sample.hold_ground',
    kind: SuroyObjectiveKind.holdGround,
    title: 'Hold the Sacred Ground',
    source: SuroyObjectiveSource.book1Story,
    holdHexes: <int>{12, 13, 15},
    holdRounds: 3,
    wavesEnabled: true,
    storyFlagOnComplete: 'book1.hold_ground_complete',
  );

  static const searchSample = SuroyObjectiveDefinition(
    id: 'book1.sample.search_retrieval',
    kind: SuroyObjectiveKind.searchRetrieval,
    title: 'Find the Missing Relic',
    source: SuroyObjectiveSource.book1Story,
    itemId: 'missing_relic',
    possibleItemHexes: <int>{5, 11, 17, 23},
    requiredItemCount: 1,
    randomizedPlacement: true,
    extractionHex: 27,
    wavesEnabled: true,
    carrierRules: SuroyCarrierRules(
      required: true,
      dropOnDefeat: false,
      carrierMustReachExtraction: true,
    ),
    storyFlagOnComplete: 'book1.relic_recovered',
  );

  static const replaySearchSample = SuroyObjectiveDefinition(
    id: 'replay.sample.lost_key',
    kind: SuroyObjectiveKind.searchRetrieval,
    title: 'GABA Incursion - Lost Key',
    source: SuroyObjectiveSource.replayScenario,
    itemId: 'lost_key',
    possibleItemHexes: <int>{4, 10, 16, 22, 28},
    requiredItemCount: 1,
    randomizedPlacement: true,
    extractionHex: 29,
    wavesEnabled: true,
    timeLimitRounds: 12,
    replayScoreEnabled: true,
  );
}

/// Book 1 safety contract:
///
/// Ordinary chapter objectives never consume or permanently sacrifice a Being.
/// The Tribute remains a separate authored story event outside this engine.
class SuroyBook1ObjectiveSafety {
  const SuroyBook1ObjectiveSafety._();

  static const bool permitsPermanentBeingSacrifice = false;
  static const bool permitsCoinConsumption = false;
}
