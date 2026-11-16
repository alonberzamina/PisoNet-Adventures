import 'dart:math';
import '../../objectives/domain/suroy_book1_endgame_davao_profile.dart';
import 'suroy_book1_boss_skill_state.dart';
import 'suroy_book1_davao_tiyanak_progression.dart';
import 'suroy_book1_tiyanak_bakho_runtime.dart';
import 'suroy_encounter_difficulty.dart';
import 'suroy_player_party_runtime.dart';
import 'suroy_pve_runtime.dart';
import 'suroy_pve_status_state.dart';

/// Atomic fresh boss + three companions; existing reached bosses are untouched.
/// Reuses the authored boss seed, summon placement, pool and Story gateway.
class SuroyBook1TiyanakOpeningRuntime {
  const SuroyBook1TiyanakOpeningRuntime();
  SuroyPveRuntimeState prepare({required SuroyPveRuntimeState pve,
      required SuroyPlayerPartyState party, required SuroyEncounterDifficulty difficulty,
      required Set<int> accessibleHexes, required Set<int> reservedHexes,
      required Random random}) {
    const id = SuroyBook1DavaoTiyanakProgression.runtimeId;
    if (pve.book1Bosses.containsKey(id) ||
        reservedHexes.contains(SuroyBook1EndgameDavaoProfile.hiddenBossHex)) return pve;
    final bossState = const SuroyBook1DavaoTiyanakProgression().spawn(pve: pve, party: party);
    final boss = bossState.book1Bosses[id];
    if (boss == null) return pve;
    final group = const SuroyBook1TiyanakBakhoRuntime().resolve(
      boss: boss, state: bossState, party: party,
      skills: const SuroyBook1BossSkillState(), statuses: const SuroyPveStatusState(),
      difficulty: difficulty, accessibleHexes: accessibleHexes,
      reservedHexes: reservedHexes, random: random, opening: true);
    return group.applied ? group.state : pve;
  }
}
