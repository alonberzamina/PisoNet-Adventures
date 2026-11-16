import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/data/prototype_powers.dart';
import 'package:pisonet_adventures/data/prototype_traps.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

void main(){
  test('B2.90 Ipo-ipo is a four-ALLAN Power Coin',(){
    final ipo=prototypePowers.singleWhere((power)=>power.id=='ipo_ipo');
    expect(ipo.allanCost,4);
  });

  test('B2.90 Ipo-ipo returns both sides Home, disables Traps, and spends one Action',(){
    final match=DulaMatchController(
      ruleset:DulaRuleset.allanDeployment,
      powerTrayQuantities:const {'ipo_ipo':1},
    )
      ..round=2
      ..playerAAllanEnergy=5;
    final definition=prototypeBeings.firstWhere((being)=>being.id=='duwende');
    final hp=combatProfileFor('duwende').maxHp;
    match.activeBeings.addAll([
      BattleBeingInstance(instanceId:'maya',ownerId:'player_a',being:definition,zoneIndex:3,hp:hp,maxHp:hp),
      BattleBeingInstance(instanceId:'diego',ownerId:'player_b',being:definition,zoneIndex:1,hp:hp,maxHp:hp),
    ]);
    final snare=prototypeTraps.firstWhere((trap)=>trap.id=='snare_wire');
    expect(match.deployTrap(playerId:'player_a',trap:snare,zoneIndex:1,globalHex:7).ok,isTrue);
    final trapId=match.deployedTraps.single.instanceId;

    final result=match.activateIpoIpo();

    expect(result.ok,isTrue);
    expect(match.activeBeings.firstWhere((being)=>being.ownerId=='player_a').zoneIndex,0);
    expect(match.activeBeings.firstWhere((being)=>being.ownerId=='player_b').zoneIndex,4);
    expect(match.isTrapDisabled(trapId),isTrue);
    expect(match.playerAAllanEnergy,1);
    expect(match.playerAActions,1);
    expect(match.powerCopiesRemaining('player_a','ipo_ipo'),0);
  });

  test('B2.90 Court includes unified ring sizing, outside dismiss, transition routing, and whirlwind overlay',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source,contains('width:60,height:60'));
    expect(source,contains('size:22'));
    expect(source,contains('if(_coinActionRingOpen)_closeCoinActionRing();'));
    expect(source,contains('if(_beingActionRingInstanceId!=null)_closeBeingActionRing();'));
    expect(source,contains('class _IpoIpoOverlay'));
    expect(source,contains("child:const Text('IPO-IPO'"));
    expect('_runTurnTransition(previousPlayer,previousRound);'.allMatches(source).length,greaterThanOrEqualTo(8));
  });
}
