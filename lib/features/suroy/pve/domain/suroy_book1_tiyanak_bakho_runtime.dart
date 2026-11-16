import 'dart:math' as math;
import '../../court/domain/suroy_hex_rules.dart';
import '../../objectives/domain/suroy_book1_endgame_siege_contract.dart';
import '../../objectives/domain/suroy_objective_pressure.dart';
import 'suroy_book1_boss_combatant.dart';
import 'suroy_book1_boss_skill_state.dart';
import 'suroy_encounter_difficulty.dart';
import 'suroy_player_party_runtime.dart';
import 'suroy_pve_runtime.dart';
import 'suroy_pve_status_state.dart';
import 'suroy_story_gaba_spawn_runtime.dart';

/// Authored pool hook. All current difficulties intentionally use the approved
/// initial pool; later difficulty authoring can replace individual entries.
class SuroyTiyanakBakhoPools {
  const SuroyTiyanakBakhoPools({this.byDifficulty = const {}});
  final Map<SuroyEncounterDifficulty, List<SuroyGabaBeingKind>> byDifficulty;
  static const initial = <SuroyGabaBeingKind>[
    SuroyGabaBeingKind.aswang, SuroyGabaBeingKind.tikbalang, SuroyGabaBeingKind.duwende,
  ];
  List<SuroyGabaBeingKind> forDifficulty(SuroyEncounterDifficulty difficulty) =>
      byDifficulty[difficulty] ?? initial;
}

class SuroyTiyanakBakhoResult {
  const SuroyTiyanakBakhoResult({required this.state, required this.skills,
    this.spawnedIds = const <String>{}});
  final SuroyPveRuntimeState state;
  final SuroyBook1BossSkillState skills;
  final Set<String> spawnedIds;
  bool get applied => spawnedIds.length == 3;
}

/// Boss-only authored summon. Existing Story gateway owns actual GABA creation.
class SuroyBook1TiyanakBakhoRuntime {
  const SuroyBook1TiyanakBakhoRuntime({this.pools = const SuroyTiyanakBakhoPools()});
  final SuroyTiyanakBakhoPools pools;
  static String openingWaveId(String bossId) => 'book1.tiyanak.opening.$bossId';
  static String waveId(String bossId) => 'book1.tiyanak.bakho.$bossId';

  List<int> forwardHexes({required SuroyBook1BossCombatant boss,
      required SuroyPveRuntimeState state, required SuroyPlayerPartyState party,
      required Set<int> accessibleHexes, required Set<int> reservedHexes}) {
    final allies=party.activeBeings.toList()..sort((a,b) {
      final d=SuroyHexRules.distance(boss.hex,a.hex).compareTo(SuroyHexRules.distance(boss.hex,b.hex));
      return d!=0?d:a.runtimeId.compareTo(b.runtimeId);
    });
    if(allies.isEmpty) return const [];
    final target=allies.first.hex;
    // Horizontal doubled coordinates preserve the Court's odd-row offset.
    (int,int) point(int hex) {
      final c=SuroyHexRules.coordinates(hex);
      return (2*c.$2+(c.$1 & 1),c.$1);
    }
    final origin=point(boss.hex);final aim=point(target);
    final dx=aim.$1-origin.$1;final dy=aim.$2-origin.$2;
    final occupied=<int>{...reservedHexes,
      for(final ally in party.activeBeings) ...ally.occupiedHexes,
      for(final enemy in state.activeEnemies) enemy.hex,
      for(final other in state.activeBook1Bosses) other.hex,
    };
    final reachable=<int>{boss.hex};var frontier=<int>{boss.hex};
    for(var step=0;step<2;step++) {
      final next=<int>{};
      for(final hex in frontier) {
        for(final candidate in SuroyHexRules.adjacentHexes(hex)) {
          if(accessibleHexes.contains(candidate) && !occupied.contains(candidate) &&
              reachable.add(candidate)) next.add(candidate);
        }
      }
      frontier=next;
    }
    final candidates=reachable.where((hex) {
      if(hex==boss.hex || occupied.contains(hex)) return false;
      final p=point(hex);
      // Positive dot product: toward the nearest active ally, never behind.
      return (p.$1-origin.$1)*dx+3*(p.$2-origin.$2)*dy>0;
    }).toList()..sort((a,b) {
      final near=SuroyHexRules.distance(boss.hex,a).compareTo(SuroyHexRules.distance(boss.hex,b));
      if(near!=0)return near;
      final aimDistance=SuroyHexRules.distance(a,target).compareTo(SuroyHexRules.distance(b,target));
      return aimDistance!=0?aimDistance:SuroyHexRules.displayNumber(a).compareTo(SuroyHexRules.displayNumber(b));
    });
    return candidates;
  }

  SuroyTiyanakBakhoResult resolve({required SuroyBook1BossCombatant boss,
      required SuroyPveRuntimeState state, required SuroyPlayerPartyState party,
      required SuroyBook1BossSkillState skills, required SuroyPveStatusState statuses,
      required SuroyEncounterDifficulty difficulty, required Set<int> accessibleHexes,
      required Set<int> reservedHexes, required math.Random random,
      bool opening = false}) {
    final unchanged=SuroyTiyanakBakhoResult(state:state,skills:skills);
    final groupId = opening ? openingWaveId(boss.runtimeId) : waveId(boss.runtimeId);
    if(!boss.isActive || boss.boss!=SuroyBook1EndgameBoss.tiyanak ||
        (!opening && (statuses.attackDisabled(boss.runtimeId) ||
          skills.tiyanakBakhoUsedBossIds.contains(boss.runtimeId))) ||
        state.waves.containsKey(groupId)) return unchanged;
    final pool=pools.forDifficulty(difficulty);
    if(pool.isEmpty) return unchanged;
    final positions=forwardHexes(boss:boss,state:state,party:party,
      accessibleHexes:accessibleHexes,reservedHexes:reservedHexes);
    if(positions.length<3) return unchanged;
    final entries=<SuroyGabaWaveEntry>[
      for(var draw=0;draw<3;draw++) SuroyGabaWaveEntry(
        being:pool[random.nextInt(pool.length)],count:1),
    ];
    final spawned=const SuroyStoryGabaSpawnRuntime().applyDirective(
      state:state,directive:SuroyObjectivePressureDirective(
        waveId:groupId,sequence:1,entries:entries),
      spawnCandidates:positions.take(3).toList(),seed:0,
      reservedHexes:<int>{...reservedHexes,
        for(final ally in party.activeBeings) ...ally.occupiedHexes,
        for(final other in state.activeBook1Bosses) other.hex});
    if(spawned.spawned.length!=3) return unchanged;
    return SuroyTiyanakBakhoResult(state:spawned.state,
      skills:opening ? skills : skills.useTiyanakBakho(boss.runtimeId),
      spawnedIds:Set<String>.unmodifiable(spawned.spawned.map((e)=>e.runtimeId)));
  }
}
