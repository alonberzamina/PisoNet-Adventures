import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_legal_action_enumerator.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

BattleBeingInstance _unit(
  String beingId,
  String instanceId,
  String ownerId,
  int zone,
){
  final profile=combatProfileFor(beingId);
  return BattleBeingInstance(
    instanceId:instanceId,
    ownerId:ownerId,
    being:prototypeBeings.firstWhere((being)=>being.id==beingId),
    zoneIndex:zone,
    hp:profile.maxHp,
    maxHp:profile.maxHp,
  );
}

void _useTaeThrow(
  DulaMatchController match,
  BattleBeingInstance tiyanak,
  BattleBeingInstance target,
){
  match
    ..selectBattleBeing(tiyanak)
    ..selectAttack(combatProfileFor('tiyanak').attacks
        .firstWhere((attack)=>attack.id=='tiyanak_tae_throw'))
    ..selectBattleBeing(target);
  expect(match.attackSelectedTarget().ok,isTrue);
}

void main(){
  test('Maya Tae Throw blocks Diego during his upcoming turn',(){
    final match=DulaMatchController(ruleset:DulaRuleset.allanDeployment)
      ..round=3
      ..currentPlayerId='player_a';
    final tiyanak=_unit('tiyanak','tiyanak-a','player_a',1);
    final target=_unit('aswang','target-b','player_b',2);
    match.activeBeings.addAll([tiyanak,target]);

    _useTaeThrow(match,tiyanak,target);
    match.passAction();

    expect(match.currentPlayerId,'player_b');
    expect(match.round,3);
    expect(match.isAttackDisabled(target.instanceId),isTrue);
  });

  test('Diego Tae Throw carries into Maya next numbered Round',(){
    final match=DulaMatchController(ruleset:DulaRuleset.allanDeployment)
      ..round=3
      ..currentPlayerId='player_b';
    final tiyanak=_unit('tiyanak','tiyanak-b','player_b',2);
    final target=_unit('aswang','target-a','player_a',1);
    match.activeBeings.addAll([tiyanak,target]);

    _useTaeThrow(match,tiyanak,target);
    match.passAction();

    expect(match.currentPlayerId,'player_a');
    expect(match.round,4);
    expect(match.isAttackDisabled(target.instanceId),isTrue);

    final legal=const DulaLegalActionEnumerator().enumerate(
      match:match,
      playerId:'player_a',
    );
    expect(
      legal.where((action)=>
          action.actorInstanceId==target.instanceId &&
          (action.kind==DulaAiActionKind.attackBeing ||
           action.kind==DulaAiActionKind.attackZone ||
           action.kind==DulaAiActionKind.attackPlayer)),
      isEmpty,
    );

    match.passAction();
    match.passAction();
    expect(match.round,5);
    expect(match.isAttackDisabled(target.instanceId),isFalse);
  });

  test('Tae Throw profile promises the target next-turn restriction',(){
    final attack=combatProfileFor('tiyanak').attacks
        .firstWhere((item)=>item.id=='tiyanak_tae_throw');
    expect(attack.damage,0);
    expect(attack.description,contains('during its next turn'));
  });
}
