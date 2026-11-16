import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/features/dula/ai/baguhan_dula_ai_controller.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_state.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_tactical_profile.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

BattleBeingInstance unit(String beingId,String id,String owner,int zone){
  final being=prototypeBeings.firstWhere((item)=>item.id==beingId);
  return BattleBeingInstance(instanceId:id,ownerId:owner,being:being,zoneIndex:zone,hp:100,maxHp:100);
}

BaguhanDulaAiController diego()=>BaguhanDulaAiController(
  seed:801,profile:DulaAiTacticalProfile.diego,difficulty:DulaAiDifficulty.bihasa,
);

void main(){
  test('Bihasa attacks before moving when direct damage is already legal',()async{
    final match=DulaMatchController(ruleset:DulaRuleset.allanDeployment)
      ..round=4..currentPlayerId='player_b';
    match.activeBeings.add(unit('aswang','lead','player_b',1));
    final decision=await diego().decide(
      state:DulaAiStateView.fromMatch(match:match,viewerPlayerId:'player_b'),
      legalActions:const [
        DulaAiAction(kind:DulaAiActionKind.attackPlayer,actorInstanceId:'lead',attackId:'aswang_pounce',targetPlayerId:'player_a'),
        DulaAiAction(kind:DulaAiActionKind.move,actorInstanceId:'lead',destinationZone:0,globalHex:1),
      ],
    );
    expect(decision!.action.kind,DulaAiActionKind.attackPlayer);
  });

  test('Bihasa moves first when movement creates pressure and no attack exists',()async{
    final match=DulaMatchController(ruleset:DulaRuleset.allanDeployment)
      ..round=4..currentPlayerId='player_b';
    match.activeBeings.add(unit('aswang','lead','player_b',2));
    final decision=await diego().decide(
      state:DulaAiStateView.fromMatch(match:match,viewerPlayerId:'player_b'),
      legalActions:const [
        DulaAiAction(kind:DulaAiActionKind.move,actorInstanceId:'lead',destinationZone:1,globalHex:7),
        DulaAiAction(kind:DulaAiActionKind.endTurn),
      ],
    );
    expect(decision!.action.kind,DulaAiActionKind.move);
  });

  test('Bihasa conserves ALN for Diego formation instead of weak summon',()async{
    final match=DulaMatchController(
      ruleset:DulaRuleset.allanDeployment,
      beingTrayQuantities:{'aswang':1,'tiyanak':1,'duwende':1},
    )..round=4..currentPlayerId='player_b'..playerBAllanEnergy=1;
    match.playerBBeingCopiesUsed['aswang']=1;
    match.activeBeings.add(unit('aswang','lead','player_b',2));
    final decision=await diego().decide(
      state:DulaAiStateView.fromMatch(match:match,viewerPlayerId:'player_b'),
      legalActions:const [
        DulaAiAction(kind:DulaAiActionKind.summon,beingId:'duwende',destinationZone:4,globalHex:25),
        DulaAiAction(kind:DulaAiActionKind.endTurn),
      ],
    );
    expect(decision!.action.kind,DulaAiActionKind.endTurn);
  });

  test('Bihasa uses legal Ipo-ipo in critical unguarded Home emergency',()async{
    final match=DulaMatchController(
      ruleset:DulaRuleset.allanDeployment,powerTrayQuantities:{'ipo_ipo':1},
    )..round=5..currentPlayerId='player_b'..playerBAllanEnergy=4..playerBLife=2;
    match.activeBeings.addAll([
      unit('aswang','enemy-1','player_a',4),
      unit('tikbalang','enemy-2','player_a',4),
    ]);
    final decision=await diego().decide(
      state:DulaAiStateView.fromMatch(match:match,viewerPlayerId:'player_b'),
      legalActions:const [
        DulaAiAction(kind:DulaAiActionKind.activatePower,powerId:'ipo_ipo'),
        DulaAiAction(kind:DulaAiActionKind.endTurn),
      ],
    );
    expect(decision!.action.kind,DulaAiActionKind.activatePower);
  });

  test('Dula vs AI Court integrates difficulty into the AI player HUD',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains("ValueKey('dula-ai-difficulty-badge')"),isFalse);
    expect(source.contains('aiPlayerId:widget.aiPlayerId'),isTrue);
    expect(source.contains("'AI · \${aiDifficulty!.name.toUpperCase()}'"),isTrue);
  });
}
