import '../../objectives/domain/suroy_objective_pressure.dart';
import '../../pve/domain/suroy_encounter_difficulty.dart';

class SuroyReplayThreatProfile {
  const SuroyReplayThreatProfile({
    required this.baseBudget,
    required this.waveCount,
    required this.modifierSlots,
  });

  final int baseBudget;
  final int waveCount;
  final int modifierSlots;
}

class SuroyReplayBalanceCatalog {
  const SuroyReplayBalanceCatalog._();

  /// Replay difficulty is intentionally separate from Story progression.
  /// It adjusts replay pressure composition, while Story campaign state and
  /// authored chapter flags remain untouched.
  static SuroyReplayThreatProfile forDifficulty(
    SuroyEncounterDifficulty difficulty,
  ) {
    switch (difficulty) {
      case SuroyEncounterDifficulty.easy:
        return const SuroyReplayThreatProfile(
          baseBudget: 4,
          waveCount: 2,
          modifierSlots: 1,
        );
      case SuroyEncounterDifficulty.normal:
        return const SuroyReplayThreatProfile(
          baseBudget: 6,
          waveCount: 3,
          modifierSlots: 2,
        );
      case SuroyEncounterDifficulty.hard:
        return const SuroyReplayThreatProfile(
          baseBudget: 8,
          waveCount: 4,
          modifierSlots: 3,
        );
    }
  }

  /// Stable replay threat weights. These are composition weights, not HP or
  /// hidden-stat multipliers.
  static int threatCost(SuroyGabaBeingKind being) {
    switch (being) {
      case SuroyGabaBeingKind.duwende:
        return 1;
      case SuroyGabaBeingKind.tiyanak:
        return 1;
      case SuroyGabaBeingKind.aswang:
        return 2;
      case SuroyGabaBeingKind.sirena:
        return 2;
      case SuroyGabaBeingKind.tikbalang:
        return 2;
      case SuroyGabaBeingKind.kapre:
        return 3;
    }
  }

  static int waveThreatCost(Iterable<SuroyGabaWaveEntry> entries) {
    var total = 0;
    for (final entry in entries) {
      total += threatCost(entry.being) * entry.count;
    }
    return total;
  }
}
