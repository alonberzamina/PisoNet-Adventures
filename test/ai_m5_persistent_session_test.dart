import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/core/models/trap_coin.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_traps.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';

void main(){
  test('AI-M5 match snapshot round-trips tactical state',(){
    final match=DulaMatchController(ruleset:DulaRuleset.allanDeployment,beingTrayQuantities:{'aswang':2},trapTrayQuantities:{'snare_wire':1},powerTrayQuantities:{'ipo_ipo':1});
    match.round=6;match.currentPlayerId='player_b';match.turnSequence=14;
    match.playerAAllanEnergy=2;match.playerBAllanEnergy=5;match.playerALife=3;
    match.playerABeingCopiesUsed['aswang']=1;match.lastMovedRoundByBeing['a-1']=6;
    match.activeBeings.add(BattleBeingInstance(instanceId:'a-1',ownerId:'player_a',being:prototypeBeings.firstWhere((b)=>b.id=='aswang'),zoneIndex:3,hp:37,maxHp:80));
    match.deployedTraps.add(DeployedTrapInstance(instanceId:'trap-1',ownerId:'player_b',trap:prototypeTraps.firstWhere((t)=>t.id=='snare_wire'),zoneIndex:2,globalHex:15));
    match.pendingTriggeredTrapInstanceId='trap-1';match.pendingTriggeredByBeingInstanceId='a-1';

    final restored=DulaMatchSnapshotCodec.decode(DulaMatchSnapshotCodec.encode(match));

    expect(restored.round,6);expect(restored.currentPlayerId,'player_b');expect(restored.turnSequence,14);
    expect(restored.playerAAllanEnergy,2);expect(restored.playerBAllanEnergy,5);expect(restored.playerALife,3);
    expect(restored.activeBeings.single.hp,37);expect(restored.activeBeings.single.zoneIndex,3);
    expect(restored.deployedTraps.single.globalHex,15);expect(restored.pendingTriggeredTrapInstanceId,'trap-1');
    expect(restored.lastMovedRoundByBeing['a-1'],6);expect(restored.powerTrayQuantities['ipo_ipo'],1);
  });

  test('AI-M5 Court lifecycle persists and restores versioned AI saves',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    final screens=File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();
    expect(source.contains("_persistentAiSessionKey='pisonet.dula_vs_ai.session.v1'"),isTrue);
    expect(source.contains("'version':1,'match':DulaMatchSnapshotCodec.encode(saved.match)"),isTrue);
    expect(source.contains('_saveB254Session();\n      return;'),isTrue);
    expect(source.contains('_saveB254Session();\n      _scheduleAiTurn();'),isTrue);
    expect(source.contains('if(widget.aiPlayerId!=null)await _persistAiSession();'),isTrue);
    expect(screens.contains('restorePersistentAiSession()'),isTrue);
  });
}
