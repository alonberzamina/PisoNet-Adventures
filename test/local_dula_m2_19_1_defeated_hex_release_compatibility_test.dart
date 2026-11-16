import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

DulaMatchController _match() => DulaMatchController(
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
    )..round = 2;

BattleBeingInstance _unit({
  required String id,
  required String owner,
  required String beingId,
  required int hex,
  required int hp,
}) {
  final being = prototypeBeings.firstWhere((item) => item.id == beingId);
  return BattleBeingInstance(
    instanceId: id,
    ownerId: owner,
    being: being,
    zoneIndex: hex ~/ 6,
    hp: hp,
    maxHp: hp < 1 ? 1 : hp,
  );
}

void main() {
  test('M2.19.1 preserves Tae Throw next-turn and Bakho contracts', () {
    final controller = File(
      'lib/features/dula/domain/dula_match_controller.dart',
    ).readAsStringSync();
    expect(controller, contains('_taeThrowDisableThroughRound(target)'));
    expect(controller, contains('ATTACK DISABLED during its next turn'));
    expect(controller, contains('Tiyanak cannot use Bakho now.'));
  });

  test('single-target defeat immediately releases the authoritative hex', () {
    final match = _match();
    final attackerHex = HexEngagementRules.globalHexAt(1, 4);
    final defeatedHex = HexEngagementRules.globalHexAt(1, 5);
    final attacker = _unit(
      id: 'maya-aswang',
      owner: 'player_a',
      beingId: 'aswang',
      hex: attackerHex,
      hp: 125,
    );
    final target = _unit(
      id: 'diego-target',
      owner: 'player_b',
      beingId: 'duwende',
      hex: defeatedHex,
      hp: 1,
    );
    match.activeBeings.addAll(<BattleBeingInstance>[attacker, target]);
    match.setBeingExactHex(attacker.instanceId, attackerHex);
    match.setBeingExactHex(target.instanceId, defeatedHex);
    match.selectBattleBeing(attacker);
    match.selectAttack(match.selectedCombatProfile!.basicAttack);
    match.selectBattleBeing(target);

    final result = match.attackSelectedTarget(exactHexRangeValidated: true);

    expect(result.ok, isTrue);
    expect(
      match.activeBeings.firstWhere((being) => being.instanceId == target.instanceId).isDefeated,
      isTrue,
    );
    expect(match.exactHexByBeingInstance, isNot(contains(target.instanceId)));
    expect(match.exactHexByBeingInstance.values, isNot(contains(defeatedHex)));
  });

  test('AOE defeat releases every defeated target while survivors stay placed', () {
    final match = _match();
    final attackerHex = HexEngagementRules.globalHexAt(1, 4);
    final primaryHex = HexEngagementRules.globalHexAt(1, 5);
    final neighborHex = HexEngagementRules.globalHexAt(0, 5);
    final safeHex = HexEngagementRules.globalHexAt(2, 5);
    final attacker = _unit(
      id: 'maya-kapre',
      owner: 'player_a',
      beingId: 'kapre',
      hex: attackerHex,
      hp: 150,
    );
    final defeated = _unit(
      id: 'diego-defeated',
      owner: 'player_b',
      beingId: 'duwende',
      hex: primaryHex,
      hp: 1,
    );
    final secondDefeated = _unit(
      id: 'diego-second-defeated',
      owner: 'player_b',
      beingId: 'duwende',
      hex: neighborHex,
      hp: 1,
    );
    final survivor = _unit(
      id: 'diego-survivor',
      owner: 'player_b',
      beingId: 'kapre',
      hex: safeHex,
      hp: 200,
    );
    match.activeBeings.addAll(
      <BattleBeingInstance>[attacker, defeated, secondDefeated, survivor],
    );
    for (final entry in <String, int>{
      attacker.instanceId: attackerHex,
      defeated.instanceId: primaryHex,
      secondDefeated.instanceId: neighborHex,
      survivor.instanceId: safeHex,
    }.entries) {
      match.setBeingExactHex(entry.key, entry.value);
    }
    match.selectBattleBeing(attacker);
    final attack = match.selectedCombatProfile!.attacks
        .firstWhere((item) => item.id == 'kapre_heavy_strike');
    match.selectAttack(attack);
    match.selectTargetHex(primaryHex);

    expect(match.resolveSelectedAoe(attackerGlobalHex: attackerHex).ok, isTrue);
    expect(match.exactHexByBeingInstance, isNot(contains(defeated.instanceId)));
    expect(match.exactHexByBeingInstance,
        isNot(contains(secondDefeated.instanceId)));
    expect(match.exactHexByBeingInstance[survivor.instanceId], safeHex);
  });

  test('snapshot decode prunes legacy and peer ghost occupancy', () {
    final match = _match();
    final defeatedHex = HexEngagementRules.globalHexAt(1, 5);
    final defeated = _unit(
      id: 'old-defeated',
      owner: 'player_b',
      beingId: 'duwende',
      hex: defeatedHex,
      hp: 0,
    );
    match.activeBeings.add(defeated);
    final encoded = DulaMatchSnapshotCodec.encode(match);
    encoded['exactHexByBeingInstance'] = <String, int>{
      defeated.instanceId: defeatedHex,
    };

    final restored = DulaMatchSnapshotCodec.decode(encoded);

    expect(restored.activeBeings.single.isDefeated, isTrue);
    expect(restored.exactHexByBeingInstance, isEmpty);
  });
}
