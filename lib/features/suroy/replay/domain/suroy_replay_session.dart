import '../../objectives/domain/suroy_objective_engine.dart';
import '../../objectives/domain/suroy_objective_pressure_engine.dart';
import '../../pve/domain/suroy_encounter_difficulty.dart';
import '../../pve/domain/suroy_pve_runtime.dart';
import 'suroy_replay_scenario.dart';

class SuroyReplaySession {
  const SuroyReplaySession({
    required this.scenario,
    required this.difficulty,
    required this.seed,
    required this.objectiveState,
    required this.pressureState,
    required this.pveState,
    this.carrierBeingId,
  });

  final SuroyReplayScenarioDefinition scenario;
  final SuroyEncounterDifficulty difficulty;
  final int seed;
  final SuroyObjectiveState objectiveState;
  final SuroyObjectivePressureState pressureState;
  final SuroyPveRuntimeState pveState;
  final String? carrierBeingId;

  bool get completed =>
      objectiveState.status == SuroyObjectiveStatus.completed;

  bool get failed => objectiveState.status == SuroyObjectiveStatus.failed;

  bool get hasKey => objectiveState.foundItems.isNotEmpty;

  SuroyReplaySession copyWith({
    SuroyObjectiveState? objectiveState,
    SuroyObjectivePressureState? pressureState,
    SuroyPveRuntimeState? pveState,
    String? carrierBeingId,
    bool clearCarrier = false,
  }) =>
      SuroyReplaySession(
        scenario: scenario,
        difficulty: difficulty,
        seed: seed,
        objectiveState: objectiveState ?? this.objectiveState,
        pressureState: pressureState ?? this.pressureState,
        pveState: pveState ?? this.pveState,
        carrierBeingId:
            clearCarrier ? null : (carrierBeingId ?? this.carrierBeingId),
      );
}
