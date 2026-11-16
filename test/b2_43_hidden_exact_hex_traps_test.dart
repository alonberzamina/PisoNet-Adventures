import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/core/models/trap_coin.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/data/prototype_traps.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

void main() {
  test('B2.43 Snare Wire is deploy-only, exact-entry, automatic, 0 ALLAN', () {
    final snare = prototypeTraps.firstWhere((t) => t.id == 'snare_wire');
    expect(snare.useMode, TrapUseMode.deployedOnly);
    expect(snare.eventType, TrapEventType.entry);
    expect(snare.triggerMode, TrapTriggerMode.automatic);
    expect(snare.deploymentCost.type, TrapCostType.none);
    expect(snare.canUseReactively, isFalse);
  });

  test('B2.43 exact-hex Snare triggers on allied Being and disables MOVE', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment);
    match.round = 2;
    final snare = prototypeTraps.firstWhere((t) => t.id == 'snare_wire');
    match.selectTrap(snare.id);
    expect(match.deploySelectedTrapAtHex(6).ok, isTrue);
    expect(match.deployedTraps.single.globalHex, 6);

    final being = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final profile = combatProfileFor(being.id);
    final ally = BattleBeingInstance(
      instanceId: 'ally_snare_test',
      ownerId: 'player_a',
      being: being,
      zoneIndex: 1,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );
    match.activeBeings.add(ally);

    expect(match.exactHexEntryTriggersTrap(ally, 6), isTrue);
    expect(match.deployedTraps, isEmpty);
    expect(match.isMovementDisabled(ally.instanceId), isTrue);
  });

  test('B2.43 Ipo-ipo costs 2 ALLAN and ignores allied entry', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment);
    match.playerAAllanEnergy = 3;
    final ipo = prototypeTraps.firstWhere((t) => t.id == 'ipo_ipo');
    match.selectTrap(ipo.id);
    expect(match.deploySelectedTrapAtHex(7).ok, isTrue);
    expect(match.playerAAllanEnergy, 1);

    final being = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final profile = combatProfileFor(being.id);
    final ally = BattleBeingInstance(
      instanceId: 'ally_ipo_test',
      ownerId: 'player_a',
      being: being,
      zoneIndex: 1,
      hp: 70,
      maxHp: profile.maxHp,
    );
    expect(match.exactHexEntryTriggersTrap(ally, 7), isFalse);
    expect(match.pendingTriggeredTrapInstanceId, isNull);
  });

  test('B2.43 Ipo-ipo enemy below 80 opens manual owner activation', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment);
    match.playerAAllanEnergy = 3;
    final ipo = prototypeTraps.firstWhere((t) => t.id == 'ipo_ipo');
    match.selectTrap(ipo.id);
    expect(match.deploySelectedTrapAtHex(8).ok, isTrue);

    final being = prototypeBeings.firstWhere((b) => b.id == 'duwende');
    final profile = combatProfileFor(being.id);
    final enemy = BattleBeingInstance(
      instanceId: 'enemy_ipo_test',
      ownerId: 'player_b',
      being: being,
      zoneIndex: 1,
      hp: 79,
      maxHp: profile.maxHp,
    );
    match.activeBeings.add(enemy);

    expect(match.exactHexEntryTriggersTrap(enemy, 8), isTrue);
    expect(match.hasPendingManualDeployedTrap, isTrue);
    expect(match.pendingDeployedTrap?.ownerId, 'player_a');
    expect(match.declinePendingDeployedTrap().ok, isTrue);
    expect(match.deployedTraps.single.trap.id, 'ipo_ipo');
  });

  test('B2.43 Guardian Veil is tray-reactive only and costs 2 ALLAN', () {
    final veil = prototypeTraps.firstWhere((t) => t.id == 'guardian_veil');
    expect(veil.useMode, TrapUseMode.reactiveOnly);
    expect(veil.canDeploy, isFalse);
    expect(veil.canUseReactively, isTrue);
    expect(veil.reactiveCost.type, TrapCostType.allanEnergy);
    expect(veil.reactiveCost.amount, 2);
  });
}
