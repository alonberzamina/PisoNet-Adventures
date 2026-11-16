import '../../objectives/domain/suroy_objective_definition.dart';
import '../../objectives/domain/suroy_objective_pressure.dart';
import '../../pve/domain/suroy_encounter_difficulty.dart';
import 'suroy_replay_balance.dart';

class SuroyReplayScenarioDefinition {
  const SuroyReplayScenarioDefinition({
    required this.id,
    required this.title,
    required this.objective,
    required this.pressure,
    required this.scoreEnabled,
    required this.canonicalStoryMutationAllowed,
  });

  final String id;
  final String title;
  final SuroyObjectiveDefinition objective;
  final SuroyObjectivePressureProfile pressure;
  final bool scoreEnabled;

  /// Must remain false for ordinary replay scenarios.
  final bool canonicalStoryMutationAllowed;
}

class SuroyReplayScenarioCatalog {
  const SuroyReplayScenarioCatalog._();

  static const lostKeyId = 'replay.gaba_incursion.lost_key';

  static SuroyReplayScenarioDefinition lostKey({
    SuroyEncounterDifficulty difficulty = SuroyEncounterDifficulty.normal,
  }) {
    final threat = SuroyReplayBalanceCatalog.forDifficulty(difficulty);

    const candidates = <int>{5, 13, 21, 23};
    const extraction = 27;

    final objective = const SuroyObjectiveDefinition(
      id: lostKeyId,
      kind: SuroyObjectiveKind.searchRetrieval,
      title: 'GABA Incursion - Lost Key',
      source: SuroyObjectiveSource.replayScenario,
      itemId: 'lost_key',
      possibleItemHexes: candidates,
      requiredItemCount: 1,
      randomizedPlacement: true,
      extractionHex: extraction,
      wavesEnabled: true,
      carrierRules: SuroyCarrierRules(
        required: true,
        dropOnDefeat: true,
        carrierMustReachExtraction: true,
      ),
      storyFlagOnComplete: null,
      replayScoreEnabled: true,
    );

    final waves = <SuroyObjectivePressureWave>[];

    if (threat.waveCount >= 1) {
      waves.add(
        const SuroyObjectivePressureWave(
          id: 'lost_key.start',
          trigger: SuroyObjectivePressureTrigger.onObjectiveStart,
          sequence: 1,
          entries: <SuroyGabaWaveEntry>[
            SuroyGabaWaveEntry(
              being: SuroyGabaBeingKind.duwende,
              count: 1,
              modifiers: <SuroyGabaModifier>{SuroyGabaModifier.veiled},
            ),
            SuroyGabaWaveEntry(
              being: SuroyGabaBeingKind.aswang,
              count: 1,
            ),
          ],
          storyCaption: 'A GABA presence closes around the search area.',
        ),
      );
    }

    if (threat.waveCount >= 2) {
      waves.add(
        const SuroyObjectivePressureWave(
          id: 'lost_key.search_pressure',
          trigger: SuroyObjectivePressureTrigger.onItemFound,
          sequence: 1,
          entries: <SuroyGabaWaveEntry>[
            SuroyGabaWaveEntry(
              being: SuroyGabaBeingKind.tiyanak,
              count: 1,
              modifiers: <SuroyGabaModifier>{SuroyGabaModifier.malicious},
            ),
            SuroyGabaWaveEntry(
              being: SuroyGabaBeingKind.tikbalang,
              count: 1,
            ),
          ],
          storyCaption: 'The recovered key draws stronger GABA pressure.',
        ),
      );
    }

    if (threat.waveCount >= 3) {
      waves.add(
        const SuroyObjectivePressureWave(
          id: 'lost_key.extraction_pressure',
          trigger: SuroyObjectivePressureTrigger.onExtractionReached,
          sequence: 1,
          entries: <SuroyGabaWaveEntry>[
            SuroyGabaWaveEntry(
              being: SuroyGabaBeingKind.sirena,
              count: 1,
              modifiers: <SuroyGabaModifier>{SuroyGabaModifier.corrupting},
            ),
            SuroyGabaWaveEntry(
              being: SuroyGabaBeingKind.kapre,
              count: 1,
              modifiers: <SuroyGabaModifier>{SuroyGabaModifier.anchored},
            ),
          ],
          storyCaption: 'Extraction is contested by a final GABA surge.',
        ),
      );
    }

    if (threat.waveCount >= 4) {
      waves.add(
        const SuroyObjectivePressureWave(
          id: 'lost_key.hard_echo',
          trigger: SuroyObjectivePressureTrigger.onItemFound,
          sequence: 2,
          entries: <SuroyGabaWaveEntry>[
            SuroyGabaWaveEntry(
              being: SuroyGabaBeingKind.aswang,
              count: 1,
              modifiers: <SuroyGabaModifier>{
                SuroyGabaModifier.echo,
                SuroyGabaModifier.relentless,
              },
            ),
          ],
          storyCaption: 'An echoing GABA hunter follows the carrier.',
        ),
      );
    }

    return SuroyReplayScenarioDefinition(
      id: lostKeyId,
      title: 'GABA Incursion - Lost Key',
      objective: objective,
      pressure: SuroyObjectivePressureProfile(
        objectiveId: lostKeyId,
        waves: List<SuroyObjectivePressureWave>.unmodifiable(waves),
      ),
      scoreEnabled: true,
      canonicalStoryMutationAllowed: false,
    );
  }

  static const holdGroundId = 'replay.hold_ground.warded_clearing';
  static const survivalId = 'replay.survival.night_watch';
  static const defenseId = 'replay.defense.lantern_guard';
  static const escapeId = 'replay.escape.breakthrough';
  static const ritualDisruptionId = 'replay.ritual_disruption.gaba_knots';

  static const List<String> expandableScenarioIds = <String>[
    lostKeyId,
    holdGroundId,
    survivalId,
    defenseId,
    escapeId,
    ritualDisruptionId,
  ];

  static SuroyReplayScenarioDefinition byId(
    String id, {
    SuroyEncounterDifficulty difficulty = SuroyEncounterDifficulty.normal,
  }) {
    switch (id) {
      case lostKeyId:
        return lostKey(difficulty: difficulty);
      case holdGroundId:
        return holdGround(difficulty: difficulty);
      case survivalId:
        return survival(difficulty: difficulty);
      case defenseId:
        return defense(difficulty: difficulty);
      case escapeId:
        return escape(difficulty: difficulty);
      case ritualDisruptionId:
        return ritualDisruption(difficulty: difficulty);
      default:
        throw ArgumentError.value(id, 'id', 'Unknown Suroy Replay scenario');
    }
  }

  static SuroyReplayScenarioDefinition holdGround({
    SuroyEncounterDifficulty difficulty = SuroyEncounterDifficulty.normal,
  }) {
    final threat = SuroyReplayBalanceCatalog.forDifficulty(difficulty);
    final objective = SuroyObjectiveDefinition(
      id: holdGroundId,
      kind: SuroyObjectiveKind.holdGround,
      title: 'Hold Ground - Warded Clearing',
      source: SuroyObjectiveSource.replayScenario,
      holdHexes: const <int>{12, 13, 15},
      holdRounds: _objectiveRounds(difficulty, easy: 2, normal: 3, hard: 4),
      wavesEnabled: true,
      storyFlagOnComplete: null,
      replayScoreEnabled: true,
    );

    return _scenario(
      id: holdGroundId,
      title: objective.title,
      objective: objective,
      waves: _roundPressure(
        prefix: 'hold_ground',
        threat: threat,
        start: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.duwende,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.anchored},
          ),
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.aswang,
            count: 1,
          ),
        ],
        progress1: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.tikbalang,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.relentless},
          ),
        ],
        progress2: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.kapre,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.anchored},
          ),
        ],
        progress3: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.aswang,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.echo},
          ),
        ],
      ),
    );
  }

  static SuroyReplayScenarioDefinition survival({
    SuroyEncounterDifficulty difficulty = SuroyEncounterDifficulty.normal,
  }) {
    final threat = SuroyReplayBalanceCatalog.forDifficulty(difficulty);
    final objective = SuroyObjectiveDefinition(
      id: survivalId,
      kind: SuroyObjectiveKind.survival,
      title: 'Survival - Night Watch',
      source: SuroyObjectiveSource.replayScenario,
      requiredSurvivalRounds:
          _objectiveRounds(difficulty, easy: 3, normal: 4, hard: 5),
      wavesEnabled: true,
      storyFlagOnComplete: null,
      replayScoreEnabled: true,
    );

    return _scenario(
      id: survivalId,
      title: objective.title,
      objective: objective,
      waves: _roundPressure(
        prefix: 'survival',
        threat: threat,
        start: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(being: SuroyGabaBeingKind.aswang, count: 1),
          SuroyGabaWaveEntry(being: SuroyGabaBeingKind.duwende, count: 1),
        ],
        progress1: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.tiyanak,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.malicious},
          ),
        ],
        progress2: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.sirena,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.corrupting},
          ),
        ],
        progress3: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.aswang,
            count: 1,
            modifiers: <SuroyGabaModifier>{
              SuroyGabaModifier.echo,
              SuroyGabaModifier.relentless,
            },
          ),
        ],
      ),
    );
  }

  static SuroyReplayScenarioDefinition defense({
    SuroyEncounterDifficulty difficulty = SuroyEncounterDifficulty.normal,
  }) {
    final threat = SuroyReplayBalanceCatalog.forDifficulty(difficulty);
    final objective = SuroyObjectiveDefinition(
      id: defenseId,
      kind: SuroyObjectiveKind.defense,
      title: 'Defense - Lantern Guard',
      source: SuroyObjectiveSource.replayScenario,
      defenseHexes: const <int>{14},
      requiredSurvivalRounds:
          _objectiveRounds(difficulty, easy: 3, normal: 4, hard: 5),
      wavesEnabled: true,
      storyFlagOnComplete: null,
      replayScoreEnabled: true,
    );

    return _scenario(
      id: defenseId,
      title: objective.title,
      objective: objective,
      waves: _roundPressure(
        prefix: 'defense',
        threat: threat,
        start: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.kapre,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.anchored},
          ),
          SuroyGabaWaveEntry(being: SuroyGabaBeingKind.duwende, count: 1),
        ],
        progress1: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.tikbalang,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.frenzied},
          ),
        ],
        progress2: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.tiyanak,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.malicious},
          ),
        ],
        progress3: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.sirena,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.corrupting},
          ),
        ],
      ),
    );
  }

  static SuroyReplayScenarioDefinition escape({
    SuroyEncounterDifficulty difficulty = SuroyEncounterDifficulty.normal,
  }) {
    final threat = SuroyReplayBalanceCatalog.forDifficulty(difficulty);
    final objective = SuroyObjectiveDefinition(
      id: escapeId,
      kind: SuroyObjectiveKind.escape,
      title: 'Escape - Breakthrough',
      source: SuroyObjectiveSource.replayScenario,
      extractionHex: 27,
      timeLimitRounds:
          _objectiveRounds(difficulty, easy: 7, normal: 6, hard: 5),
      wavesEnabled: true,
      storyFlagOnComplete: null,
      replayScoreEnabled: true,
    );

    return _scenario(
      id: escapeId,
      title: objective.title,
      objective: objective,
      waves: _roundPressure(
        prefix: 'escape',
        threat: threat,
        start: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.aswang,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.relentless},
          ),
        ],
        progress1: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.tikbalang,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.relentless},
          ),
        ],
        progress2: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.sirena,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.corrupting},
          ),
        ],
        progress3: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.tiyanak,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.malicious},
          ),
        ],
      ),
    );
  }

  static SuroyReplayScenarioDefinition ritualDisruption({
    SuroyEncounterDifficulty difficulty = SuroyEncounterDifficulty.normal,
  }) {
    final threat = SuroyReplayBalanceCatalog.forDifficulty(difficulty);
    final objective = SuroyObjectiveDefinition(
      id: ritualDisruptionId,
      kind: SuroyObjectiveKind.ritualDisruption,
      title: 'Ritual Disruption - GABA Knots',
      source: SuroyObjectiveSource.replayScenario,
      ritualHexes: const <int>{5, 13, 21},
      requiredRitualDisruptions:
          _objectiveRounds(difficulty, easy: 2, normal: 2, hard: 3),
      wavesEnabled: true,
      storyFlagOnComplete: null,
      replayScoreEnabled: true,
    );

    return _scenario(
      id: ritualDisruptionId,
      title: objective.title,
      objective: objective,
      waves: _roundPressure(
        prefix: 'ritual',
        threat: threat,
        start: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.duwende,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.veiled},
          ),
        ],
        progress1: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.kapre,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.anchored},
          ),
        ],
        progress2: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.aswang,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.malicious},
          ),
        ],
        progress3: const <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.tikbalang,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.frenzied},
          ),
        ],
      ),
    );
  }

  static SuroyReplayScenarioDefinition _scenario({
    required String id,
    required String title,
    required SuroyObjectiveDefinition objective,
    required List<SuroyObjectivePressureWave> waves,
  }) =>
      SuroyReplayScenarioDefinition(
        id: id,
        title: title,
        objective: objective,
        pressure: SuroyObjectivePressureProfile(
          objectiveId: id,
          waves: List<SuroyObjectivePressureWave>.unmodifiable(waves),
        ),
        scoreEnabled: true,
        canonicalStoryMutationAllowed: false,
      );

  static List<SuroyObjectivePressureWave> _roundPressure({
    required String prefix,
    required SuroyReplayThreatProfile threat,
    required List<SuroyGabaWaveEntry> start,
    required List<SuroyGabaWaveEntry> progress1,
    required List<SuroyGabaWaveEntry> progress2,
    required List<SuroyGabaWaveEntry> progress3,
  }) {
    final waves = <SuroyObjectivePressureWave>[];

    if (threat.waveCount >= 1) {
      waves.add(
        SuroyObjectivePressureWave(
          id: '$prefix.start',
          trigger: SuroyObjectivePressureTrigger.onObjectiveStart,
          sequence: 1,
          entries: start,
        ),
      );
    }
    if (threat.waveCount >= 2) {
      waves.add(
        SuroyObjectivePressureWave(
          id: '$prefix.progress.1',
          trigger: SuroyObjectivePressureTrigger.onHoldProgress,
          sequence: 1,
          entries: progress1,
        ),
      );
    }
    if (threat.waveCount >= 3) {
      waves.add(
        SuroyObjectivePressureWave(
          id: '$prefix.progress.2',
          trigger: SuroyObjectivePressureTrigger.onHoldProgress,
          sequence: 2,
          entries: progress2,
        ),
      );
    }
    if (threat.waveCount >= 4) {
      waves.add(
        SuroyObjectivePressureWave(
          id: '$prefix.progress.3',
          trigger: SuroyObjectivePressureTrigger.onHoldProgress,
          sequence: 3,
          entries: progress3,
        ),
      );
    }

    return List<SuroyObjectivePressureWave>.unmodifiable(waves);
  }

  static int _objectiveRounds(
    SuroyEncounterDifficulty difficulty, {
    required int easy,
    required int normal,
    required int hard,
  }) {
    switch (difficulty) {
      case SuroyEncounterDifficulty.easy:
        return easy;
      case SuroyEncounterDifficulty.normal:
        return normal;
      case SuroyEncounterDifficulty.hard:
        return hard;
    }
  }

}
