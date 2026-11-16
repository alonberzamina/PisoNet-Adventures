import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/ai/baguhan_dula_ai_controller.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action_executor.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_state.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_tactical_profile.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_legal_action_enumerator.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

BattleBeingInstance unit(String beingId,String id,String owner,int zone){
  final being=prototypeBeings.firstWhere((item)=>item.id==beingId);
  final hp=combatProfileFor(beingId).maxHp;
  return BattleBeingInstance(
    instanceId:id,ownerId:owner,being:being,zoneIndex:zone,hp:hp,maxHp:hp,
  );
}

String decisionOwner(DulaMatchController match){
  if(match.hasPendingReactiveInterception){
    return match.pendingDirectAttackTargetPlayerId!;
  }
  if(match.hasPendingManualDeployedTrap){
    return match.pendingDeployedTrap!.ownerId;
  }
  return match.currentPlayerId;
}

void main(){
  for(final difficulty in DulaAiDifficulty.values){
    test('${difficulty.name} Maya vs Diego soak uses only executable actions',()async{
      final match=DulaMatchController(
        ruleset:DulaRuleset.allanDeployment,
        beingTrayQuantities:const {
          'aswang':1,'tikbalang':1,'tiyanak':1,'kapre':1,'sirena':1,
        },
        trapTrayQuantities:const {'snare_wire':1,'guardian_veil':1},
        powerTrayQuantities:const {'ipo_ipo':1},
      )
        ..round=4
        ..playerAAllanEnergy=5
        ..playerBAllanEnergy=5;
      match.activeBeings.addAll([
        unit('sirena','maya-sirena','player_a',0),
        unit('aswang','maya-aswang','player_a',1),
        unit('aswang','diego-aswang','player_b',3),
        unit('kapre','diego-kapre','player_b',4),
      ]);
      final hexes=<String,int>{
        'maya-sirena':0,'maya-aswang':6,'diego-aswang':18,'diego-kapre':24,
      };
      final controllers=<String,BaguhanDulaAiController>{
        'player_a':BaguhanDulaAiController(
          seed:9100+difficulty.index,
          profile:DulaAiTacticalProfile.maya,
          difficulty:difficulty,
        ),
        'player_b':BaguhanDulaAiController(
          seed:9200+difficulty.index,
          profile:DulaAiTacticalProfile.diego,
          difficulty:difficulty,
        ),
      };
      const enumerator=DulaLegalActionEnumerator();
      const executor=DulaAiActionExecutor();
      var commands=0;
      var lastSequence=match.turnSequence;
      var turnChanges=0;

      while(!match.matchOver && commands<160 && turnChanges<12){
        final playerId=decisionOwner(match);
        final legal=enumerator.enumerate(
          match:match,
          playerId:playerId,
          occupiedHexes:hexes.values.toSet(),
          courtHexes:List<int>.generate(30,(index)=>index),
        );
        expect(legal,isNotEmpty,reason:'No legal response for $playerId.');
        final decision=await controllers[playerId]!.decide(
          state:DulaAiStateView.fromMatch(match:match,viewerPlayerId:playerId),
          legalActions:legal,
        );
        expect(decision,isNotNull);
        expect(legal,contains(decision!.action));
        final result=executor.execute(
          match:match,
          aiPlayerId:playerId,
          expectedTurnSequence:decision.turnSequence,
          action:decision.action,
          beingHexByInstance:hexes,
        );
        expect(result.ok,isTrue,
          reason:'${difficulty.name} $playerId ${decision.action}: ${result.message}');
        expect(match.playerAAllanEnergy,inInclusiveRange(0,5));
        expect(match.playerBAllanEnergy,inInclusiveRange(0,5));
        expect(match.playerALife,inInclusiveRange(0,5));
        expect(match.playerBLife,inInclusiveRange(0,5));
        if(match.turnSequence!=lastSequence){
          turnChanges++;
          lastSequence=match.turnSequence;
        }
        commands++;
      }

      expect(commands,greaterThan(0));
      expect(match.matchOver || turnChanges>=12,isTrue,
        reason:'The match must make sustained progress without an AI stall.');
    });
  }
}
