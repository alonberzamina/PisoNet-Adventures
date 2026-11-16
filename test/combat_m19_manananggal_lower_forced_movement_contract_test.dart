import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/personalized_combat_foundation.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

BattleBeingInstance unit(String id, String owner, String beingId, int hex) {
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

BattleBeingInstance addLower(
  DulaMatchController match, {
  required String owner,
  required int hex,
}) {
  final lower = unit('split:lower', owner, 'manananggal', hex);
  match.activeBeings.add(lower);
  match.setBeingExactHex(lower.instanceId, hex);
  match.manananggalSplitBodies['split'] = ManananggalSplitBodyState(
    linkId: 'split',
    ownerId: owner,
    upperInstanceId: 'split',
    lowerInstanceId: lower.instanceId,
    sharedHp: lower.hp,
    maxHp: lower.maxHp,
  );
  return lower;
}

void main() {
  test('Lower Body has no voluntary MOVE', () {
    final controller = match();
    final lower = addLower(
      controller,
      owner: 'player_b',
      hex: HexEngagementRules.globalHexAt(1, 4),
    );

    expect(controller.isManananggalLowerBody(lower.instanceId), isTrue);
    expect(
      controller.canManananggalBodyMove(ManananggalBodyPart.lower),
      isFalse,
    );
    expect(controller.manananggalMoveAllowance(ManananggalBodyPart.lower), 0);
  });

  test('Sipa can knock the stationary Lower Body back', () {
    final controller = match();
    final tikbalangHex = HexEngagementRules.globalHexAt(1, 3);
    final lowerHex = HexEngagementRules.globalHexAt(1, 4);
    final tikbalang = unit('tikbalang', 'player_a', 'tikbalang', tikbalangHex);
    final lower = addLower(controller, owner: 'player_b', hex: lowerHex);
    controller.activeBeings.add(tikbalang);
    controller.setBeingExactHex(tikbalang.instanceId, tikbalangHex);

    final destination = controller.sipaPushDestination(
      attacker: tikbalang,
      target: lower,
    );
    expect(destination, isNotNull);
    expect(HexEngagementRules.distance(tikbalangHex, destination!), 2);
  });

  test('Pagaspas can push the stationary Lower Body', () {
    final controller = match();
    final upperHex = HexEngagementRules.globalHexAt(1, 3);
    final lowerHex = HexEngagementRules.globalHexAt(1, 4);
    final upper = unit('enemy-upper', 'player_a', 'manananggal', upperHex);
    final lower = addLower(controller, owner: 'player_b', hex: lowerHex);
    controller.activeBeings.add(upper);
    controller.setBeingExactHex(upper.instanceId, upperHex);

    final destination = controller.pagaspasPushDestination(
      attacker: upper,
      target: lower,
    );
    expect(destination, isNotNull);
    expect(HexEngagementRules.distance(upperHex, destination!), 2);
  });

  test('Luring Song can pull the stationary Lower Body', () {
    final controller = match();
    final sirenaHex = HexEngagementRules.globalHexAt(1, 1);
    final lowerHex = HexEngagementRules.globalHexAt(1, 3);
    final sirena = unit('sirena', 'player_a', 'sirena', sirenaHex);
    final lower = addLower(controller, owner: 'player_b', hex: lowerHex);
    controller.activeBeings.add(sirena);
    controller.setBeingExactHex(sirena.instanceId, sirenaHex);

    final destination = controller.luringSongPullDestination(
      attacker: sirena,
      target: lower,
    );
    expect(destination, isNotNull);
    expect(HexEngagementRules.distance(sirenaHex, destination!), 1);
    expect(controller.canUseLuringSongOn(attacker: sirena, target: lower), isTrue);
  });
}
