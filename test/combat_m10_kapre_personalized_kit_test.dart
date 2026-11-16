import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/core/models/being_attack.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_engine.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

DulaMatchController _match() => DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
      beingTrayQuantities: const <String, int>{'kapre': 2, 'aswang': 3},
      trapTrayQuantities: const <String, int>{},
      powerTrayQuantities: const <String, int>{},
    )..round = 2;

BattleBeingInstance _unit(String id, String owner, String beingId, int hex,
    {int? hp}) {
  final being = prototypeBeings.firstWhere((item) => item.id == beingId);
  final profile = combatProfileFor(beingId);
  return BattleBeingInstance(
    instanceId: id,
    ownerId: owner,
    being: being,
    zoneIndex: hex ~/ 6,
    hp: hp ?? profile.maxHp,
    maxHp: profile.maxHp,
  );
}

BeingAttack _attack(String id) => combatProfileFor('kapre').attacks
    .firstWhere((attack) => attack.id == id);

void main() {
  test('Kapre profile exposes approved Hampas, Usok and Nakaugat identity', () {
    final profile = combatProfileFor('kapre');
    final hampas = _attack('kapre_heavy_strike');
    final usok = _attack('kapre_smoke_burst');
    expect(profile.attacks, hasLength(2));
    expect(hampas.name, 'Hampas');
    expect(hampas.description, contains('Hampas ng Sanga'));
    expect(hampas.damage, 32);
    expect(hampas.playerReach, isTrue);
    expect(usok.name, 'Usok');
    expect(usok.damage, 0);
    expect(usok.range, AttackRange.range2);
  });

  test('Hampas rotates a three-hex footprint toward its selected neighbor', () {
    final match = _match();
    final kapreHex = HexEngagementRules.globalHexAt(1, 4);
    final kapre = _unit('maya-kapre', 'player_a', 'kapre', kapreHex);
    final selectedHex = HexEngagementRules.globalHexAt(1, 5);
    final footprint = <int>{
      selectedHex,
      ...HexEngagementRules.adjacentHexes(kapreHex).toSet().intersection(
        HexEngagementRules.adjacentHexes(selectedHex).toSet(),
      ),
    };
    final targets = <BattleBeingInstance>[
      for (final hex in footprint)
        _unit('enemy-$hex', 'player_b', 'aswang', hex),
    ];
    match.activeBeings.addAll(<BattleBeingInstance>[kapre, ...targets]);
    match.setBeingExactHex(kapre.instanceId, kapreHex);
    for (var index = 0; index < targets.length; index++) {
      match.setBeingExactHex(targets[index].instanceId, footprint.elementAt(index));
    }
    match.selectBattleBeing(kapre);
    match.selectAttack(_attack('kapre_heavy_strike'));
    match.selectTargetHex(selectedHex);
    expect(match.selectedAoeAffectedHexes, hasLength(3));
    expect(match.resolveSelectedAoe().ok, isTrue);
    for (final target in targets) {
      expect(
        match.activeBeings.firstWhere((b) => b.instanceId == target.instanceId).hp,
        target.maxHp - 32,
      );
    }
  });

  test('Usok is owner-scoped, lasts two ticks and suppresses non-Kapre range', () {
    final match = _match();
    final kapreHex = HexEngagementRules.globalHexAt(1, 2);
    final center = HexEngagementRules.globalHexAt(1, 4);
    final kapre = _unit('maya-kapre', 'player_a', 'kapre', kapreHex);
    final enemy = _unit('diego-aswang', 'player_b', 'aswang', center);
    match.activeBeings.addAll(<BattleBeingInstance>[kapre, enemy]);
    match.setBeingExactHex(kapre.instanceId, kapreHex);
    match.setBeingExactHex(enemy.instanceId, center);
    match.selectBattleBeing(kapre);
    match.selectAttack(_attack('kapre_smoke_burst'));
    match.selectTargetHex(center);
    expect(match.resolveSelectedAoe().ok, isTrue);
    expect(match.hasActiveUsokForOwner('player_a'), isTrue);
    expect(match.usokHexes, hasLength(7));
    final ranged = combatProfileFor('aswang').attacks
        .firstWhere((attack) => attack.range == AttackRange.range1);
    expect(match.isAttackSuppressedByUsok(attacker: enemy, attack: ranged), isTrue);
    expect(match.isAttackSuppressedByUsok(attacker: kapre, attack: ranged), isFalse);
    match.advanceTemporaryTerrainForNewRound();
    expect(match.hasActiveUsokForOwner('player_a'), isTrue);
    match.advanceTemporaryTerrainForNewRound();
    expect(match.hasActiveUsokForOwner('player_a'), isFalse);
  });

  test('Nakaugat heals 8 on Forest and prevents forced movement', () {
    final match = _match();
    final forestHex = HexEngagementRules.globalHexAt(1, 2);
    final kapre = _unit('maya-kapre', 'player_a', 'kapre', forestHex, hp: 100);
    match.activeBeings.add(kapre);
    match.setBeingExactHex(kapre.instanceId, forestHex);
    expect(match.isNakaugatActive(kapre), isTrue);
    expect(match.isForcedMovementImmune(kapre), isTrue);
    match.passAction();
    match.passAction();
    final healed = match.activeBeings.single;
    expect(healed.hp, 108);
    expect(match.lastZoneAffinityHeals[kapre.instanceId], 8);
  });
}
