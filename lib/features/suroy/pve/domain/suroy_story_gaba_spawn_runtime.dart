import '../../objectives/domain/suroy_objective_pressure.dart';
import 'suroy_pve_runtime.dart';
import 'suroy_story_gaba_manifestation.dart';

/// Story/endgame GABA spawn gateway.
///
/// All existing Story endgame pressure spawns should enter through this wrapper
/// so the existing PvE spawn runtime is reused with Story's full-wave
/// capacity gate and 20-percent manifestation life rule applied consistently.
class SuroyStoryGabaSpawnRuntime {
  const SuroyStoryGabaSpawnRuntime({
    this.runtime = const SuroyPveRuntime(),
    this.manifestation = const SuroyStoryGabaManifestation(),
  });

  final SuroyPveRuntime runtime;
  final SuroyStoryGabaManifestation manifestation;

  SuroyPveSpawnResult applyDirective({
    required SuroyPveRuntimeState state,
    required SuroyObjectivePressureDirective directive,
    required List<int> spawnCandidates,
    required int seed,
    Set<int> reservedHexes = const <int>{},
  }) {
    final spawned = runtime.applyDirective(
      state: state,
      directive: directive,
      spawnCandidates: spawnCandidates,
      seed: seed,
      reservedHexes: reservedHexes,
      requireFullWaveCapacity: true,
    );

    if (spawned.spawned.isEmpty) return spawned;

    final manifestedState = manifestation.applyToSpawned(
      state: spawned.state,
      spawnedRuntimeIds: spawned.spawned.map((enemy) => enemy.runtimeId),
    );

    return SuroyPveSpawnResult(
      state: manifestedState,
      spawned: List.unmodifiable(
        spawned.spawned.map(
          (enemy) => manifestedState.enemies[enemy.runtimeId] ?? enemy,
        ),
      ),
    );
  }
}
