import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_engine.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('Tutorial M3.5 starts Aswang out of melee range and teaches movement',(){
    expect(source,contains('_beingHexByInstance[instanceId]=21'));
    expect(source,contains('match.setBeingExactHex(instanceId,21)'));
    expect(source,contains('_tutorialFinisherMoved=false'));
    expect(source,contains('int? get _tutorialFinisherMoveHex'));
    expect(source,contains("targetPlayerId:'player_b'"));
    expect(source,contains("combatProfileFor('aswang').basicAttack"));
    expect(source,contains('globalHex!=_tutorialFinisherMoveHex'));
    expect(source,contains('MOVE ASWANG CLOSER TO DIEGO FIRST'));
  });

  test('Tutorial M3.7 authoritative Aswang can move from hex 21 to Diego edge',(){
    final aswang=prototypeBeings.firstWhere((being)=>being.id=='aswang');
    final profile=combatProfileFor('aswang');
    final match=DulaMatchController(
      engine:DulaEngine(),
      ruleset:DulaRuleset.allanDeployment,
      courtDefinition:BibayCourtManifest.byId('siquijor_hex_15'),
      beingTrayQuantities:const {'aswang':1},
    )
      ..round=2
      ..currentPlayerId='player_a';
    const instanceId='tutorial_finisher_aswang';
    match.activeBeings.add(BattleBeingInstance(
      instanceId:instanceId,
      ownerId:'player_a',
      being:aswang,
      zoneIndex:3,
      hp:profile.maxHp,
      maxHp:profile.maxHp,
    ));
    match.setBeingExactHex(instanceId,21);
    final legal=HexEngagementRules.legalMovementHexes(
      beingId:'aswang',
      origin:21,
      baseMove:profile.move,
      newlySummoned:false,
      occupiedHexes:const <int>{},
      enemyHexes:const <int>{},
    );
    final destination=legal.firstWhere((hex)=>
      HexEngagementRules.canDirectlyAttackPlayer(
        attackerHex:hex,
        targetPlayerId:'player_b',
        attack:profile.basicAttack,
      ),
    );
    match.selectBattleBeing(match.activeBeings.single);
    final result=match.moveSelectedToExactHexZone(
      destinationZone:destination~/6,
      steps:HexEngagementRules.distance(21,destination),
      destinationHex:destination,
    );
    expect(result.ok,isTrue);
    expect(match.exactHexByBeingInstance[instanceId],destination);
    expect(HexEngagementRules.canDirectlyAttackPlayer(
      attackerHex:destination,
      targetPlayerId:'player_b',
      attack:profile.basicAttack,
    ),isTrue);
  });

  test('Tutorial M3.5 enforces one legal staging hex then melee Kalmot',(){
    expect(source,contains('HexEngagementRules.canDirectlyAttackPlayer'));
    expect(source,contains("attack.id!='aswang_claw'"));
    expect(source,contains('CHOOSE KALMOT — THIS LESSON TEACHES MELEE RANGE'));
    expect(source,contains('SELECT HEX: glowing edge destination'));
    expect(source,contains('TAP: KALMOT · MELEE'));
    expect(source,contains('TAP: DIEGO'));
  });

  test('Tutorial M3.5 moves Alitaptap through move and attack controls',(){
    expect(source,contains('(_tutorialStep==3 || (_tutorialStep>=6 && !_tutorialFinisherMoved))'));
    expect(source,contains('(_tutorialStep==4 || (_tutorialStep>=6 && _tutorialFinisherMoved))'));
    expect(source,contains('(_tutorialStep<6 || _tutorialFinisherMoved)'));
  });
}
