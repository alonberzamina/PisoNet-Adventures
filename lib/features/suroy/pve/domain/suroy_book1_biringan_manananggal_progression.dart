import 'dart:collection';
import 'dart:math';
import '../../domain/suroy_manananggal_lower_spawn_locations.dart';
import '../../domain/suroy_endgame_party_sight.dart';
import '../../court/domain/suroy_court_3x10_foundation.dart';
import 'suroy_book1_boss_combatant.dart';
import '../../domain/suroy_book1_endgame_phase.dart';
import '../../objectives/domain/suroy_book1_endgame_biringan_profile.dart';
import '../../objectives/domain/suroy_book1_endgame_siege_contract.dart';
import '../../objectives/domain/suroy_objective_engine.dart';
import '../../objectives/domain/suroy_objective_pressure_engine.dart';
import 'suroy_player_being.dart';
import 'suroy_player_party_runtime.dart';
import 'suroy_pve_runtime.dart';

/// One authored Chapter 16 transition over the existing runtime owners.
/// Uses the existing boss state and damage/turn pipeline for the authored pair.
class SuroyBook1BiringanManananggalProgression {
  const SuroyBook1BiringanManananggalProgression();

  static const runtimeId = 'book1_boss_manananggal';
  static const lowerRuntimeId = 'book1_boss_manananggal:lower';

  List<int> eligibleLowerSpawnHexes(SuroyPveRuntimeState pve, SuroyPlayerPartyState party, {
    int fallbackHex = SuroyBook1EndgameBiringanProfile.kapreAnchorHex,
    Set<int>? visibleHexes,
    Set<int>? accessibleHexes,
  }) {
    final accessible = accessibleHexes ?? <int>{
      for (var h = 0; h < SuroyCourt3x10Foundation.hexCount; h++) h,
    };
    final visible = visibleHexes ?? const SuroyEndgamePartySight()
        .visibleNow(party: party, fallbackHex: fallbackHex);
    final occupied = <int>{
      fallbackHex,
      for (final b in party.activeBeings) ...b.occupiedHexes,
      for (final e in pve.activeEnemies) e.hex,
      for (final b in pve.activeBook1Bosses) b.hex,
      SuroyBook1EndgameBiringanProfile.hiddenBossHex,
    };
    // Reachability uses the same exact Court adjacency and physical blockers.
    // Start from controllable allies; a stationary Kapre is not a search route.
    final reachable = <int>{};
    final queue = Queue<int>();
    for (final ally in party.activeBeings) {
      if (ally.kind != SuroyPlayerBeingKind.kapre && accessible.contains(ally.hex)) {
        if (reachable.add(ally.hex)) queue.add(ally.hex);
      }
    }
    while (queue.isNotEmpty) {
      for (final next in SuroyCourt3x10Foundation.adjacentHexes(queue.removeFirst())) {
        if (!accessible.contains(next) || occupied.contains(next)) continue;
        if (reachable.add(next)) queue.add(next);
      }
    }
    return List<int>.unmodifiable(SuroyManananggalLowerSpawnLocations.internalHexes
        .where((hex) => accessible.contains(hex) && reachable.contains(hex) &&
            !visible.contains(hex) && !occupied.contains(hex)));

  }

  SuroyPveRuntimeState _replace(SuroyPveRuntimeState state, Map<String, SuroyBook1BossCombatant> bosses) =>
      SuroyPveRuntimeState(enemies: state.enemies, book1Bosses: Map.unmodifiable(bosses),
        waves: state.waves, completedWaveIds: state.completedWaveIds,
        nextRuntimeOrdinal: state.nextRuntimeOrdinal);

  SuroyPveRuntimeState beginRound({required SuroyPveRuntimeState pve,
      required SuroyPlayerPartyState party, required int round,
      required Set<int> accessibleHexes}) {
    final upper = pve.book1Bosses[runtimeId];
    final lower = pve.book1Bosses[lowerRuntimeId];
    if (upper == null || !upper.isUpperBody || upper.respawnRound == null ||
        upper.respawnRound! > round || lower == null || !lower.isActive) return pve;
    final occupied = <int>{for (final b in party.activeBeings) ...b.occupiedHexes,
      for (final e in pve.activeEnemies) e.hex, for (final b in pve.activeBook1Bosses) b.hex};
    final candidates = <int>[upper.hex, SuroyBook1EndgameBiringanProfile.hiddenBossHex,
      ...(accessibleHexes.toList()..sort())];
    for (final hex in candidates) {
      if (!accessibleHexes.contains(hex) || occupied.contains(hex)) continue;
      return _replace(pve, {...pve.book1Bosses, runtimeId: upper.copyWith(hex: hex,
        hp: upper.maxHp, status: SuroyBook1BossCombatantStatus.active, clearRespawn: true)});
    }
    return pve; // No overlap: preserve pending return until a legal hex is free.
  }

  bool canEnter({
    required SuroyBook1EndgamePhase? phase,
    required SuroyObjectiveState? objective,
    required SuroyObjectivePressureState pressure,
    required SuroyPveRuntimeState pve,
    required SuroyPlayerPartyState party,
    int fallbackHex = SuroyBook1EndgameBiringanProfile.kapreAnchorHex,
    Set<int>? visibleHexes,
    Set<int>? accessibleHexes,
    bool allowCasualties = false,
  }) {
    if (phase != SuroyBook1EndgamePhase.ch16BiringanArrival &&
        phase != SuroyBook1EndgamePhase.ch16BiringanHoldGround) return false;
    if (objective == null || objective.definitionId != SuroyBook1EndgameBiringanProfile.objectiveId ||
        objective.status != SuroyObjectiveStatus.completed ||
        objective.heldRounds < SuroyBook1EndgameSiegeContract.requiredHoldRounds ||
        pve.activeEnemies.isNotEmpty ||
        pve.book1Bosses.containsKey(runtimeId)) return false;
    // Wave 3 is admitted on the third Pass. Finish that authored wave before
    // opening the boss phase; completing the hold must not skip its enemies.
    for (final wave in SuroyBook1EndgameBiringanProfile.pressure.waves) {
      if (!pressure.emittedWaveIds.contains(wave.id) ||
          !pve.waves.containsKey(wave.id) ||
          !pve.completedWaveIds.contains(wave.id)) return false;
    }
    final requiredKinds = <SuroyPlayerBeingKind>{
      SuroyPlayerBeingKind.aswang, SuroyPlayerBeingKind.tikbalang,
      SuroyPlayerBeingKind.duwende, SuroyPlayerBeingKind.kapre,
    };
    final activeKinds = party.activeBeings.map((b) => b.kind).toSet();
    if (!allowCasualties) {
      if (!activeKinds.containsAll(requiredKinds)) return false;
    } else if (party.activeBeings.isEmpty) {
      return false;
    }
    return canSpawn(pve: pve, party: party, fallbackHex: fallbackHex,
      visibleHexes: visibleHexes, accessibleHexes: accessibleHexes);
  }

  bool canSpawn({
    required SuroyPveRuntimeState pve,
    required SuroyPlayerPartyState party,
    int fallbackHex = SuroyBook1EndgameBiringanProfile.kapreAnchorHex,
    Set<int>? visibleHexes,
    Set<int>? accessibleHexes,
  }) {
    const hex = SuroyBook1EndgameBiringanProfile.hiddenBossHex;
    return (accessibleHexes == null || accessibleHexes.contains(hex)) && eligibleLowerSpawnHexes(pve, party, fallbackHex: fallbackHex, visibleHexes: visibleHexes, accessibleHexes: accessibleHexes).isNotEmpty && !party.activeBeings.any((b) => b.occupiedHexes.contains(hex)) &&
        !pve.activeEnemies.any((e) => e.hex == hex) &&
        !pve.activeBook1Bosses.any((b) => b.hex == hex);
  }

  SuroyPveRuntimeState spawn({
    required SuroyPveRuntimeState pve,
    required SuroyPlayerPartyState party,
    int fallbackHex = SuroyBook1EndgameBiringanProfile.kapreAnchorHex,
    Set<int>? visibleHexes,
    Set<int>? accessibleHexes,
    Random? random,
  }) {
    // An existing defeated boss is authoritative too; never resurrect it.
    if (pve.book1Bosses.containsKey(runtimeId) || !canSpawn(pve: pve, party: party, fallbackHex: fallbackHex, visibleHexes: visibleHexes, accessibleHexes: accessibleHexes)) {
      return pve;
    }
    // Eligibility getters never draw random numbers. Draw once, only after
    // confirming this is a fresh admissible entry. The snapshot owns the result.
    final candidates = eligibleLowerSpawnHexes(pve, party, fallbackHex: fallbackHex,
      visibleHexes: visibleHexes, accessibleHexes: accessibleHexes);
    final lowerHex = candidates[(random ?? Random()).nextInt(candidates.length)];
    // K51: authored hostile HP is independent of allied HP parity.
    const bossBaseHp = 45;
    final spawned = const SuroyPveRuntime().spawnBook1Boss(
      state: pve, boss: SuroyBook1EndgameBoss.manananggal,
      hex: SuroyBook1EndgameBiringanProfile.hiddenBossHex, maxHp: bossBaseHp * 2);
    return _replace(spawned, {
      ...spawned.book1Bosses,
      runtimeId: SuroyBook1BossCombatant(runtimeId: runtimeId,
        boss: SuroyBook1EndgameBoss.manananggal,
        hex: SuroyBook1EndgameBiringanProfile.hiddenBossHex,
        maxHp: bossBaseHp * 2, hp: bossBaseHp * 2, bodyPart: SuroyBook1BossBodyPart.upper),
      lowerRuntimeId: SuroyBook1BossCombatant(runtimeId: lowerRuntimeId,
        boss: SuroyBook1EndgameBoss.manananggal, hex: lowerHex,
        maxHp: bossBaseHp, hp: bossBaseHp, bodyPart: SuroyBook1BossBodyPart.lower),
    });
  }
}
