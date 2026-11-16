import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/core/models/being_attack.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_engine.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/personalized_combat_foundation.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

DulaMatchController _match() => DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
      beingTrayQuantities: const <String, int>{'tikbalang': 1, 'aswang': 6},
      trapTrayQuantities: const <String, int>{},
      powerTrayQuantities: const <String, int>{},
    )..round = 2;

BattleBeingInstance _unit(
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

BeingAttack _sipa() => combatProfileFor('tikbalang').attacks
    .firstWhere((attack) => attack.id == 'tikbalang_wild_kick');

({
  DulaMatchController match,
  BattleBeingInstance tikbalang,
  BattleBeingInstance target,
  int tikHex,
  int targetHex,
}) _fight() {
  final match = _match();
  final tikHex = HexEngagementRules.globalHexAt(1, 2); // Forest hex 13.
  final targetHex = HexEngagementRules.globalHexAt(1, 3);
  final tikbalang = _unit('maya-tik', 'player_a', 'tikbalang', tikHex);
  final target = _unit('diego-aswang', 'player_b', 'aswang', targetHex);
  match.activeBeings.addAll(<BattleBeingInstance>[tikbalang, target]);
  match.setBeingExactHex(tikbalang.instanceId, tikHex);
  match.setBeingExactHex(target.instanceId, targetHex);
  return (
    match: match,
    tikbalang: tikbalang,
    target: target,
    tikHex: tikHex,
    targetHex: targetHex,
  );
}

M3ActionResult _attack(({
  DulaMatchController match,
  BattleBeingInstance tikbalang,
  BattleBeingInstance target,
  int tikHex,
  int targetHex,
}) state) {
  state.match.selectBattleBeing(state.tikbalang);
  state.match.selectAttack(_sipa());
  state.match.selectBattleBeing(state.target);
  return state.match.attackSelectedTarget(exactHexRangeValidated: true);
}

void main() {
  test('Sipa deals 28 and pushes one legal connected hex away', () {
    final state = _fight();
    final destination = state.match.sipaPushDestination(
      attacker: state.tikbalang,
      target: state.target,
    );
    expect(destination, isNotNull);

    final result = _attack(state);
    final target = state.match.activeBeings
        .firstWhere((being) => being.instanceId == state.target.instanceId);

    expect(result.ok, isTrue);
    expect(target.hp, target.maxHp - 28);
    expect(state.match.exactHexByBeingInstance[target.instanceId], destination);
    expect(HexEngagementRules.distance(state.targetHex, destination!), 1);
    expect(HexEngagementRules.distance(state.tikHex, destination), 2);
    expect(result.message, contains('SIPA PUSHED'));
  });

  test('blocked Sipa push still applies full 28 damage', () {
    final state = _fight();
    var blockerIndex = 0;
    while (true) {
      final destination = state.match.sipaPushDestination(
        attacker: state.tikbalang,
        target: state.target,
      );
      if (destination == null) break;
      final blocker = _unit(
        'blocker-${blockerIndex++}',
        'player_b',
        'aswang',
        destination,
      );
      state.match.activeBeings.add(blocker);
      state.match.setBeingExactHex(blocker.instanceId, destination);
    }

    final result = _attack(state);
    final target = state.match.activeBeings
        .firstWhere((being) => being.instanceId == state.target.instanceId);
    expect(target.hp, target.maxHp - 28);
    expect(
      state.match.exactHexByBeingInstance[target.instanceId],
      state.targetHex,
    );
    expect(result.message, contains('SIPA PUSH BLOCKED'));
  });

  test('Ligaw na Landas makes Forest Sipa deal 40 to prior Paikot target', () {
    final state = _fight();
    state.match.personalizedCombatStatuses.add(
      const PersonalizedCombatStatus(
        kind: PersonalizedCombatStatusKind.paikotIkot,
        sourceInstanceId: 'maya-tik',
        targetInstanceId: 'diego-aswang',
        expiryClock: CombatExpiryClock.roundTransition,
        remainingTicks: 2,
      ),
    );
    expect(state.match.isLigawNaLandasActive(state.tikbalang), isTrue);

    final result = _attack(state);
    final target = state.match.activeBeings
        .firstWhere((being) => being.instanceId == state.target.instanceId);
    expect(target.hp, target.maxHp - 40);
    expect(result.message, contains('LIGAW NA LANDAS +12 DAMAGE'));
    expect(state.match.hasPaikotIkot(target.instanceId), isTrue);
  });

  test('Ligaw bonus requires both Forest and an already active Paikot status', () {
    final state = _fight();
    expect(
      state.match.ligawNaLandasBonusFor(
        attacker: state.tikbalang,
        target: state.target,
        attack: _sipa(),
      ),
      0,
    );

    final nonForestHex = HexEngagementRules.globalHexAt(1, 4);
    state.match.setBeingExactHex(state.tikbalang.instanceId, nonForestHex);
    state.match.personalizedCombatStatuses.add(
      const PersonalizedCombatStatus(
        kind: PersonalizedCombatStatusKind.paikotIkot,
        sourceInstanceId: 'maya-tik',
        targetInstanceId: 'diego-aswang',
        expiryClock: CombatExpiryClock.roundTransition,
        remainingTicks: 2,
      ),
    );
    expect(
      state.match.ligawNaLandasBonusFor(
        attacker: state.tikbalang,
        target: state.target,
        attack: _sipa(),
      ),
      0,
    );
  });
}
