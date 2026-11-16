enum SuroyObjectiveKind {
  holdGround,
  searchRetrieval,
  survival,
  defense,
  escape,
  hunt,
  extermination,
  ritualDisruption,
  bossObjective,
}

enum SuroyObjectiveSource {
  book1Story,
  replayScenario,
}

class SuroyCarrierRules {
  const SuroyCarrierRules({
    this.required = false,
    this.dropOnDefeat = false,
    this.carrierMustReachExtraction = false,
  });

  final bool required;
  final bool dropOnDefeat;
  final bool carrierMustReachExtraction;
}

class SuroyObjectiveDefinition {
  const SuroyObjectiveDefinition({
    required this.id,
    required this.kind,
    required this.title,
    required this.source,
    this.holdHexes = const <int>{},
    this.holdRounds = 0,
    this.itemId,
    this.possibleItemHexes = const <int>{},
    this.requiredItemCount = 0,
    this.randomizedPlacement = false,
    this.extractionHex,
    this.wavesEnabled = false,
    this.timeLimitRounds,
    this.requiredSurvivalRounds = 0,
    this.defenseHexes = const <int>{},
    this.huntTargetIds = const <String>{},
    this.requiredEliminations = 0,
    this.ritualHexes = const <int>{},
    this.requiredRitualDisruptions = 0,
    this.carrierRules = const SuroyCarrierRules(),
    this.storyFlagOnComplete,
    this.replayScoreEnabled = false,
  });

  final String id;
  final SuroyObjectiveKind kind;
  final String title;
  final SuroyObjectiveSource source;

  final Set<int> holdHexes;
  final int holdRounds;

  final String? itemId;
  final Set<int> possibleItemHexes;
  final int requiredItemCount;
  final bool randomizedPlacement;
  final int? extractionHex;
  final bool wavesEnabled;
  final int? timeLimitRounds;

  final int requiredSurvivalRounds;
  final Set<int> defenseHexes;
  final Set<String> huntTargetIds;
  final int requiredEliminations;
  final Set<int> ritualHexes;
  final int requiredRitualDisruptions;

  final SuroyCarrierRules carrierRules;
  final String? storyFlagOnComplete;
  final bool replayScoreEnabled;

  bool get isBook1Story => source == SuroyObjectiveSource.book1Story;
  bool get isReplay => source == SuroyObjectiveSource.replayScenario;
}
