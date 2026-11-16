import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';

void main() {
  BattleBeingInstance being({
    required String id,
    required String owner,
    required String beingId,
    required int zone,
    required int hp,
  }) {
    final definition = prototypeBeings.firstWhere((item) => item.id == beingId);
    final profile = combatProfileFor(beingId);
    return BattleBeingInstance(
      instanceId: id,
      ownerId: owner,
      being: definition,
      zoneIndex: zone,
      hp: hp,
      maxHp: profile.maxHp,
    );
  }

  test('successful Tik-tik hit restores exactly 8 HP and preserves MOVE', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment)
      ..round = 2;
    final attacker = being(
      id: 'maya-aswang',
      owner: 'player_a',
      beingId: 'aswang',
      zone: 1,
      hp: 80,
    );
    final target = being(
      id: 'diego-duwende',
      owner: 'player_b',
      beingId: 'duwende',
      zone: 2,
      hp: 105,
    );
    final tikTik = combatProfileFor('aswang').attacks
        .firstWhere((attack) => attack.id == 'aswang_pounce');
    match.activeBeings.addAll(<BattleBeingInstance>[attacker, target]);
    match.selectBattleBeing(attacker);
    match.selectAttack(tikTik);
    match.selectBattleBeing(target);

    final result = match.attackSelectedTarget();

    expect(result.ok, isTrue);
    expect(result.message, contains('restored 8 HP'));
    expect(
      match.activeBeings
          .firstWhere((item) => item.instanceId == attacker.instanceId)
          .hp,
      88,
    );
    expect(match.hasAttackedThisRound(attacker.instanceId), isTrue);
    expect(match.hasMovedThisRound(attacker.instanceId), isFalse);
  });

  test('Tik-tik healing is capped at Aswang maximum HP', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment)
      ..round = 2;
    final attacker = being(
      id: 'maya-aswang',
      owner: 'player_a',
      beingId: 'aswang',
      zone: 1,
      hp: 122,
    );
    final target = being(
      id: 'diego-duwende',
      owner: 'player_b',
      beingId: 'duwende',
      zone: 2,
      hp: 105,
    );
    final tikTik = combatProfileFor('aswang').attacks
        .firstWhere((attack) => attack.id == 'aswang_pounce');
    match.activeBeings.addAll(<BattleBeingInstance>[attacker, target]);
    match.selectBattleBeing(attacker);
    match.selectAttack(tikTik);
    match.selectBattleBeing(target);

    final result = match.attackSelectedTarget();

    expect(result.ok, isTrue);
    expect(result.message, contains('restored 3 HP'));
    expect(
      match.activeBeings
          .firstWhere((item) => item.instanceId == attacker.instanceId)
          .hp,
      125,
    );
  });

  test('illegal Tik-tik attempt causes no healing', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment)
      ..round = 2;
    final attacker = being(
      id: 'maya-aswang',
      owner: 'player_a',
      beingId: 'aswang',
      zone: 0,
      hp: 80,
    );
    final target = being(
      id: 'diego-duwende',
      owner: 'player_b',
      beingId: 'duwende',
      zone: 4,
      hp: 105,
    );
    final tikTik = combatProfileFor('aswang').attacks
        .firstWhere((attack) => attack.id == 'aswang_pounce');
    match.activeBeings.addAll(<BattleBeingInstance>[attacker, target]);
    match.selectBattleBeing(attacker);
    match.selectAttack(tikTik);
    match.selectBattleBeing(target);

    expect(match.attackSelectedTarget().ok, isFalse);
    expect(
      match.activeBeings
          .firstWhere((item) => item.instanceId == attacker.instanceId)
          .hp,
      80,
    );
  });

  test('healed Tik-tik HP survives authoritative snapshot synchronization', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment)
      ..round = 2;
    final attacker = being(
      id: 'maya-aswang',
      owner: 'player_a',
      beingId: 'aswang',
      zone: 1,
      hp: 70,
    );
    final target = being(
      id: 'diego-duwende',
      owner: 'player_b',
      beingId: 'duwende',
      zone: 2,
      hp: 105,
    );
    final tikTik = combatProfileFor('aswang').attacks
        .firstWhere((attack) => attack.id == 'aswang_pounce');
    match.activeBeings.addAll(<BattleBeingInstance>[attacker, target]);
    match.selectBattleBeing(attacker);
    match.selectAttack(tikTik);
    match.selectBattleBeing(target);
    expect(match.attackSelectedTarget().ok, isTrue);

    final restored = DulaMatchSnapshotCodec.decode(
      DulaMatchSnapshotCodec.encode(match),
    );

    expect(
      restored.activeBeings
          .firstWhere((item) => item.instanceId == attacker.instanceId)
          .hp,
      78,
    );
  });

  test('successful Tik-tik against a Player restores 8 HP', () {
    final match = DulaMatchController();
    final attacker = being(
      id: 'maya-aswang',
      owner: 'player_a',
      beingId: 'aswang',
      zone: 3,
      hp: 80,
    );
    final tikTik = combatProfileFor('aswang').attacks
        .firstWhere((attack) => attack.id == 'aswang_pounce');
    match.activeBeings.add(attacker);
    match.selectBattleBeing(attacker);
    match.selectAttack(tikTik);
    match.selectTargetPlayer('player_b');

    expect(match.attackSelectedPlayer().ok, isTrue);
    expect(match.hasPendingReactiveInterception, isTrue);
    final result = match.declineReactiveTrapWindow();

    expect(result.ok, isTrue);
    expect(result.message, contains('restored 8 HP'));
    expect(match.activeBeings.single.hp, 88);
  });

  test('intercepted Tik-tik against a Player gives no healing', () {
    final match = DulaMatchController();
    final attacker = being(
      id: 'maya-aswang',
      owner: 'player_a',
      beingId: 'aswang',
      zone: 3,
      hp: 80,
    );
    final tikTik = combatProfileFor('aswang').attacks
        .firstWhere((attack) => attack.id == 'aswang_pounce');
    match.activeBeings.add(attacker);
    match.selectBattleBeing(attacker);
    match.selectAttack(tikTik);
    match.selectTargetPlayer('player_b');

    expect(match.attackSelectedPlayer().ok, isTrue);
    expect(match.activateReactiveTrap('guardian_veil').ok, isTrue);
    expect(match.activeBeings.single.hp, 80);
  });

  test('Tik-tik profile explains its successful-hit healing contract', () {
    final tikTik = combatProfileFor('aswang').attacks
        .firstWhere((attack) => attack.id == 'aswang_pounce');

    expect(tikTik.description, contains('successful hit'));
    expect(tikTik.description, contains('restores 8 HP'));
    expect(tikTik.description, contains('maximum HP'));
  });
}
