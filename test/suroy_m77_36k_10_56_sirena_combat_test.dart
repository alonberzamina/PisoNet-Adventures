import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_contract.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_combatant.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_boss_pattern.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_boss_combat.dart';

SuroyBook1BossCombatant boss({int hp=170, int hex=0,
  SuroyBook1EndgameBoss kind=SuroyBook1EndgameBoss.sirena}) =>
  SuroyBook1BossCombatant(runtimeId:'boss',boss:kind,hex:hex,maxHp:170,hp:hp);
SuroyPlayerPartyState party(int hex, {int hp=100, int? lower}) =>
  SuroyPlayerPartyState(nextOrdinal:9,beings:{'ally':SuroyPlayerBeing(
    runtimeId:'ally',kind:lower==null ? SuroyPlayerBeingKind.aswang : SuroyPlayerBeingKind.manananggal,
    hex:hex,secondaryHex:lower,maxHp:100,hp:hp,attackDamage:20,attackRange:1)});
SuroySirenaBossPattern start() => SuroySirenaBossPattern.start(SuroyEncounterDifficulty.normal);
SuroySirenaBossStep step(SuroySirenaBossPattern state, SuroyPlayerPartyState p,
    {SuroyBook1BossCombatant? actor, int turns=7, int round=8,
    SuroyDuwendeSkillState shields=const SuroyDuwendeSkillState(),
    SuroyPveStatusState statuses=const SuroyPveStatusState(),
    Set<int>? legal, Set<int> water=const {}, Set<int> blockers=const {},
    Set<String> targetable=const {'ally'}}) => const SuroySirenaBossCombat().resolve(
      boss:actor??boss(),pattern:state,party:p,shields:shields,statuses:statuses,
      accessibleHexes:legal??{for(var i=0;i<30;i++) i},waterHexes:water,
      otherOccupiedHexes:blockers,targetableBeingIds:targetable,round:round,
      completedPlayerTurns:turns,difficulty:state.difficulty);
void main() {
  test('doubled boss damage applies on all difficulties; playable Sirena is unchanged', () {
    expect(SuroySirenaBossProfile.maxHp,170);
    for(final d in SuroyEncounterDifficulty.values) {
      final b=SuroySirenaBossProfile.difficulties.forDifficulty(d);
      expect(b.surgeDamage,50); expect(b.normalAreaSize,3);
      expect(b.enragedAreaSize,1); expect(b.recoveryRounds,2);
      expect(b.majorSkillCooldownRounds,3);
      final p = party(SuroyHexRules.adjacentHexes(0).first);
      final song = step(SuroySirenaBossPattern.start(d), p);
      final surge = step(song.pattern, p, turns: 8);
      expect(surge.damage['ally'], 50);
      final hunt = step(surge.pattern, p, turns: 8, round: 9);
      expect(hunt.damage['ally'], 56);
    }
    expect(SuroySirenaBossProfile.buntotHampasDamage, 56);
    expect(SuroySirenaSkillContract.buntotHampasDamage, 28);
  });
  test('Song one action; Surge waits then applies shield and shared damage', () {
    final p=party(1); final song=step(start(),p);
    expect(song.action,SuroySirenaBossAction.song);expect(song.actionCost,1);
    expect(song.pattern.areas.single,contains(1));expect(identical(song.party,p),isTrue);
    expect(step(song.pattern,p).actionCost,0);
    final restored=SuroySirenaBossPattern.fromJson(song.pattern.toJson());
    final surge=step(restored,p,turns:8,shields:const SuroyDuwendeSkillState(
      tabiTabiShieldByBeingId:{'ally':10}));
    expect(surge.action,SuroySirenaBossAction.surge);expect(surge.actionCost,1);
    expect(surge.party.beings['ally']!.hp,60);expect(surge.damage['ally'],40);
    expect(surge.shields.shieldFor('ally'),0);expect(surge.party.nextOrdinal,9);
    expect(surge.pattern.stage,SuroySirenaBossStage.hunt);
  });
  test('escaping marked hexes avoids Surge without retarget or free cast', () {
    final song=step(start(),party(1));final marks=song.pattern.areas.expand((a)=>a).toSet();
    final safe=List.generate(30,(i)=>i).firstWhere((i)=>!marks.contains(i));
    final p=party(safe);final surge=step(song.pattern,p,turns:8);
    expect(surge.actionCost,1);expect(surge.damage,isEmpty);expect(identical(surge.party,p),isTrue);
  });
  test('half HP threshold and lower-body shared HP takes one Surge', () {
    final normal=step(start(),party(1),actor:boss(hp:85));
    expect(normal.pattern.areas.length,1);
    final song=step(start(),party(1,lower:2),actor:boss(hp:84));
    expect(song.pattern.areas,hasLength(2));
    expect(song.pattern.areas.every((a)=>a.length==1),isTrue);
    final surge=step(song.pattern,party(1,lower:2),actor:boss(hp:84),turns:8);
    expect(surge.party.beings['ally']!.hp,50);expect(surge.damage.length,1);
  });
  test('defeat uses existing party status; no revival or ordinal reset', () {
    final p=party(1,hp:10);final song=step(start(),p);
    final surge=step(song.pattern,p,turns:8);
    expect(surge.damage['ally'],10);
    expect(surge.party.beings['ally']!.status,SuroyPlayerBeingStatus.defeated);
    expect(surge.party.nextOrdinal,9);
  });
  test('Hunt uses doubled boss Buntot damage and recovery retains normal attacks', () {
    final adjacent=SuroyHexRules.adjacentHexes(0).first;
    final p=party(adjacent);final song=step(start(),p);
    final surge=step(song.pattern,p,turns:8);
    final hunt=step(surge.pattern,p,turns:8,round:9);
    expect(hunt.action,SuroySirenaBossAction.buntotHampas);
    expect(hunt.damage['ally'],56);expect(hunt.pattern.readyRound,11);
    expect(hunt.pattern.stage,SuroySirenaBossStage.recovery);
    final recovery=step(hunt.pattern,p,turns:8,round:9);
    expect(recovery.action,SuroySirenaBossAction.buntotHampas);
    expect(recovery.damage['ally'],56);
    expect(recovery.pattern.readyRound,11);
  });
  test('Water Travel follows existing connected water and physical blockers', () {
    final p=party(29);final song=step(start(),p);
    final hunt=step(song.pattern,p,turns:8).pattern;
    final all={for(var i=0;i<30;i++) i};
    final move=step(hunt,p,turns:8,water:all);
    expect(move.action,SuroySirenaBossAction.waterTravel);
    expect(move.travelPath.length,lessThanOrEqualTo(4));
    expect(move.travelPath, isNot(contains(29)));
    final blocked=step(hunt,p,turns:8,water:all,blockers:all.difference({0}));
    expect(blocked.actionCost,0);expect(blocked.boss.hex,0);
    expect(step(hunt,p,turns:8).actionCost,0);
  });
  test('wrong boss, no capacity and attack disabled do not consume action', () {
    final p=party(1);
    expect(step(start(),p,actor:boss(kind:SuroyBook1EndgameBoss.tiyanak)).actionCost,0);
    expect(step(start(),p,actor:boss(hp:0)).actionCost,0);
    expect(step(start(),p,legal:{0,1}).actionCost,0);
    expect(step(start(),p,statuses:const SuroyPveStatusState().disableAttackForTurns('boss',1)).actionCost,0);
    final song=step(start(),p);
    expect(step(song.pattern,p,turns:8,statuses:const SuroyPveStatusState().disableAttackForTurns('boss',1)).actionCost,0);
    expect(step(start(),p,targetable:{}).actionCost,0);
  });
}
