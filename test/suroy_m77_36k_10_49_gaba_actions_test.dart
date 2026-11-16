import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_gaba_action_budget.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_combatant.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_biringan_boss_action_policy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_pagaspas_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_normal_attack_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_phase_usage.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';

SuroyPveEnemy enemy(String id, int hex, {Set<SuroyGabaModifier> modifiers = const {}}) =>
    SuroyPveEnemy(runtimeId:id, waveId:'w', being:SuroyGabaBeingKind.aswang,
      modifiers:modifiers, hex:hex, maxHp:50, hp:50);
const engine = SuroyPveEnemyTurnEngine();
const target = SuroyPveEnemyTarget(runtimeId:'ally', hex:11, hp:1000);

void main() {
  test('five actions are shared fairly and starting priority rotates by round', () {
    final b=SuroyGabaActionBudget(['b','a'],round:1);
    final actors=<String>[];
    while(true) { final id=b.nextActor(); if(id==null) break; actors.add(id); b.complete(acted:true); }
    expect(actors,['a','b','a','b','a']);expect(b.spent,5);expect(b.remaining,0);
    expect(SuroyGabaActionBudget(['a','b'],round:2).nextActor(),'b');
    final many=SuroyGabaActionBudget(['f','e','d','c','b','a'],round:1);
    final seen=<String>[];
    while(true) {final id=many.nextActor();if(id==null)break;seen.add(id);many.complete(acted:true);}
    expect(seen,['a','b','c','d','e']);
  });
  test('blocked actors do not consume budget and a full idle cycle terminates', () {
    final b=SuroyGabaActionBudget(['blocked','ready'],round:1);
    var calls=0;
    while(true) {final id=b.nextActor();if(id==null)break;calls++;b.complete(acted:id=='ready');}
    expect(b.spent,5);expect(calls,10);
    final idle=SuroyGabaActionBudget(['a','b'],round:1);
    expect(idle.nextActor(),'a');idle.complete(acted:false);
    expect(idle.nextActor(),'b');idle.complete(acted:false);
    expect(idle.nextActor(),isNull);expect(idle.spent,0);
    expect(SuroyGabaActionBudget([],round:1).nextActor(),isNull);
  });
  test('single actor selection retains other enemies and their occupancy', () {
    final initial=SuroyPveRuntimeState(enemies:{'a':enemy('a',10),'b':enemy('b',12)});
    final one=engine.resolveAgainstTargets(state:initial, targets:[target],
      accessibleHexes:List.generate(30,(i)=>i),actingEnemyId:'a',advanceStatus:false);
    expect(one.actions.every((a)=>a.enemyId=='a'),isTrue);
    expect(one.state.enemies['b'],same(initial.enemies['b']));
    final legacy=engine.resolveAgainstTargets(state:initial,targets:[target],accessibleHexes:List.generate(30,(i)=>i));
    expect(legacy.actions.map((a)=>a.enemyId).toSet(),{'a','b'});
    final blocked=engine.resolveAgainstTargets(
      state:SuroyPveRuntimeState(enemies:{'a':enemy('a',0),'b':enemy('b',1)}),
      targets:const [SuroyPveEnemyTarget(runtimeId:'ally',hex:29,hp:100)],
      accessibleHexes:const [0,1],actingEnemyId:'a',advanceStatus:false);
    expect(blocked.state.enemies['a']!.hex,0);
    expect(blocked.actions.single.kind,SuroyPveEnemyTurnKind.none);
  });
  test('one lone enemy can attack five times; echo remains one paid action', () {
    for(final echo in [false,true]) {
      var state=SuroyPveRuntimeState(enemies:{'a':enemy('a',10,
        modifiers:echo?{SuroyGabaModifier.echo}:{})});
      final b=SuroyGabaActionBudget(['a'],round:1);var total=0;var hits=0;
      while(true) {final id=b.nextActor();if(id==null)break;
        final r=engine.resolveAgainstTargets(state:state,targets:[target],accessibleHexes:[10,11],
          actingEnemyId:id,advanceStatus:false);
        b.complete(acted:r.actions.any((a)=>a.kind!=SuroyPveEnemyTurnKind.none));
        state=r.state;total+=r.totalPlayerDamage;hits+=r.actions.length;
      }
      expect(b.spent,5);expect(total,echo?150:100);expect(hits,echo?10:5);
    }
  });
  test('attack disable survives every action attempt then expires once', () {
    final state=SuroyPveRuntimeState(enemies:{'a':enemy('a',10)});
    final status=const SuroyPveStatusState().disableAttackForTurns('a',1);
    for(var i=0;i<5;i++) {
      final r=engine.resolveAgainstTargets(state:state,targets:[target],accessibleHexes:[10,11],
        actingEnemyId:'a',advanceStatus:false,statusState:status);
      expect(r.totalPlayerDamage,0);expect(r.statusState.attackDisabled('a'),isTrue);
    }
    expect(status.afterEnemyTurn('a').attackDisabled('a'),isFalse);
  });
  test('a move and subsequent attack use updated authoritative position', () {
    var state=SuroyPveRuntimeState(enemies:{'a':enemy('a',0)});
    final actions=<SuroyPveEnemyTurnKind>[];
    final b=SuroyGabaActionBudget(['a'],round:1);
    while(true) {final id=b.nextActor();if(id==null)break;
      final r=engine.resolveAgainstTargets(state:state,
        targets:const [SuroyPveEnemyTarget(runtimeId:'ally',hex:4,hp:1000)],
        accessibleHexes:List.generate(30,(i)=>i),actingEnemyId:id,advanceStatus:false);
      actions.addAll(r.actions.map((a)=>a.kind));state=r.state;
      b.complete(acted:r.actions.any((a)=>a.kind!=SuroyPveEnemyTurnKind.none));
    }
    expect(b.spent,5);expect(actions.first,SuroyPveEnemyTurnKind.move);
    expect(actions.skip(1),contains(SuroyPveEnemyTurnKind.attack));
    expect(state.enemies['a']!.hex,isNot(4));
  });
  test('Tiyanak boss retains separate identity and attacks only once per phase', () {
    const boss=SuroyBook1BossCombatant(runtimeId:'boss',boss:SuroyBook1EndgameBoss.tiyanak,
      hex:10,maxHp:35,hp:35);
    var state=const SuroyPveRuntimeState(book1Bosses:{'boss':boss});
    final b=SuroyGabaActionBudget(['boss'],round:1);var attacks=0;
    final usage=SuroyBook1BossPhaseUsage();
    while(true) {final id=b.nextActor();if(id==null)break;
      if(usage.activationComplete(id)) {b.complete(acted:false);continue;}
      final r=engine.resolveAgainstTargets(state:state,targets:[target],accessibleHexes:[10,11],
        resolveDavaoTiyanakBoss:true,actingEnemyId:id,advanceStatus:false);
      final acted=r.actions.any((a)=>a.kind!=SuroyPveEnemyTurnKind.none);
      if(r.actions.any((a)=>a.kind==SuroyPveEnemyTurnKind.attack)) usage.recordAttack(id);
      b.complete(acted:acted);
      attacks+=r.actions.where((a)=>a.kind==SuroyPveEnemyTurnKind.attack).length;state=r.state;
      expect(state.enemies,isEmpty);expect(state.book1Bosses['boss']!.hp,35);
    }
    expect(b.spent,1);expect(attacks,1);
  });
  test('Tiyanak boss and ordinary GABA consume the same five-action allowance', () {
    const boss=SuroyBook1BossCombatant(runtimeId:'a_boss',boss:SuroyBook1EndgameBoss.tiyanak,
      hex:10,maxHp:35,hp:35);
    var state=SuroyPveRuntimeState(book1Bosses:const {'a_boss':boss},
      enemies:{'b_enemy':enemy('b_enemy',12)});
    final b=SuroyGabaActionBudget(['a_boss','b_enemy'],round:1);
    final usage=SuroyBook1BossPhaseUsage();
    final paid=<String>[];
    while(true) {final id=b.nextActor();if(id==null)break;
      if(id=='a_boss'&&usage.activationComplete(id)) {b.complete(acted:false);continue;}
      final r=engine.resolveAgainstTargets(state:state,targets:[target],
        accessibleHexes:List.generate(30,(i)=>i),resolveDavaoTiyanakBoss:true,
        actingEnemyId:id,advanceStatus:false);
      final acted=r.actions.any((a)=>a.kind!=SuroyPveEnemyTurnKind.none);
      if(id=='a_boss'&&r.actions.any((a)=>a.kind==SuroyPveEnemyTurnKind.attack)) usage.recordAttack(id);
      b.complete(acted:acted);if(acted)paid.add(id);state=r.state;
      expect(r.actions.every((a)=>a.enemyId==id),isTrue);
      expect(state.book1Bosses.keys,{'a_boss'});
      expect(state.enemies.keys,{'b_enemy'});
    }
    expect(paid,['a_boss','b_enemy','b_enemy','b_enemy','b_enemy']);
    expect(b.spent,5);
  });
  test('Manananggal Pagaspas consumes its one attack or skill for the phase', () {
    const boss=SuroyBook1BossCombatant(runtimeId:'boss',boss:SuroyBook1EndgameBoss.manananggal,
      bodyPart:SuroyBook1BossBodyPart.upper,hex:10,maxHp:90,hp:90);
    var party=const SuroyPlayerPartyState(beings:{'ally':SuroyPlayerBeing(
      runtimeId:'ally',kind:SuroyPlayerBeingKind.aswang,hex:11,maxHp:1000,hp:1000,attackDamage:20,attackRange:1)});
    var skills=const SuroyBook1BossSkillState();var pushes=0;var attacks=0;
    final b=SuroyGabaActionBudget(['boss'],round:1);
    final usage=SuroyBook1BossPhaseUsage();
    while(true) {
      final id=b.nextActor();if(id==null)break;
      if(usage.activationComplete(id)) {b.complete(acted:false);continue;}
      final d=const SuroyBook1BiringanBossActionPolicy().choose(boss:boss,skillState:skills,round:1,partyState:party);
      if(d.kind==SuroyBook1BossActionKind.pagaspas) {
        final r=const SuroyBook1BossPagaspasRuntime().resolve(boss:boss,partyState:party,skillState:skills,
          round:1,mapId:'biringan',accessibleHexes:List.generate(30,(i)=>i),hostileOccupiedHexes:{10});
        expect(r.applied,isTrue);expect(r.pushedBeingIds,{'ally'});party=r.partyState;skills=r.skillState;pushes++;usage.recordAttack(id);b.complete(acted:true);
      } else {
        final r=const SuroyBook1BossNormalAttackRuntime().resolve(decision:d,partyState:party);
        expect(r.applied,isTrue);party=r.partyState;attacks++;usage.recordAttack(id);b.complete(acted:true);
      }
    }
    expect(pushes,1);expect(attacks,0);expect(b.spent,1);
    expect(skills.pagaspasLastUsedRoundByBoss['boss'],1);
    expect(skills.isPagaspasOnCooldown('boss',2),isTrue);
    expect(skills.isPagaspasOnCooldown('boss',3),isFalse);
    expect(party.beings['ally']!.hp,1000);
    expect(party.beings['ally']!.hex,isNot(11));
  });
  test('live Court owns one budget and finalizes round only after all actions', () {
    final source=File('lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart').readAsStringSync();
    final start=source.indexOf('void _runGabaTurn()');
    final end=source.indexOf('// M77.36K.10.21: physical occupancy',start);
    final body=source.substring(start,end);
    final loop=body.indexOf('while (partyForGabaTurn.activeBeings.isNotEmpty)');
    final finish=body.indexOf('final result = SuroyPveEnemyTurnResult(');
    expect(loop,isNonNegative);expect(finish,greaterThan(loop));
    final actions=body.substring(loop,finish);
    expect(actions,contains('actingEnemyId: actingId'));
    expect(actions,contains('advanceStatus: !_isEndgameCombat'));
    expect(actions,contains('partyForGabaTurn = nextParty'));
    expect(actions,contains('pveForGabaTurn = stepResult.state'));
    expect(actions,contains('nextDuwendeSkillState.absorbDamage'));
    expect(actions,contains('boss.runtimeId != actingId'));
    expect(actions,isNot(contains('beginNextRound(')));
    expect(actions,isNot(contains('applyNewRound(')));
    expect(actions,isNot(contains('_savePlayerParty(')));
    expect(actions,isNot(contains('_saveCanonicalDavao')));
    expect(body,contains('if (!boss.isLowerBody &&'));
    expect(body,contains('phaseStatus.afterEnemyTurn(actorId)'));
    expect(body.indexOf('applyNewRound('),greaterThan(finish));
    expect(body.indexOf('beginNextRound('),greaterThan(finish));
    expect(body,isNot(contains('SuroyGabaBeingKind.manananggal')));
  });
}
