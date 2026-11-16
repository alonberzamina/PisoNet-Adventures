import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/personalized_combat_foundation.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

BattleBeingInstance unit(
  String id,
  String owner,
  String beingId,
  int hex, {
  int? hp,
}) {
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

DulaMatchController court15() => DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
    )..round = 2;

void main() {
  test('shared-HP defeat immediately releases both Manananggal body hexes', () {
    final match = court15();
    final upperHex = HexEngagementRules.globalHexAt(1, 3);
    final lowerHex = HexEngagementRules.globalHexAt(1, 2);
    final upper = unit('split', 'player_b', 'manananggal', upperHex, hp: 10);
    final lower = unit('split:lower', 'player_b', 'manananggal', lowerHex, hp: 10);
    match.activeBeings.addAll(<BattleBeingInstance>[upper, lower]);
    match.setBeingExactHex(upper.instanceId, upperHex);
    match.setBeingExactHex(lower.instanceId, lowerHex);
    match.manananggalSplitBodies[upper.instanceId] = ManananggalSplitBodyState(
      linkId: upper.instanceId,
      ownerId: upper.ownerId,
      upperInstanceId: upper.instanceId,
      lowerInstanceId: lower.instanceId,
      sharedHp: 10,
      maxHp: upper.maxHp,
    );

    match.applyDamageToBeingAtIndex(targetIndex: 1, baseDamage: 10);

    expect(match.exactHexByBeingInstance, isNot(contains(upper.instanceId)));
    expect(match.exactHexByBeingInstance, isNot(contains(lower.instanceId)));
    expect(match.exactHexByBeingInstance.values, isNot(contains(lowerHex)));
  });

  test('Nakaugat Kapre is rejected by Luring Song with exact feedback', () {
    final match = court15();
    final sirenaHex = HexEngagementRules.globalHexAt(1, 0);
    final forestHex = HexEngagementRules.globalHexAt(1, 2);
    final sirena = unit('sirena', 'player_a', 'sirena', sirenaHex);
    final kapre = unit('kapre', 'player_b', 'kapre', forestHex);
    match.activeBeings.addAll(<BattleBeingInstance>[sirena, kapre]);
    match.setBeingExactHex(sirena.instanceId, sirenaHex);
    match.setBeingExactHex(kapre.instanceId, forestHex);

    expect(match.isNakaugatActive(kapre), isTrue);
    expect(match.canUseLuringSongOn(attacker: sirena, target: kapre), isFalse);
    expect(
      match.luringSongUnavailableMessage(attacker: sirena, target: kapre),
      'NAKAUGAT — KAPRE CANNOT BE PULLED',
    );
    expect(match.luringSongLastUsedRoundByBeing, isEmpty);
  });

  test('Hampas rotates toward any selected adjacent hex', () {
    final match = court15();
    final origin = HexEngagementRules.globalHexAt(1, 4);
    final kapre = unit('kapre', 'player_a', 'kapre', origin);
    match.activeBeings.add(kapre);
    match.setBeingExactHex(kapre.instanceId, origin);
    final targets = HexEngagementRules.adjacentHexes(origin).toList();
    expect(targets.length, greaterThanOrEqualTo(2));

    final first = match.hampasAffectedHexes(kapre, targets.first);
    final second = match.hampasAffectedHexes(kapre, targets.last);
    expect(first, contains(targets.first));
    expect(second, contains(targets.last));
    expect(first, isNot(second));
    expect(first.length, lessThanOrEqualTo(3));
    expect(second.length, lessThanOrEqualTo(3));
  });

  test('Flash Flood accepts an in-range Court edge and clips its footprint', () {
    final match = court15();
    final edge = HexEngagementRules.globalHexAt(0, 0);
    final sirenaHex = HexEngagementRules.adjacentHexes(edge).first;
    final sirena = unit('sirena', 'player_a', 'sirena', sirenaHex);
    match.activeBeings.add(sirena);
    match.setBeingExactHex(sirena.instanceId, sirenaHex);
    match.selectBattleBeing(sirena);
    match.selectAttack(combatProfileFor('sirena').attacks.firstWhere(
          (attack) => attack.id == 'sirena_water_lash',
        ));

    expect(match.isLegalTargetHex(edge), isTrue);
    match.selectTargetHex(edge);
    expect(match.selectedAoeAffectedHexes, contains(edge));
    expect(match.selectedAoeAffectedHexes.length, lessThan(7));
    expect(match.resolveSelectedAoe(attackerGlobalHex: sirenaHex).ok, isTrue);
    expect(match.temporaryWaterHexes, contains(edge));
    expect(match.temporaryWaterHexes.length, lessThan(7));
  });

  test('Court summon legality reads authoritative released occupancy', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(
      source,
      contains('!_liveMatch!.exactHexByBeingInstance.values.contains(globalHex)'),
    );
  });
}
