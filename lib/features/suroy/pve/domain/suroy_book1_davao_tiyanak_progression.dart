import '../../domain/suroy_book1_endgame_phase.dart';
import '../../objectives/domain/suroy_book1_endgame_davao_profile.dart';
import '../../objectives/domain/suroy_book1_endgame_siege_contract.dart';
import '../../objectives/domain/suroy_objective_engine.dart';
import '../../objectives/domain/suroy_objective_pressure_engine.dart';
import 'suroy_player_being.dart';
import 'suroy_player_party_runtime.dart';
import 'suroy_pve_runtime.dart';

/// One authored Chapter 16 transition over the existing runtime owners.
/// No objective, spawning, attack or turn algorithm is implemented here.
class SuroyBook1DavaoTiyanakProgression {
  const SuroyBook1DavaoTiyanakProgression();

  static const runtimeId = 'book1_boss_tiyanak';

  bool canEnter({
    required SuroyBook1EndgamePhase? phase,
    required SuroyObjectiveState? objective,
    required SuroyObjectivePressureState pressure,
    required SuroyPveRuntimeState pve,
    required SuroyPlayerPartyState party,
    bool allowCasualties = false,
  }) {
    if (phase != SuroyBook1EndgamePhase.ch16DavaoArrival &&
        phase != SuroyBook1EndgamePhase.ch16DavaoHoldGround) return false;
    if (objective == null || objective.definitionId != SuroyBook1EndgameDavaoProfile.objectiveId ||
        objective.status != SuroyObjectiveStatus.completed ||
        objective.heldRounds < SuroyBook1EndgameSiegeContract.requiredHoldRounds ||
        pve.activeEnemies.isNotEmpty ||
        pve.book1Bosses.containsKey(runtimeId)) return false;
    // Wave 3 is admitted on the third Pass. Finish that authored wave before
    // opening the boss phase; completing the hold must not skip its enemies.
    for (final wave in SuroyBook1EndgameDavaoProfile.pressure.waves) {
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
    return canSpawn(pve: pve, party: party);
  }

  bool canSpawn({
    required SuroyPveRuntimeState pve,
    required SuroyPlayerPartyState party,
  }) {
    const hex = SuroyBook1EndgameDavaoProfile.hiddenBossHex;
    return !party.activeBeings.any((b) => b.occupiedHexes.contains(hex)) &&
        !pve.activeEnemies.any((e) => e.hex == hex) &&
        !pve.activeBook1Bosses.any((b) => b.hex == hex);
  }

  SuroyPveRuntimeState spawn({
    required SuroyPveRuntimeState pve,
    required SuroyPlayerPartyState party,
  }) {
    // An existing defeated boss is authoritative too; never resurrect it.
    if (pve.book1Bosses.containsKey(runtimeId) || !canSpawn(pve: pve, party: party)) {
      return pve;
    }
    // K51: authored hostile HP is independent of allied HP parity.
    const bossBaseHp = 35;
    return const SuroyPveRuntime().spawnBook1Boss(
      state: pve, boss: SuroyBook1EndgameBoss.tiyanak,
      hex: SuroyBook1EndgameDavaoProfile.hiddenBossHex, maxHp: bossBaseHp,
    );
  }
}
