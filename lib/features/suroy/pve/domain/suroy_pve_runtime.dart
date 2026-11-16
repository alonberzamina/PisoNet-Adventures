import '../../objectives/domain/suroy_book1_endgame_siege_contract.dart';
import '../../objectives/domain/suroy_objective_pressure.dart';
import 'suroy_book1_boss_combatant.dart';
import 'suroy_pve_being_stats.dart';
import 'suroy_pve_enemy.dart';
import 'suroy_pve_spawn_policy.dart';

class SuroyPveRuntimeState {
  const SuroyPveRuntimeState({
    this.enemies = const <String, SuroyPveEnemy>{},
    this.book1Bosses = const <String, SuroyBook1BossCombatant>{},
    this.waves = const <String, SuroyPveWaveState>{},
    this.completedWaveIds = const <String>{},
    this.nextRuntimeOrdinal = 1,
  });

  final Map<String, SuroyPveEnemy> enemies;
  final Map<String, SuroyBook1BossCombatant> book1Bosses;
  final Map<String, SuroyPveWaveState> waves;
  final Set<String> completedWaveIds;
  final int nextRuntimeOrdinal;

  Iterable<SuroyPveEnemy> get activeEnemies =>
      enemies.values.where((enemy) => enemy.isActive);

  Iterable<SuroyBook1BossCombatant> get activeBook1Bosses =>
      book1Bosses.values.where((boss) => boss.isActive);

  bool isWaveComplete(String waveId) => completedWaveIds.contains(waveId);
}

class SuroyPveSpawnResult {
  const SuroyPveSpawnResult({
    required this.state,
    required this.spawned,
  });

  final SuroyPveRuntimeState state;
  final List<SuroyPveEnemy> spawned;
}

class SuroyPveRuntime {
  const SuroyPveRuntime({
    this.spawnPolicy = const SuroyPveSpawnPolicy(),
  });

  final SuroyPveSpawnPolicy spawnPolicy;

  SuroyPveSpawnResult applyDirective({
    required SuroyPveRuntimeState state,
    required SuroyObjectivePressureDirective directive,
    required List<int> spawnCandidates,
    required int seed,
    Set<int> reservedHexes = const <int>{},
    bool requireFullWaveCapacity = false,
  }) {
    if (state.waves.containsKey(directive.waveId)) {
      return SuroyPveSpawnResult(
        state: state,
        spawned: const <SuroyPveEnemy>[],
      );
    }

    final totalCount = directive.entries.fold<int>(
      0,
      (sum, entry) => sum + entry.count,
    );

    final occupied = <int>{
      ...reservedHexes,
      ...state.activeEnemies.map((enemy) => enemy.hex),
      if (requireFullWaveCapacity)
        ...state.activeBook1Bosses.map((boss) => boss.hex),
    };

    // Story Court requires one free physical hex per incoming Being. Replay
    // keeps its existing allocation contract unless it explicitly opts in.
    final candidates = requireFullWaveCapacity
        ? spawnCandidates.toSet().toList()
        : spawnCandidates;
    if (requireFullWaveCapacity &&
        candidates.where((hex) => !occupied.contains(hex)).length < totalCount) {
      return SuroyPveSpawnResult(
        state: state,
        spawned: const <SuroyPveEnemy>[],
      );
    }

    final chosenHexes = spawnPolicy.chooseSpawnHexes(
      candidates: candidates,
      count: totalCount,
      seed: seed + directive.sequence,
      occupiedHexes: occupied,
    );

    // Reject invalid/partial allocations before publishing a Story wave or
    // reaching the legacy fallback below. The owner can retry the same event.
    if (requireFullWaveCapacity &&
        (chosenHexes.length != totalCount ||
            chosenHexes.toSet().length != totalCount ||
            chosenHexes.any(occupied.contains) ||
            chosenHexes.any((hex) => !candidates.contains(hex)))) {
      return SuroyPveSpawnResult(
        state: state,
        spawned: const <SuroyPveEnemy>[],
      );
    }

    final nextEnemies = <String, SuroyPveEnemy>{...state.enemies};
    final spawned = <SuroyPveEnemy>[];
    var ordinal = state.nextRuntimeOrdinal;
    var spawnIndex = 0;

    for (final entry in directive.entries) {
      for (var copy = 0; copy < entry.count; copy++) {
        final runtimeId = 'gaba_${directive.waveId}_$ordinal';
        final stats = SuroyPveBeingStatsCatalog.forBeing(entry.being);
        final enemy = SuroyPveEnemy(
          runtimeId: runtimeId,
          waveId: directive.waveId,
          being: entry.being,
          modifiers: entry.modifiers,
          hex: chosenHexes.isEmpty ? spawnCandidates.first : chosenHexes[spawnIndex],
          maxHp: stats.maxHp,
          hp: stats.maxHp,
        );
        nextEnemies[runtimeId] = enemy;
        spawned.add(enemy);
        ordinal++;
        spawnIndex++;
      }
    }

    final nextWaves = <String, SuroyPveWaveState>{
      ...state.waves,
      directive.waveId: SuroyPveWaveState(
        waveId: directive.waveId,
        sequence: directive.sequence,
        enemyIds: spawned.map((enemy) => enemy.runtimeId).toSet(),
      ),
    };

    return SuroyPveSpawnResult(
      state: SuroyPveRuntimeState(
        enemies: nextEnemies,
        book1Bosses: state.book1Bosses,
        waves: nextWaves,
        completedWaveIds: state.completedWaveIds,
        nextRuntimeOrdinal: ordinal,
      ),
      spawned: List.unmodifiable(spawned),
    );
  }

  SuroyPveRuntimeState spawnBook1Boss({
    required SuroyPveRuntimeState state,
    required SuroyBook1EndgameBoss boss,
    required int hex,
    required int maxHp,
  }) {
    final runtimeId = 'book1_boss_${boss.name}';
    if (state.book1Bosses.containsKey(runtimeId)) return state;

    final combatant = SuroyBook1BossCombatant(
      runtimeId: runtimeId,
      boss: boss,
      hex: hex,
      maxHp: maxHp,
      hp: maxHp,
    );

    return SuroyPveRuntimeState(
      enemies: state.enemies,
      book1Bosses: Map.unmodifiable(
        <String, SuroyBook1BossCombatant>{
          ...state.book1Bosses,
          runtimeId: combatant,
        },
      ),
      waves: state.waves,
      completedWaveIds: state.completedWaveIds,
      nextRuntimeOrdinal: state.nextRuntimeOrdinal,
    );
  }

  SuroyPveRuntimeState damageBook1Boss({
    required SuroyPveRuntimeState state,
    required String runtimeId,
    required int damage,
    int round = 0,
  }) {
    final boss = state.book1Bosses[runtimeId];
    if (boss == null || !boss.isActive || damage <= 0) return state;

    final nextHp = (boss.hp - damage).clamp(0, boss.maxHp);
    final nextBoss = boss.copyWith(
      hp: nextHp,
      respawnRound: boss.isUpperBody && nextHp == 0 ? round + 1 : null,
      status: nextHp <= 0
          ? SuroyBook1BossCombatantStatus.defeated
          : SuroyBook1BossCombatantStatus.active,
    );

    final bosses = <String, SuroyBook1BossCombatant>{...state.book1Bosses, runtimeId: nextBoss};
    if (boss.isLowerBody && nextHp == 0) {
      final upper = bosses['book1_boss_manananggal'];
      if (upper != null && upper.isUpperBody) {
        bosses[upper.runtimeId] = upper.copyWith(hp: 0,
          status: SuroyBook1BossCombatantStatus.defeated, clearRespawn: true);
      }
    }
    return SuroyPveRuntimeState(
      enemies: state.enemies,
      book1Bosses: Map.unmodifiable(bosses),
      waves: state.waves,
      completedWaveIds: state.completedWaveIds,
      nextRuntimeOrdinal: state.nextRuntimeOrdinal,
    );
  }
  SuroyPveRuntimeState defeatEnemy(
    SuroyPveRuntimeState state,
    String runtimeId,
  ) {
    final enemy = state.enemies[runtimeId];
    if (enemy == null || !enemy.isActive) return state;

    final nextEnemies = <String, SuroyPveEnemy>{
      ...state.enemies,
      runtimeId: enemy.copyWith(status: SuroyPveUnitStatus.defeated),
    };

    final wave = state.waves[enemy.waveId];
    final completed = <String>{...state.completedWaveIds};

    if (wave != null) {
      final allDefeated = wave.enemyIds.every(
        (id) => !(nextEnemies[id]?.isActive ?? false),
      );
      if (allDefeated) completed.add(wave.waveId);
    }

    return SuroyPveRuntimeState(
      enemies: nextEnemies,
      book1Bosses: state.book1Bosses,
      waves: state.waves,
      completedWaveIds: completed,
      nextRuntimeOrdinal: state.nextRuntimeOrdinal,
    );
  }
}
