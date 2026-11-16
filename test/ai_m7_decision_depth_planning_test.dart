import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/features/dula/ai/baguhan_dula_ai_controller.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_state.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_tactical_profile.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

BattleBeingInstance unit(String beingId,String id,String owner,int zone,{int hp=100,int maxHp=100}){
  return BattleBeingInstance(instanceId:id,ownerId:owner,being:prototypeBeings.firstWhere((being)=>being.id==beingId),zoneIndex:zone,hp:hp,maxHp:maxHp);
}

DulaMatchController matchFor(String player,List<BattleBeingInstance> beings){
  final match=DulaMatchController(ruleset:DulaRuleset.allanDeployment);
  match..round=4..currentPlayerId=player;
  match.activeBeings.addAll(beings);
  return match;
}

void main(){
  test('Bihasa remembers a move-to-attack follow-up actor',()async{
    final match=matchFor('player_b',[
      unit('aswang','lead','player_b',2),
      unit('aswang','other','player_b',2),
      unit('kapre','target','player_a',1),
    ]);
    final controller=BaguhanDulaAiController(seed:71,profile:DulaAiTacticalProfile.diego,difficulty:DulaAiDifficulty.bihasa);
    final state=DulaAiStateView.fromMatch(match:match,viewerPlayerId:'player_b');
    final first=await controller.decide(state:state,legalActions:const [
      DulaAiAction(kind:DulaAiActionKind.move,actorInstanceId:'lead',destinationZone:1,globalHex:7),
      DulaAiAction(kind:DulaAiActionKind.endTurn),
    ]);
    expect(first!.action.actorInstanceId,'lead');

    final followUp=await controller.decide(state:state,legalActions:const [
      DulaAiAction(kind:DulaAiActionKind.attackBeing,actorInstanceId:'lead',attackId:'aswang_claw',targetInstanceId:'target'),
      DulaAiAction(kind:DulaAiActionKind.attackBeing,actorInstanceId:'other',attackId:'aswang_claw',targetInstanceId:'target'),
    ]);
    expect(followUp!.action.actorInstanceId,'lead');
  });

  test('Bihasa Maya prioritizes the enemy threatening Home',()async{
    final match=matchFor('player_a',[
      unit('sirena','defender','player_a',1),
      unit('aswang','intruder','player_b',0),
      unit('aswang','distant','player_b',4),
    ]);
    final controller=BaguhanDulaAiController(seed:72,profile:DulaAiTacticalProfile.maya,difficulty:DulaAiDifficulty.bihasa);
    final decision=await controller.decide(
      state:DulaAiStateView.fromMatch(match:match,viewerPlayerId:'player_a'),
      legalActions:const [
        DulaAiAction(kind:DulaAiActionKind.attackBeing,actorInstanceId:'defender',attackId:'sirena_water_lash',targetInstanceId:'intruder'),
        DulaAiAction(kind:DulaAiActionKind.attackBeing,actorInstanceId:'defender',attackId:'sirena_water_lash',targetInstanceId:'distant'),
      ],
    );
    expect(decision!.action.targetInstanceId,'intruder');
  });

  test('Dalubhasa decision remains deterministic and legal',()async{
    final match=matchFor('player_b',[unit('aswang','lead','player_b',1)]);
    final state=DulaAiStateView.fromMatch(match:match,viewerPlayerId:'player_b');
    const legal=[
      DulaAiAction(kind:DulaAiActionKind.move,actorInstanceId:'lead',destinationZone:0,globalHex:1),
      DulaAiAction(kind:DulaAiActionKind.move,actorInstanceId:'lead',destinationZone:2,globalHex:13),
      DulaAiAction(kind:DulaAiActionKind.endTurn),
    ];
    final a=BaguhanDulaAiController(seed:99,profile:DulaAiTacticalProfile.diego,difficulty:DulaAiDifficulty.dalubhasa);
    final b=BaguhanDulaAiController(seed:99,profile:DulaAiTacticalProfile.diego,difficulty:DulaAiDifficulty.dalubhasa);
    final first=(await a.decide(state:state,legalActions:legal))!.action;
    final second=(await b.decide(state:state,legalActions:legal))!.action;
    expect(first,second);
    expect(legal,contains(first));
    expect(first.destinationZone,0);
  });
}
