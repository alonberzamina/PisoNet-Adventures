import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/core/models/being_attack.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_engine.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/personalized_combat_foundation.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

DulaMatchController _match() => DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
      beingTrayQuantities: const <String, int>{'tikbalang': 1, 'aswang': 2},
      trapTrayQuantities: const <String, int>{},
      powerTrayQuantities: const <String, int>{},
    )..round = 2;

BattleBeingInstance _unit(String id, String owner, String beingId, int hex) {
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

BeingAttack _ikotIkot() => combatProfileFor('tikbalang').attacks
    .firstWhere((attack) => attack.id == 'tikbalang_lost_trail');

void main() {
  test('COMBAT-M8 locks Sipa and Ikot-Ikot profile identity', () {
    final profile = combatProfileFor('tikbalang');
    final sipa = profile.attacks
        .firstWhere((attack) => attack.id == 'tikbalang_wild_kick');
    final ikot = _ikotIkot();

    expect(sipa.name, 'Sipa');
    expect(sipa.range, AttackRange.melee);
    expect(sipa.damage, 28);
    expect(ikot.name, 'Ikot-Ikot');
    expect(ikot.range, AttackRange.range1);
    expect(ikot.area, AreaPattern.zone);
    expect(ikot.damage, 0);
  });

  test('Ikot-Ikot applies Paikot-ikot to enemies only for zero damage', () {
    final match = _match();
    final tikHex = HexEngagementRules.globalHexAt(1, 2);
    final center = HexEngagementRules.globalHexAt(1, 4);
    final allyHex = HexEngagementRules.globalHexAt(0, 4);
    final tikbalang = _unit('maya-tik', 'player_a', 'tikbalang', tikHex);
    final enemy = _unit('diego-aswang', 'player_b', 'aswang', center);
    final ally = _unit('maya-aswang', 'player_a', 'aswang', allyHex);
    match.activeBeings.addAll(<BattleBeingInstance>[tikbalang, enemy, ally]);
    match.setBeingExactHex(tikbalang.instanceId, tikHex);
    match.setBeingExactHex(enemy.instanceId, center);
    match.setBeingExactHex(ally.instanceId, allyHex);
    final enemyHp = enemy.hp;

    match.selectBattleBeing(tikbalang);
    match.selectAttack(_ikotIkot());
    match.selectTargetHex(center);
    final result = match.resolveSelectedAoe(attackerGlobalHex: tikHex);

    expect(result.ok, isTrue);
    expect(match.hasPaikotIkot(enemy.instanceId), isTrue);
    expect(match.hasPaikotIkot(ally.instanceId), isFalse);
    expect(match.activeBeings.firstWhere((b) => b.instanceId == enemy.instanceId).hp,
        enemyHp);
    expect(match.isIkotIkotOnCooldown(tikbalang.instanceId), isTrue);
  });

  test('Paikot-ikot exposes one connected destination and is consumed by MOVE', () {
    final match = _match();
    final origin = HexEngagementRules.globalHexAt(1, 4);
    final target = _unit('diego-aswang', 'player_b', 'aswang', origin);
    match.activeBeings.add(target);
    match.setBeingExactHex(target.instanceId, origin);
    match.personalizedCombatStatuses.add(const PersonalizedCombatStatus(
      kind: PersonalizedCombatStatusKind.paikotIkot,
      sourceInstanceId: 'maya-tik',
      targetInstanceId: 'diego-aswang',
      expiryClock: CombatExpiryClock.roundTransition,
      remainingTicks: 2,
    ));
    match.currentPlayerId = 'player_b';

    final forced = match.paikotIkotExactDestination(target);
    expect(forced, isNotNull);
    expect(HexEngagementRules.distance(origin, forced!), 1);
    match.selectBattleBeing(target);
    final result = match.moveSelectedToExactHexZone(
      destinationZone: forced ~/ 6,
      steps: 1,
      destinationHex: forced,
    );

    expect(result.ok, isTrue);
    expect(match.exactHexByBeingInstance[target.instanceId], forced);
    expect(match.hasPaikotIkot(target.instanceId), isFalse);
  });

  test('status and cooldown survive authoritative snapshot transport', () {
    final match = _match();
    match.ikotIkotLastUsedRoundByBeing['maya-tik'] = 2;
    match.personalizedCombatStatuses.add(const PersonalizedCombatStatus(
      kind: PersonalizedCombatStatusKind.paikotIkot,
      sourceInstanceId: 'maya-tik',
      targetInstanceId: 'diego-aswang',
      expiryClock: CombatExpiryClock.roundTransition,
      remainingTicks: 2,
    ));

    final decoded = DulaMatchSnapshotCodec.decode(
      DulaMatchSnapshotCodec.encode(match),
    );
    expect(decoded.ikotIkotLastUsedRoundByBeing['maya-tik'], 2);
    expect(decoded.hasPaikotIkot('diego-aswang'), isTrue);
  });

  test('reapplication does not extend and expiry is end of following round', () {
    final match = _match();
    match.personalizedCombatStatuses.add(const PersonalizedCombatStatus(
      kind: PersonalizedCombatStatusKind.paikotIkot,
      sourceInstanceId: 'maya-tik',
      targetInstanceId: 'diego-aswang',
      expiryClock: CombatExpiryClock.roundTransition,
      remainingTicks: 2,
    ));
    match.advancePersonalizedStatusesForNewRound();
    expect(match.personalizedCombatStatuses.single.remainingTicks, 1);
    match.advancePersonalizedStatusesForNewRound();
    expect(match.hasPaikotIkot('diego-aswang'), isFalse);
  });
}
