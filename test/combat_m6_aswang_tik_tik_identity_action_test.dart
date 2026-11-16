import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/core/models/being_attack.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

void main() {
  test('COMBAT-M6 exposes Tik-tik while preserving the stable attack contract', () {
    final tikTik = combatProfileFor('aswang').attacks
        .firstWhere((attack) => attack.id == 'aswang_pounce');

    expect(tikTik.name, 'Tik-tik');
    expect(tikTik.range, AttackRange.range1);
    expect(tikTik.area, AreaPattern.single);
    expect(tikTik.damage, 27);
    expect(tikTik.playerReach, isTrue);
    expect(tikTik.description, contains("spends Aswang's ATTACK"));
    expect(tikTik.description, contains('leaves MOVE available'));
  });

  test('Tik-tik spends ATTACK once but leaves Aswang MOVE available', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    )..round = 2;
    final aswang = prototypeBeings.firstWhere((being) => being.id == 'aswang');
    final duwende = prototypeBeings.firstWhere((being) => being.id == 'duwende');
    final aswangProfile = combatProfileFor('aswang');
    final duwendeProfile = combatProfileFor('duwende');
    final attacker = BattleBeingInstance(
      instanceId: 'maya-aswang',
      ownerId: 'player_a',
      being: aswang,
      zoneIndex: 1,
      hp: aswangProfile.maxHp,
      maxHp: aswangProfile.maxHp,
    );
    final target = BattleBeingInstance(
      instanceId: 'diego-duwende',
      ownerId: 'player_b',
      being: duwende,
      zoneIndex: 2,
      hp: duwendeProfile.maxHp,
      maxHp: duwendeProfile.maxHp,
    );
    match.activeBeings.addAll(<BattleBeingInstance>[attacker, target]);
    match.selectBattleBeing(attacker);
    final tikTik = aswangProfile.attacks
        .firstWhere((attack) => attack.id == 'aswang_pounce');
    match.selectAttack(tikTik);
    match.selectBattleBeing(target);

    expect(match.attackSelectedTarget().ok, isTrue);
    expect(match.hasAttackedThisRound(attacker.instanceId), isTrue);
    expect(match.hasMovedThisRound(attacker.instanceId), isFalse);

    match.currentPlayerId = 'player_a';
    final refreshed = match.activeBeings
        .firstWhere((being) => being.instanceId == attacker.instanceId);
    match.selectBattleBeing(refreshed);
    expect(match.moveBack().ok, isTrue);
    expect(match.hasMovedThisRound(attacker.instanceId), isTrue);
  });

  test('Tik-tik cannot be repeated by the same Aswang in one round', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
    )..round = 2;
    final aswang = prototypeBeings.firstWhere((being) => being.id == 'aswang');
    final duwende = prototypeBeings.firstWhere((being) => being.id == 'duwende');
    final profile = combatProfileFor('aswang');
    final attacker = BattleBeingInstance(
      instanceId: 'maya-aswang',
      ownerId: 'player_a',
      being: aswang,
      zoneIndex: 1,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );
    final target = BattleBeingInstance(
      instanceId: 'diego-duwende',
      ownerId: 'player_b',
      being: duwende,
      zoneIndex: 2,
      hp: 105,
      maxHp: 105,
    );
    match.activeBeings.addAll(<BattleBeingInstance>[attacker, target]);
    final tikTik = profile.attacks
        .firstWhere((attack) => attack.id == 'aswang_pounce');

    match.selectBattleBeing(attacker);
    match.selectAttack(tikTik);
    match.selectBattleBeing(target);
    expect(match.attackSelectedTarget().ok, isTrue);

    match.currentPlayerId = 'player_a';
    match.selectBattleBeing(attacker);
    match.selectAttack(tikTik);
    match.selectBattleBeing(target);
    final repeated = match.attackSelectedTarget();
    expect(repeated.ok, isFalse);
    expect(repeated.message, contains('already attacked'));
  });
}
