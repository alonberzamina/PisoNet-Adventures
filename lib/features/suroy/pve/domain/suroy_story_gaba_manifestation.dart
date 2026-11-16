import 'suroy_pve_enemy.dart';
import 'suroy_pve_runtime.dart';

/// Story-only GABA manifestation life policy.
///
/// Story endgame GABA reuse the canonical PvE Being stats, but manifest with
/// only 20 percent of canonical base life. Replay difficulty scaling is not
/// part of this policy.
class SuroyStoryGabaManifestation {
  const SuroyStoryGabaManifestation();

  static const int lifePercent = 20;

  int manifestedMaxHp(int canonicalMaxHp) {
    if (canonicalMaxHp <= 0) return 1;
    final scaled = (canonicalMaxHp * lifePercent) ~/ 100;
    return scaled.clamp(1, canonicalMaxHp).toInt();
  }

  SuroyPveEnemy applyToEnemy(SuroyPveEnemy enemy) {
    final manifestedHp = manifestedMaxHp(enemy.maxHp);
    return SuroyPveEnemy(
      runtimeId: enemy.runtimeId,
      waveId: enemy.waveId,
      being: enemy.being,
      modifiers: enemy.modifiers,
      hex: enemy.hex,
      maxHp: manifestedHp,
      hp: manifestedHp,
      status: enemy.status,
    );
  }

  SuroyPveRuntimeState applyToSpawned({
    required SuroyPveRuntimeState state,
    required Iterable<String> spawnedRuntimeIds,
  }) {
    final ids = spawnedRuntimeIds.toSet();
    if (ids.isEmpty) return state;

    final enemies = <String, SuroyPveEnemy>{...state.enemies};
    for (final id in ids) {
      final enemy = enemies[id];
      if (enemy == null) continue;
      enemies[id] = applyToEnemy(enemy);
    }

    return SuroyPveRuntimeState(
      enemies: enemies,
      book1Bosses: state.book1Bosses,
      waves: state.waves,
      completedWaveIds: state.completedWaveIds,
      nextRuntimeOrdinal: state.nextRuntimeOrdinal,
    );
  }
}
