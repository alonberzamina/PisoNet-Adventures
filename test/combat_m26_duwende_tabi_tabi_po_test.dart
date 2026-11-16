import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  BattleBeingInstance unit(
    String id,
    String owner,
    String beingId,
    int hex,
  ) {
    final being = prototypeBeings.firstWhere((item) => item.id == beingId);
    final profile = combatProfileFor(beingId);
    return BattleBeingInstance(
      instanceId: id,
      ownerId: owner,
      being: being,
      zoneIndex: hex ~/ 6,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );
  }

  DulaMatchController match() => DulaMatchController(
        ruleset: DulaRuleset.allanDeployment,
        courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
      )..round = 2;

  test('Tabi-Tabi Po shields only Duwende and adjacent allies', () {
    final battle = match();
    final origin = HexEngagementRules.globalHexAt(1, 4);
    final adjacent = HexEngagementRules.adjacentHexes(origin).first;
    final far = HexEngagementRules.globalHexAt(1, 8);
    final duwende = unit('maya-duwende', 'player_a', 'duwende', origin);
    final ally = unit('maya-aswang', 'player_a', 'aswang', adjacent);
    final distantAlly = unit('maya-kapre', 'player_a', 'kapre', far);
    final enemyHex = HexEngagementRules.adjacentHexes(origin).last;
    final enemy = unit('diego-aswang', 'player_b', 'aswang', enemyHex);
    battle.activeBeings.addAll(<BattleBeingInstance>[
      duwende,
      ally,
      distantAlly,
      enemy,
    ]);
    battle.setBeingExactHex(duwende.instanceId, origin);
    battle.setBeingExactHex(ally.instanceId, adjacent);
    battle.setBeingExactHex(distantAlly.instanceId, far);
    battle.setBeingExactHex(enemy.instanceId, enemyHex);
    battle.selectBattleBeing(duwende);
    battle.selectAttack(combatProfileFor('duwende').attacks.firstWhere(
      (attack) => attack.id == 'duwende_tabi_tabi_po',
    ));

    final result = battle.activateTabiTabiPo();

    expect(result.ok, isTrue);
    expect(battle.tabiTabiShieldFor(duwende.instanceId), 8);
    expect(battle.tabiTabiShieldFor(ally.instanceId), 8);
    expect(battle.tabiTabiShieldFor(distantAlly.instanceId), 0);
    expect(battle.tabiTabiShieldFor(enemy.instanceId), 0);
    expect(battle.isTabiTabiOnCooldown(duwende.instanceId), isTrue);
  });

  test('shield blocks 8 from one damaging attack then is consumed', () {
    final battle = match();
    final target = unit('maya-aswang', 'player_a', 'aswang', 8);
    battle.activeBeings.add(target);
    battle.tabiTabiShieldByBeing[target.instanceId] = 8;

    expect(battle.applyDamageToBeingAtIndex(targetIndex: 0, baseDamage: 20), 12);
    expect(battle.activeBeings.single.hp, target.maxHp - 12);
    expect(battle.tabiTabiShieldFor(target.instanceId), 0);
    expect(battle.applyDamageToBeingAtIndex(targetIndex: 0, baseDamage: 20), 20);
  });

  test('unused shield expires when its Duwende owner next begins a turn', () {
    final battle = match();
    final origin = HexEngagementRules.globalHexAt(1, 4);
    final duwende = unit('maya-duwende', 'player_a', 'duwende', origin);
    battle.activeBeings.add(duwende);
    battle.setBeingExactHex(duwende.instanceId, origin);
    battle.selectBattleBeing(duwende);
    battle.selectAttack(combatProfileFor('duwende').attacks.firstWhere(
      (attack) => attack.id == 'duwende_tabi_tabi_po',
    ));
    expect(battle.activateTabiTabiPo().ok, isTrue);
    expect(battle.tabiTabiShieldFor(duwende.instanceId), 8);

    expect(battle.passAction().ok, isTrue);
    expect(battle.currentPlayerId, 'player_b');
    expect(battle.tabiTabiShieldFor(duwende.instanceId), 8);
    expect(battle.passAction().ok, isTrue);
    expect(battle.currentPlayerId, 'player_a');
    expect(battle.tabiTabiShieldFor(duwende.instanceId), 0);
  });
}
