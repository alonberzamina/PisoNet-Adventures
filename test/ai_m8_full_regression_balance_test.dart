import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/ai/baguhan_dula_ai_controller.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action_executor.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_state.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_tactical_profile.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_legal_action_enumerator.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

const enumerator=DulaLegalActionEnumerator();
const executor=DulaAiActionExecutor();

Map<String,Object> publicResources(DulaMatchController match)=>{
  'round':match.round,
  'turn':match.currentPlayerId,
  'sequence':match.turnSequence,
  'aAln':match.playerAAllanEnergy,
  'bAln':match.playerBAllanEnergy,
  'aLife':match.playerALife,
  'bLife':match.playerBLife,
  'aActions':match.playerAActions,
  'bActions':match.playerBActions,
  'beings':match.activeBeings.length,
  'traps':match.deployedTraps.length,
};

void main(){
  for(final difficulty in DulaAiDifficulty.values){
    test('${difficulty.name} completes a real legal New Court turn',()async{
      final match=DulaMatchController(
        ruleset:DulaRuleset.allanDeployment,
        beingTrayQuantities:const {'aswang':1,'tiyanak':1,'kapre':1},
        trapTrayQuantities:const {'snare_wire':1},
        powerTrayQuantities:const {'ipo_ipo':1},
      )
        ..round=4
        ..currentPlayerId='player_b';
      final hexes=<String,int>{};
      final controller=BaguhanDulaAiController(
        seed:800+difficulty.index,
        profile:DulaAiTacticalProfile.diego,
        difficulty:difficulty,
      );
      var commands=0;
      while(match.currentPlayerId=='player_b' && commands<6){
        final legal=enumerator.enumerate(
          match:match,
          playerId:'player_b',
          occupiedHexes:hexes.values.toSet(),
          courtHexes:List<int>.generate(30,(index)=>index),
        );
        expect(legal,isNotEmpty);
        final before=publicResources(match);
        final decision=await controller.decide(
          state:DulaAiStateView.fromMatch(match:match,viewerPlayerId:'player_b'),
          legalActions:legal,
        );
        expect(decision,isNotNull);
        expect(legal,contains(decision!.action));
        expect(publicResources(match),before,
          reason:'Decision quality must not mutate or boost battle resources.');
        final result=executor.execute(
          match:match,
          aiPlayerId:'player_b',
          expectedTurnSequence:decision.turnSequence,
          action:decision.action,
          beingHexByInstance:hexes,
        );
        expect(result.ok,isTrue,reason:result.message);
        expect(match.playerBAllanEnergy,inInclusiveRange(0,5));
        expect(match.playerALife,5);
        expect(match.playerBLife,5);
        commands++;
      }
      expect(match.currentPlayerId,'player_a');
      expect(commands,lessThanOrEqualTo(6));
    });
  }

  test('a newly summoned AI Being remains selected for its legal follow-up move',(){
    final match=DulaMatchController(
      ruleset:DulaRuleset.allanDeployment,
      beingTrayQuantities:const {'aswang':1},
    )
      ..round=4
      ..currentPlayerId='player_b'
      ..playerBAllanEnergy=5;
    final hexes=<String,int>{};
    final summon=enumerator.enumerate(
      match:match,playerId:'player_b',courtHexes:List<int>.generate(30,(i)=>i),
    ).firstWhere((action)=>action.kind==DulaAiActionKind.summon);
    final summoned=executor.execute(
      match:match,aiPlayerId:'player_b',expectedTurnSequence:match.turnSequence,
      action:summon,beingHexByInstance:hexes,
    );
    expect(summoned.ok,isTrue,reason:summoned.message);
    expect(match.selectedBeingInstanceId,summoned.spawnedInstanceId);

    final move=enumerator.enumerate(
      match:match,playerId:'player_b',occupiedHexes:hexes.values.toSet(),
      courtHexes:List<int>.generate(30,(i)=>i),
    ).firstWhere((action)=>action.kind==DulaAiActionKind.move);
    final moved=executor.execute(
      match:match,aiPlayerId:'player_b',expectedTurnSequence:match.turnSequence,
      action:move,beingHexByInstance:hexes,
    );
    expect(moved.ok,isTrue,reason:moved.message);
    expect(moved.movedInstanceId,summoned.spawnedInstanceId);
  });

  for(final difficulty in DulaAiDifficulty.values){
    test('${difficulty.name} fixed seed repeats its complete decision sequence',()async{
      final match=DulaMatchController(ruleset:DulaRuleset.allanDeployment)
        ..round=4
        ..currentPlayerId='player_b';
      final state=DulaAiStateView.fromMatch(match:match,viewerPlayerId:'player_b');
      const legal=[
        DulaAiAction(kind:DulaAiActionKind.summon,beingId:'aswang',destinationZone:4,globalHex:24),
        DulaAiAction(kind:DulaAiActionKind.summon,beingId:'tiyanak',destinationZone:4,globalHex:25),
        DulaAiAction(kind:DulaAiActionKind.deployTrap,trapId:'snare_wire',globalHex:26),
        DulaAiAction(kind:DulaAiActionKind.endTurn),
      ];
      final first=BaguhanDulaAiController(
        seed:944,profile:DulaAiTacticalProfile.diego,difficulty:difficulty,
      );
      final second=BaguhanDulaAiController(
        seed:944,profile:DulaAiTacticalProfile.diego,difficulty:difficulty,
      );
      final firstKeys=<String>[];
      final secondKeys=<String>[];
      for(var index=0;index<8;index++){
        firstKeys.add((await first.decide(state:state,legalActions:legal))!.action.stableKey);
        secondKeys.add((await second.decide(state:state,legalActions:legal))!.action.stableKey);
      }
      expect(firstKeys,secondKeys);
      expect(firstKeys.every((key)=>legal.any((action)=>action.stableKey==key)),isTrue);
    });
  }

  test('stale and post-victory commands cannot mutate the match',(){
    final staleMatch=DulaMatchController(ruleset:DulaRuleset.allanDeployment)
      ..round=4
      ..currentPlayerId='player_b';
    final staleBefore=publicResources(staleMatch);
    final stale=executor.execute(
      match:staleMatch,
      aiPlayerId:'player_b',
      expectedTurnSequence:staleMatch.turnSequence-1,
      action:const DulaAiAction(kind:DulaAiActionKind.endTurn),
      beingHexByInstance:<String,int>{},
    );
    expect(stale.ok,isFalse);
    expect(stale.stale,isTrue);
    expect(publicResources(staleMatch),staleBefore);

    staleMatch.matchOver=true;
    final victoryBefore=publicResources(staleMatch);
    final afterVictory=executor.execute(
      match:staleMatch,
      aiPlayerId:'player_b',
      expectedTurnSequence:staleMatch.turnSequence,
      action:const DulaAiAction(kind:DulaAiActionKind.endTurn),
      beingHexByInstance:<String,int>{},
    );
    expect(afterVictory.ok,isFalse);
    expect(afterVictory.stale,isTrue);
    expect(publicResources(staleMatch),victoryBefore);
  });
}
