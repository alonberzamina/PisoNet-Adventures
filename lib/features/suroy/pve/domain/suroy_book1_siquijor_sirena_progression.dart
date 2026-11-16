import '../../domain/suroy_book1_endgame_phase.dart';
import '../../objectives/domain/suroy_book1_endgame_siege_contract.dart';
import '../../objectives/domain/suroy_book1_endgame_siquijor_profile.dart';
import '../../objectives/domain/suroy_objective_engine.dart';
import '../../objectives/domain/suroy_objective_pressure_engine.dart';
import 'suroy_book1_boss_skill_state.dart';
import 'suroy_encounter_difficulty.dart';
import 'suroy_player_being.dart';
import 'suroy_player_party_runtime.dart';
import 'suroy_pve_runtime.dart';
import 'suroy_sirena_boss_combat.dart';
import 'suroy_sirena_boss_encounter_state.dart';
import 'suroy_sirena_boss_pattern.dart';

class SuroyBook1SiquijorSirenaEntry {
  const SuroyBook1SiquijorSirenaEntry({
    required this.pve,
    required this.bossSkills,
  });

  final SuroyPveRuntimeState pve;
  final SuroyBook1BossSkillState bossSkills;
}

/// One Chapter 17 Hold Ground -> Sirena transition over existing owners.
///
/// This type owns no turn loop, storage, warning presentation, or damage
/// algorithm. It only proves the reached hold and seeds the existing boss and
/// Book 1 boss-skill owners once.
class SuroyBook1SiquijorSirenaProgression {
  const SuroyBook1SiquijorSirenaProgression();

  static const runtimeId = 'book1_boss_sirena';

  bool canEnter({
    required SuroyBook1EndgamePhase? phase,
    required SuroyObjectiveState? objective,
    required SuroyObjectivePressureState pressure,
    required SuroyPveRuntimeState pve,
    required SuroyPlayerPartyState party,
    required Set<int> accessibleHexes,
    bool allowCasualties = false,
  }) {
    if (phase != SuroyBook1EndgamePhase.ch17SiquijorHoldGround ||
        objective == null ||
        objective.definitionId !=
            SuroyBook1EndgameSiquijorProfile.objectiveId ||
        objective.status != SuroyObjectiveStatus.completed ||
        objective.heldRounds <
            SuroyBook1EndgameSiegeContract.requiredHoldRounds ||
        pve.activeEnemies.isNotEmpty ||
        pve.book1Bosses.containsKey(runtimeId)) {
      return false;
    }
    for (final wave in SuroyBook1EndgameSiquijorProfile.pressure.waves) {
      if (!pressure.emittedWaveIds.contains(wave.id) ||
          !pve.waves.containsKey(wave.id) ||
          !pve.completedWaveIds.contains(wave.id)) {
        return false;
      }
    }
    const requiredKinds = <SuroyPlayerBeingKind>{
      SuroyPlayerBeingKind.aswang,
      SuroyPlayerBeingKind.tikbalang,
      SuroyPlayerBeingKind.duwende,
      SuroyPlayerBeingKind.kapre,
    };
    if (!allowCasualties) {
      if (!party.activeBeings.map((being) => being.kind).toSet().containsAll(
            requiredKinds,
          )) {
        return false;
      }
    } else if (party.activeBeings.isEmpty) {
      return false;
    }
    return canSpawn(
      pve: pve,
      party: party,
      accessibleHexes: accessibleHexes,
    );
  }

  bool canSpawn({
    required SuroyPveRuntimeState pve,
    required SuroyPlayerPartyState party,
    required Set<int> accessibleHexes,
  }) {
    const hex = SuroyBook1EndgameSiquijorProfile.sirenaBossHex;
    return accessibleHexes.contains(hex) &&
        !party.activeBeings.any((being) => being.occupiedHexes.contains(hex)) &&
        !pve.activeEnemies.any((enemy) => enemy.hex == hex) &&
        !pve.activeBook1Bosses.any((boss) => boss.hex == hex);
  }

  SuroyBook1SiquijorSirenaEntry enter({
    required SuroyPveRuntimeState pve,
    required SuroyBook1BossSkillState bossSkills,
    required SuroyPlayerPartyState party,
    required Set<int> accessibleHexes,
    required SuroyEncounterDifficulty difficulty,
  }) {
    if (pve.book1Bosses.containsKey(runtimeId) ||
        bossSkills.sirenaEncounterByBoss.containsKey(runtimeId) ||
        !canSpawn(
          pve: pve,
          party: party,
          accessibleHexes: accessibleHexes,
        )) {
      return SuroyBook1SiquijorSirenaEntry(
        pve: pve,
        bossSkills: bossSkills,
      );
    }
    final nextPve = const SuroyPveRuntime().spawnBook1Boss(
      state: pve,
      boss: SuroyBook1EndgameBoss.sirena,
      hex: SuroyBook1EndgameSiquijorProfile.sirenaBossHex,
      maxHp: SuroySirenaBossProfile.maxHp,
    );
    final encounter = SuroySirenaBossEncounterState(
      pattern: SuroySirenaBossPattern.start(difficulty),
      completedPlayerTurns: 0,
    );
    return SuroyBook1SiquijorSirenaEntry(
      pve: nextPve,
      bossSkills: bossSkills.withSirenaEncounter(runtimeId, encounter),
    );
  }
}
