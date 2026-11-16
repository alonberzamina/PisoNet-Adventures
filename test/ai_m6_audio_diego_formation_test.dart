import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/features/dula/ai/baguhan_dula_ai_controller.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_state.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_tactical_profile.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action_executor.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_legal_action_enumerator.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

BattleBeingInstance unit(String id,String instance,int zone){
  final being=prototypeBeings.firstWhere((item)=>item.id==id);
  return BattleBeingInstance(instanceId:instance,ownerId:'player_b',being:being,zoneIndex:zone,hp:100,maxHp:100);
}

DulaMatchController matchWith(List<BattleBeingInstance> beings){
  final match=DulaMatchController(ruleset:DulaRuleset.allanDeployment);
  match..round=3..currentPlayerId='player_b'..playerBActions=0;
  match.activeBeings.addAll(beings);
  return match;
}

Future<DulaAiAction> choose(DulaMatchController match,List<DulaAiAction> actions)async{
  final controller=BaguhanDulaAiController(seed:44,profile:DulaAiTacticalProfile.diego,difficulty:DulaAiDifficulty.dalubhasa);
  final decision=await controller.decide(state:DulaAiStateView.fromMatch(match:match,viewerPlayerId:'player_b'),legalActions:actions);
  return decision!.action;
}

void main(){
  test('Diego builds rusher then Tiyanak then Kapre',()async{
    final summons=['aswang','tikbalang','tiyanak','kapre'].map((id)=>DulaAiAction(kind:DulaAiActionKind.summon,beingId:id,destinationZone:4)).toList();
    expect((await choose(matchWith([]),summons)).beingId,'aswang');
    expect((await choose(matchWith([unit('aswang','rush',2)]),summons)).beingId,'tiyanak');
    expect((await choose(matchWith([unit('aswang','rush',1),unit('tiyanak','cry',4)]),summons)).beingId,'kapre');
  });

  test('Diego moves Tiyanak to rusher, cries, then moves Kapre in',()async{
    final formation=matchWith([unit('aswang','rush',0),unit('tiyanak','cry',2),unit('kapre','guard',4)]);
    final tiyanakMove=await choose(formation,[
      const DulaAiAction(kind:DulaAiActionKind.move,actorInstanceId:'cry',destinationZone:0,globalHex:1),
      const DulaAiAction(kind:DulaAiActionKind.move,actorInstanceId:'cry',destinationZone:3,globalHex:19),
    ]);
    expect(tiyanakMove.destinationZone,0);

    formation.activeBeings[1]=formation.activeBeings[1].copyWith(zoneIndex:0);
    final cry=await choose(formation,[
      const DulaAiAction(kind:DulaAiActionKind.attackZone,actorInstanceId:'cry',attackId:'tiyanak_cry',targetZone:0),
      const DulaAiAction(kind:DulaAiActionKind.endTurn),
    ]);
    expect(cry.attackId,'tiyanak_cry');

    formation.tiyanakCryZoneByPlayer['player_b']=0;
    formation.tiyanakCryTurnByPlayer['player_b']=formation.turnSequence;
    final kapreMove=await choose(formation,[
      const DulaAiAction(kind:DulaAiActionKind.move,actorInstanceId:'guard',destinationZone:0,globalHex:2),
      const DulaAiAction(kind:DulaAiActionKind.move,actorInstanceId:'guard',destinationZone:3,globalHex:20),
    ]);
    expect(kapreMove.destinationZone,0);
  });

  test('audio preferences persist and Court shares global levels',(){
    final preferences=File('lib/app/app_audio_preferences.dart').readAsStringSync();
    final court=File('lib/features/dula/presentation/siquijor_battle_audio.dart').readAsStringSync();
    final settings=File('lib/features/home/presentation/settings_screen.dart').readAsStringSync();
    expect(preferences.contains("'pisonet.audio.sfx.volume'"),isTrue);
    expect(preferences.contains("'pisonet.audio.music.volume'"),isTrue);
    expect(court.contains('AppAudioPreferences.musicVolume'),isTrue);
    expect(court.contains('AppAudioPreferences.sfxVolume'),isTrue);
    expect(settings.contains('double sfx = UiSfx.volume;'),isTrue);
  });

  test('AI executes Tiyanak Cry through the real Cry mechanic',(){
    final match=matchWith([unit('tiyanak','cry',2)]);
    final actions=const DulaLegalActionEnumerator().enumerate(
      match:match,playerId:'player_b',occupiedHexes:{14},courtHexes:List<int>.generate(30,(i)=>i),
    );
    final cry=actions.singleWhere((action)=>action.attackId=='tiyanak_cry');
    final result=const DulaAiActionExecutor().execute(
      match:match,aiPlayerId:'player_b',expectedTurnSequence:match.turnSequence,
      action:cry,beingHexByInstance:{'cry':14},
    );
    expect(result.ok,isTrue);
    expect(match.tiyanakCryZoneByPlayer['player_b'],2);
    expect(match.tiyanakCryTurnByPlayer['player_b'],match.turnSequence);
  });
}
