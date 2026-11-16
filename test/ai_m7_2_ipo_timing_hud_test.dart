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
  return BattleBeingInstance(
    instanceId:id,ownerId:owner,being:being,zoneIndex:zone,hp:100,maxHp:100,
  );
}

BaguhanDulaAiController diego()=>BaguhanDulaAiController(
  seed:972,profile:DulaAiTacticalProfile.diego,difficulty:DulaAiDifficulty.bihasa,
);

DulaMatchController emergency({required int hearts,required int actionsUsed}){
  final match=DulaMatchController(
    ruleset:DulaRuleset.allanDeployment,
    powerTrayQuantities:{'ipo_ipo':1},
  )
    ..round=5
    ..currentPlayerId='player_b'
    ..playerBAllanEnergy=4
    ..playerBLife=hearts
    ..playerBActions=actionsUsed;
  match.activeBeings.addAll([
    unit('aswang','diego-lead','player_b',3),
    unit('aswang','enemy-1','player_a',4),
    unit('tikbalang','enemy-2','player_a',4),
  ]);
  return match;
}

const preparation=DulaAiAction(
  kind:DulaAiActionKind.attackBeing,
  actorInstanceId:'diego-lead',
  targetInstanceId:'enemy-1',
  attackId:'aswang_pounce',
);
const ipo=DulaAiAction(
  kind:DulaAiActionKind.activatePower,
  powerId:'ipo_ipo',
);

void main(){
  test('Bihasa delays Ipo-ipo at two Hearts while safe preparation remains',()async{
    final match=emergency(hearts:2,actionsUsed:0);
    final decision=await diego().decide(
      state:DulaAiStateView.fromMatch(match:match,viewerPlayerId:'player_b'),
      legalActions:const [preparation,ipo,DulaAiAction(kind:DulaAiActionKind.endTurn)],
    );
    expect(decision!.action,preparation);
  });

  test('Bihasa uses Ipo-ipo as the final action of a two-Heart emergency',()async{
    final match=emergency(hearts:2,actionsUsed:2);
    final decision=await diego().decide(
      state:DulaAiStateView.fromMatch(match:match,viewerPlayerId:'player_b'),
      legalActions:const [preparation,ipo,DulaAiAction(kind:DulaAiActionKind.endTurn)],
    );
    expect(decision!.action,ipo);
  });

  test('Bihasa uses Ipo-ipo immediately at one Heart',()async{
    final match=emergency(hearts:1,actionsUsed:0);
    final decision=await diego().decide(
      state:DulaAiStateView.fromMatch(match:match,viewerPlayerId:'player_b'),
      legalActions:const [preparation,ipo,DulaAiAction(kind:DulaAiActionKind.endTurn)],
    );
    expect(decision!.action,ipo);
  });

  test('Ipo-ipo presentation is dramatic and difficulty stays inside AI HUD',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source.contains('LAST RESORT — IPO-IPO!'),isTrue);
    expect(source.contains('Duration(milliseconds:1400)'),isTrue);
    expect(source.contains('Duration(milliseconds:750)'),isTrue);
    expect(source.contains("ValueKey('dula-ai-difficulty-badge')"),isFalse);
    expect(source.contains('child:id==aiPlayerId'),isTrue);
    expect(source.contains("ValueKey('dula-ai-player-hud-row')"),isTrue);
  });
}
