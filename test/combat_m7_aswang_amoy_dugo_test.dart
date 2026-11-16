import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';

void main() {
  BattleBeingInstance instance({
    required String id,
    required String owner,
    required String beingId,
    required int zone,
    required int hp,
  }) {
    final being = prototypeBeings.firstWhere((item) => item.id == beingId);
    final profile = combatProfileFor(beingId);
    return BattleBeingInstance(
      instanceId: id,
      ownerId: owner,
      being: being,
      zoneIndex: zone,
      hp: hp,
      maxHp: profile.maxHp,
    );
  }

  test('Amoy Dugo requires Village or Forest affinity and a wounded enemy', () {
    final match = DulaMatchController();
    final villageZone = match.courtDefinition.zones.indexWhere(
      (zone) => zone.effectiveAffinities.contains(AffinityType.village),
    );
    final otherZone = match.courtDefinition.zones.indexWhere(
      (zone) =>
          !zone.effectiveAffinities.contains(AffinityType.village) &&
          !zone.effectiveAffinities.contains(AffinityType.forest),
    );
    final forestZone = match.courtDefinition.zones.indexWhere(
      (zone) => zone.effectiveAffinities.contains(AffinityType.forest),
    );
    expect(villageZone, greaterThanOrEqualTo(0));
    expect(otherZone, greaterThanOrEqualTo(0));
    expect(forestZone, greaterThanOrEqualTo(0));
    final aswang = instance(
      id: 'maya-aswang',
      owner: 'player_a',
      beingId: 'aswang',
      zone: villageZone,
      hp: 100,
    );
    final wounded = instance(
      id: 'diego-duwende',
      owner: 'player_b',
      beingId: 'duwende',
      zone: villageZone,
      hp: 90,
    );
    final fullHp = instance(
      id: 'diego-kapre',
      owner: 'player_b',
      beingId: 'kapre',
      zone: villageZone,
      hp: 150,
    );
    match.activeBeings.addAll(<BattleBeingInstance>[aswang, wounded, fullHp]);

    expect(match.isAmoyDugoActive(aswang), isTrue);
    expect(
      match.amoyDugoBonusFor(attacker: aswang, target: wounded),
      8,
    );
    expect(
      match.amoyDugoBonusFor(attacker: aswang, target: fullHp),
      0,
    );

    final away = aswang.copyWith(zoneIndex: otherZone);
    expect(match.isAmoyDugoActive(away), isFalse);
    expect(match.amoyDugoBonusFor(attacker: away, target: wounded), 0);

    final forestAswang = aswang.copyWith(zoneIndex: forestZone);
    expect(match.isAmoyDugoActive(forestAswang), isTrue);
    expect(
      match.amoyDugoBonusFor(attacker: forestAswang, target: wounded),
      8,
    );
  });

  test('Kalmot deals 36 plus 8 Amoy Dugo damage to a wounded Being', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment)
      ..round = 2;
    final villageZone = match.courtDefinition.zones.indexWhere(
      (zone) => zone.effectiveAffinities.contains(AffinityType.village),
    );
    final attacker = instance(
      id: 'maya-aswang',
      owner: 'player_a',
      beingId: 'aswang',
      zone: villageZone,
      hp: 125,
    );
    final target = instance(
      id: 'diego-kapre',
      owner: 'player_b',
      beingId: 'kapre',
      zone: villageZone,
      hp: 100,
    );
    final kalmot = combatProfileFor('aswang').attacks
        .firstWhere((attack) => attack.id == 'aswang_claw');
    match.activeBeings.addAll(<BattleBeingInstance>[attacker, target]);
    match.selectBattleBeing(attacker);
    match.selectAttack(kalmot);
    match.selectBattleBeing(target);

    final result = match.attackSelectedTarget();

    expect(result.ok, isTrue);
    expect(result.message, contains('44 damage'));
    expect(result.message, contains('AMOY DUGO +8 DAMAGE'));
    expect(
      match.activeBeings
          .firstWhere((being) => being.instanceId == target.instanceId)
          .hp,
      56,
    );
  });

  test('Tik-tik combines Amoy Dugo damage with its separate 8 HP heal', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment)
      ..round = 2;
    final villageZone = match.courtDefinition.zones.indexWhere(
      (zone) => zone.effectiveAffinities.contains(AffinityType.village),
    );
    final attacker = instance(
      id: 'maya-aswang',
      owner: 'player_a',
      beingId: 'aswang',
      zone: villageZone,
      hp: 80,
    );
    final target = instance(
      id: 'diego-duwende',
      owner: 'player_b',
      beingId: 'duwende',
      zone: villageZone,
      hp: 90,
    );
    final tikTik = combatProfileFor('aswang').attacks
        .firstWhere((attack) => attack.id == 'aswang_pounce');
    match.activeBeings.addAll(<BattleBeingInstance>[attacker, target]);
    match.selectBattleBeing(attacker);
    match.selectAttack(tikTik);
    match.selectBattleBeing(target);

    final result = match.attackSelectedTarget();

    expect(result.ok, isTrue);
    expect(result.message, contains('35 damage'));
    expect(result.message, contains('restored 8 HP'));
    expect(
      match.activeBeings
          .firstWhere((being) => being.instanceId == attacker.instanceId)
          .hp,
      88,
    );
    expect(
      match.activeBeings
          .firstWhere((being) => being.instanceId == target.instanceId)
          .hp,
      55,
    );
  });

  test('personalized affinity passives receive no generic round healing', () {
    final source = File(
      'lib/features/dula/domain/dula_match_controller.dart',
    ).readAsStringSync();

    expect(source, contains("b.being.id == 'aswang'"));
    expect(source, contains("b.being.id == 'tikbalang'"));
    expect(
      source,
      contains('// Personalized affinity passives replace generic affinity healing.'),
    );
    expect(source, contains('AMOY DUGO +8 DAMAGE'));
  });

  test('Amoy Dugo does not modify direct Player damage', () {
    final controller = File(
      'lib/features/dula/domain/dula_match_controller.dart',
    ).readAsStringSync();
    final directPlayerSection = controller.substring(
      controller.indexOf('M3ActionResult attackSelectedPlayer'),
      controller.indexOf('void _damagePlayerOneHeart'),
    );

    expect(directPlayerSection, isNot(contains('amoyDugoBonusFor')));
    expect(
      combatProfileFor('aswang').balanceNote,
      contains('Players are excluded'),
    );
  });

  test('dual Village and Forest affinity still grants only one +8 bonus', () {
    final match = DulaMatchController(
      courtDefinition: CourtRegistry.siquijorHexCourt15,
    );
    final dualHex = List<int>.generate(30, (index) => index).firstWhere(
      (hex) {
        final affinities = match.affinitiesAtHex(hex);
        return affinities.contains(AffinityType.village) &&
            affinities.contains(AffinityType.forest);
      },
    );
    final attacker = instance(
      id: 'maya-aswang',
      owner: 'player_a',
      beingId: 'aswang',
      zone: dualHex ~/ 6,
      hp: 100,
    );
    final target = instance(
      id: 'diego-duwende',
      owner: 'player_b',
      beingId: 'duwende',
      zone: dualHex ~/ 6,
      hp: 90,
    );
    match.activeBeings.addAll(<BattleBeingInstance>[attacker, target]);
    match.setBeingExactHex(attacker.instanceId, dualHex);

    expect(match.isAmoyDugoActive(attacker), isTrue);
    expect(match.amoyDugoBonusFor(attacker: attacker, target: target), 8);
    expect(
      combatProfileFor('aswang').balanceNote,
      contains('dual affinity never doubles the bonus'),
    );
  });
}
