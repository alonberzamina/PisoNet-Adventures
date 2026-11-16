import 'dart:math';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_tiyanak_bakho_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_combatant.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';

const boss=SuroyBook1BossCombatant(runtimeId:'book1_boss_tiyanak',boss:SuroyBook1EndgameBoss.tiyanak,
    hex:1,maxHp:35,hp:35);
const initial=SuroyPveRuntimeState(book1Bosses:{'book1_boss_tiyanak':boss},nextRuntimeOrdinal:40);
const party=SuroyPlayerPartyState(beings:{'ally':SuroyPlayerBeing(runtimeId:'ally',
  kind:SuroyPlayerBeingKind.aswang,hex:29,maxHp:50,hp:50,attackDamage:20,attackRange:1)});
const runtime=SuroyBook1TiyanakBakhoRuntime();
final accessible=Set<int>.from(List.generate(30,(i)=>i));
class FixedRandom implements Random {
  int calls=0;
  @override int nextInt(int max) {calls++;return 0;}
  @override bool nextBool()=>false;
  @override double nextDouble()=>0;
}
SuroyTiyanakBakhoResult cast({SuroyPveRuntimeState state=initial,
  SuroyBook1BossSkillState skills=const SuroyBook1BossSkillState(),
  SuroyPveStatusState statuses=const SuroyPveStatusState(),Set<int> reserved=const {},
  SuroyEncounterDifficulty difficulty=SuroyEncounterDifficulty.normal,
  SuroyBook1TiyanakBakhoRuntime service=runtime,Random? random}) =>service.resolve(
    boss:boss,state:state,party:party,skills:skills,statuses:statuses,difficulty:difficulty,
    accessibleHexes:accessible,reservedHexes:reserved,random:random??FixedRandom());
void main() {
  test('Bakho creates exactly three ordinary front summons through Story manifestation', () {
    final choices=runtime.forwardHexes(boss:boss,state:initial,party:party,
      accessibleHexes:accessible,reservedHexes:{});
    expect(choices.length,greaterThanOrEqualTo(3));
    final rng=FixedRandom();final result=cast(random:rng);
    expect(result.applied,isTrue);expect(rng.calls,3);
    expect(result.state.activeEnemies,hasLength(3));
    expect(result.state.activeEnemies.map((e)=>e.hex).toSet(),choices.take(3).toSet());
    expect(result.state.activeEnemies.every((e)=>e.being==SuroyGabaBeingKind.aswang),isTrue,
      reason:'Independent draws permit duplicates.');
    expect(result.state.activeEnemies.every((e)=>e.hp==10 && e.maxHp==10 && e.modifiers.isEmpty),isTrue);
    expect(result.state.nextRuntimeOrdinal,43);
    expect(result.state.book1Bosses[boss.runtimeId],same(boss));
    expect(result.skills.tiyanakBakhoUsedBossIds,{boss.runtimeId});
    expect(result.state.activeEnemies.any((e)=>e.hex==boss.hex || e.hex==29),isFalse);
  });
  test('insufficient free forward space does not spend state or random draws', () {
    final choices=runtime.forwardHexes(boss:boss,state:initial,party:party,
      accessibleHexes:accessible,reservedHexes:{});
    final rng=FixedRandom();final result=cast(reserved:choices.skip(2).toSet(),random:rng);
    expect(result.applied,isFalse);expect(result.state,same(initial));
    expect(result.skills.tiyanakBakhoUsedBossIds,isEmpty);expect(rng.calls,0);
    expect(cast().applied,isTrue,reason:'A later legal opportunity remains available.');
  });
  test('attack-disabled boss cannot use Bakho', () {
    final r=cast(statuses:const SuroyPveStatusState().disableAttackForTurns(boss.runtimeId,1));
    expect(r.applied,isFalse);expect(r.state,same(initial));expect(r.skills.tiyanakBakhoUsedBossIds,isEmpty);
  });
  test('difficulty selects an authored pool without changing summon count', () {
    const pools=SuroyTiyanakBakhoPools(byDifficulty:{
      SuroyEncounterDifficulty.easy:[SuroyGabaBeingKind.duwende],
      SuroyEncounterDifficulty.normal:[SuroyGabaBeingKind.aswang],
      SuroyEncounterDifficulty.hard:[SuroyGabaBeingKind.tikbalang],
    });
    for(final d in SuroyEncounterDifficulty.values) {
      final r=cast(difficulty:d,service:const SuroyBook1TiyanakBakhoRuntime(pools:pools));
      expect(r.spawnedIds,hasLength(3));
      expect(r.state.activeEnemies.every((e)=>e.being==pools.forDifficulty(d).single),isTrue);
      expect(const SuroyTiyanakBakhoPools().forDifficulty(d),SuroyTiyanakBakhoPools.initial);
    }
  });
  test('codec round trip preserves once-only cast and exact random summons', () {
    final used=cast(random:Random(12));
    final restoredSkills=SuroyBook1EndgameRuntimeStateCodec.book1BossSkillFromJson(
      SuroyBook1EndgameRuntimeStateCodec.book1BossSkillToJson(used.skills));
    final restoredState=SuroyBook1EndgameRuntimeStateCodec.pveRuntimeFromJson(
      SuroyBook1EndgameRuntimeStateCodec.pveRuntimeToJson(used.state));
    final rng=FixedRandom();final repeat=cast(state:restoredState,skills:restoredSkills,random:rng);
    expect(repeat.applied,isFalse);expect(repeat.state,same(restoredState));expect(rng.calls,0);
    expect(SuroyBook1EndgameRuntimeStateCodec.pveRuntimeToJson(repeat.state),
      SuroyBook1EndgameRuntimeStateCodec.pveRuntimeToJson(used.state));
    // The spawn ledger also prevents duplication if reading an older skill owner.
    expect(cast(state:restoredState).applied,isFalse);
  });
  test('legacy boss skills decode empty; malformed new field is rejected', () {
    final old=SuroyBook1EndgameRuntimeStateCodec.book1BossSkillFromJson({'pagaspasLastUsedRoundByBoss':<String,int>{}});
    expect(old.tiyanakBakhoUsedBossIds,isEmpty);
    expect(()=>SuroyBook1EndgameRuntimeStateCodec.book1BossSkillFromJson({
      'pagaspasLastUsedRoundByBoss':<String,int>{},'tiyanakBakhoUsedBossIds':7}),throwsFormatException);
    final mixed=old.useTiyanakBakho(boss.runtimeId).usePagaspas(runtimeId:'manananggal',round:4);
    expect(mixed.tiyanakBakhoUsedBossIds,{boss.runtimeId});
    expect(mixed.pagaspasLastUsedRoundByBoss,{'manananggal':4});
  });
  test('non-Tiyanak boss cannot summon and the separate lower-body mechanic remains isolated', () {
    const other=SuroyBook1BossCombatant(runtimeId:'other',boss:SuroyBook1EndgameBoss.manananggal,
      hex:1,maxHp:90,hp:90);
    final result=runtime.resolve(boss:other,state:const SuroyPveRuntimeState(book1Bosses:{'other':other}),
      party:party,skills:const SuroyBook1BossSkillState(),statuses:const SuroyPveStatusState(),
      difficulty:SuroyEncounterDifficulty.normal,accessibleHexes:accessible,reservedHexes:{},random:FixedRandom());
    expect(result.applied,isFalse);expect(result.state.enemies,isEmpty);
  });
  test('live cast spends one shared action before normal attacks; summons wait until next phase', () {
    final source=File('lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart').readAsStringSync();
    final start=source.indexOf('void _runGabaTurn()');final end=source.indexOf('// M77.36K.10.21:',start);
    final body=source.substring(start,end);
    final actors=body.indexOf('final phaseActors =');final summon=body.indexOf('SuroyBook1TiyanakBakhoRuntime().resolve(');
    expect(actors,isNonNegative);expect(summon,greaterThan(actors));
    final castBlock=body.substring(summon,body.indexOf('// M77.36D:',summon));
    expect(castBlock,contains('bossSkillForGabaTurn = bakho.skills'));
    expect(castBlock,contains('pveForGabaTurn = bakho.state'));
    expect(castBlock,contains('budget.complete(acted: true)'));
    expect(castBlock,contains('continue;'));
    expect(castBlock,isNot(contains('phaseActors.add')));
    expect(source,contains("_gabaAttackIdById[bakhoBossId] = 'tiyanak_cry'"));
    expect(source,contains('if (_bakhoConcealedSpawnIds.isNotEmpty) return;'));
    expect(source,contains('bossTiyanakAnimation.TiyanakAnimationState.cry]!.duration'));
    expect(source,contains('if (!_bakhoConcealedSpawnIds.contains(enemy.runtimeId))'));
  });
}
