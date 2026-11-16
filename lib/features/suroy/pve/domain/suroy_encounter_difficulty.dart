import '../../objectives/domain/suroy_objective_definition.dart';
import '../../objectives/domain/suroy_objective_pressure.dart';

enum SuroyEncounterDifficulty {
  easy,
  normal,
  hard,
}

class SuroyEncounterCombatModifiers {
  const SuroyEncounterCombatModifiers({
    required this.nakaugatHealPerRound,
    required this.gabaDamagePercent,
    this.waveEntryCountDelta = 0,
    this.objectiveRoundDelta = 0,
    this.statusResistancePercent = 0,
  });

  final int nakaugatHealPerRound;
  final int gabaDamagePercent;

  /// Authoring hook for chapter-specific pressure tuning.
  ///
  /// Global M48 presets intentionally leave this at zero.
  final int waveEntryCountDelta;

  /// Authoring hook for hold/survival objective length.
  ///
  /// Global M48 presets intentionally leave this at zero.
  final int objectiveRoundDelta;

  /// Reserved for future PvE status-resistance rules.
  ///
  /// M48 does not apply resistance to any status yet.
  final int statusResistancePercent;

  int scaleGabaDamage(int baseDamage) {
    if (baseDamage <= 0) return 0;
    final percent = gabaDamagePercent < 0 ? 0 : gabaDamagePercent;
    return ((baseDamage * percent) + 50) ~/ 100;
  }

  int adjustedWaveCount(int baseCount) {
    if (baseCount <= 0) return baseCount;
    final adjusted = baseCount + waveEntryCountDelta;
    return adjusted < 1 ? 1 : adjusted;
  }

  int adjustedRequiredRounds(int baseRounds) {
    if (baseRounds <= 0) return baseRounds;
    final adjusted = baseRounds + objectiveRoundDelta;
    return adjusted < 1 ? 1 : adjusted;
  }

  SuroyObjectiveDefinition applyToObjective(
    SuroyObjectiveDefinition definition,
  ) {
    return SuroyObjectiveDefinition(
      id: definition.id,
      kind: definition.kind,
      title: definition.title,
      source: definition.source,
      holdHexes: definition.holdHexes,
      holdRounds: adjustedRequiredRounds(definition.holdRounds),
      itemId: definition.itemId,
      possibleItemHexes: definition.possibleItemHexes,
      requiredItemCount: definition.requiredItemCount,
      randomizedPlacement: definition.randomizedPlacement,
      extractionHex: definition.extractionHex,
      wavesEnabled: definition.wavesEnabled,
      timeLimitRounds: definition.timeLimitRounds,
      requiredSurvivalRounds:
          adjustedRequiredRounds(definition.requiredSurvivalRounds),
      defenseHexes: definition.defenseHexes,
      huntTargetIds: definition.huntTargetIds,
      requiredEliminations: definition.requiredEliminations,
      ritualHexes: definition.ritualHexes,
      requiredRitualDisruptions: definition.requiredRitualDisruptions,
      carrierRules: definition.carrierRules,
      storyFlagOnComplete: definition.storyFlagOnComplete,
      replayScoreEnabled: definition.replayScoreEnabled,
    );
  }

  SuroyObjectivePressureDirective applyToPressure(
    SuroyObjectivePressureDirective directive,
  ) {
    return SuroyObjectivePressureDirective(
      waveId: directive.waveId,
      sequence: directive.sequence,
      entries: <SuroyGabaWaveEntry>[
        for (final entry in directive.entries)
          SuroyGabaWaveEntry(
            being: entry.being,
            count: adjustedWaveCount(entry.count),
            modifiers: entry.modifiers,
          ),
      ],
      storyCaption: directive.storyCaption,
    );
  }
}

class SuroyEncounterDifficultyCatalog {
  const SuroyEncounterDifficultyCatalog._();

  /// First-pass tuning. Centralized here so later playtesting can rebalance
  /// Suroy without touching Dula or individual Being skill contracts.
  static const easy = SuroyEncounterCombatModifiers(
    nakaugatHealPerRound: 12,
    gabaDamagePercent: 90,
  );

  static const normal = SuroyEncounterCombatModifiers(
    nakaugatHealPerRound: 8,
    gabaDamagePercent: 100,
  );

  static const hard = SuroyEncounterCombatModifiers(
    nakaugatHealPerRound: 4,
    gabaDamagePercent: 110,
  );

  static SuroyEncounterCombatModifiers forDifficulty(
    SuroyEncounterDifficulty difficulty,
  ) {
    switch (difficulty) {
      case SuroyEncounterDifficulty.easy:
        return easy;
      case SuroyEncounterDifficulty.normal:
        return normal;
      case SuroyEncounterDifficulty.hard:
        return hard;
    }
  }

  static String labelFor(SuroyEncounterDifficulty difficulty) =>
      difficulty.name.toUpperCase();
}
