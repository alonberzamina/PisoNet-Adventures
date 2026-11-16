import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/core/models/being_attack.dart';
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

void main() {
  test('profile exposes approved Dagit, Hagupit and Pagaspas kit', () {
    final attacks = combatProfileFor('manananggal').attacks;
    final dagit = attacks.firstWhere(
      (attack) => attack.id == 'manananggal_talon_slash',
    );
    final hagupit = attacks.firstWhere(
      (attack) => attack.id == 'manananggal_viscera_lash',
    );
    final pagaspas = attacks.firstWhere(
      (attack) => attack.id == 'manananggal_pagaspas',
    );

    expect(dagit.name, 'Dagit');
    expect(dagit.range, AttackRange.melee);
    expect(dagit.damage, 31);
    expect(dagit.playerReach, isTrue);
    expect(hagupit.name, 'Hagupit');
    expect(hagupit.description, contains('Hagupit ng Dila'));
    expect(hagupit.range, AttackRange.range1);
    expect(hagupit.damage, 25);
    expect(hagupit.playerReach, isFalse);
    expect(pagaspas.name, 'Pagaspas');
  });

  test('Dagit reaches Player from Home edge but Hagupit never does', () {
    final controller = match();
    final home = HexEngagementRules.globalHexAt(1, 9);
    final upper = unit('upper', 'player_a', 'manananggal', home);
    controller.activeBeings.add(upper);
    controller.setBeingExactHex(upper.instanceId, home);
    final attacks = combatProfileFor('manananggal').attacks;
    final dagit = attacks.firstWhere((attack) => attack.name == 'Dagit');
    final hagupit = attacks.firstWhere((attack) => attack.name == 'Hagupit');

    expect(
      controller.canBeingDirectlyAttackPlayer(
        attacker: upper,
        playerId: 'player_b',
        attack: dagit,
        attackerGlobalHex: home,
      ),
      isTrue,
    );
    expect(
      controller.canBeingDirectlyAttackPlayer(
        attacker: upper,
        playerId: 'player_b',
        attack: hagupit,
        attackerGlobalHex: home,
      ),
      isFalse,
    );
  });

  test('Lower Body cannot use Dagit or Hagupit', () {
    final controller = match();
    final lowerHex = HexEngagementRules.globalHexAt(1, 4);
    final targetHex = HexEngagementRules.globalHexAt(1, 5);
    final lower = unit('split:lower', 'player_a', 'manananggal', lowerHex);
    final target = unit('target', 'player_b', 'aswang', targetHex);
    controller.activeBeings.addAll(<BattleBeingInstance>[lower, target]);
    controller.setBeingExactHex(lower.instanceId, lowerHex);
    controller.setBeingExactHex(target.instanceId, targetHex);
    controller.manananggalSplitBodies['split'] = ManananggalSplitBodyState(
      linkId: 'split',
      ownerId: lower.ownerId,
      upperInstanceId: 'split',
      lowerInstanceId: lower.instanceId,
      sharedHp: lower.hp,
      maxHp: lower.maxHp,
    );
    final attacks = combatProfileFor('manananggal').attacks;

    for (final attack in attacks) {
      expect(controller.canUseManananggalAttack(lower, attack), isFalse);
    }
  });

  test('Dagit remains protected by the standard once-per-round limit', () {
    final controller = match();
    final upperHex = HexEngagementRules.globalHexAt(1, 4);
    final targetHex = HexEngagementRules.globalHexAt(1, 5);
    final upper = unit('upper', 'player_a', 'manananggal', upperHex);
    final target = unit('target', 'player_b', 'aswang', targetHex);
    controller.activeBeings.addAll(<BattleBeingInstance>[upper, target]);
    controller.setBeingExactHex(upper.instanceId, upperHex);
    controller.setBeingExactHex(target.instanceId, targetHex);
    final dagit = combatProfileFor('manananggal').attacks.firstWhere(
      (attack) => attack.name == 'Dagit',
    );

    if (controller.selectedBeingInstanceId != upper.instanceId) {
      controller.selectBattleBeing(upper);
    }
    if (controller.selectedAttack?.id != dagit.id) {
      controller.selectAttack(dagit);
    }
    controller.selectBattleBeing(target);
    expect(controller.attackSelectedTarget(exactHexRangeValidated: true).ok, isTrue);
    if (controller.selectedBeingInstanceId != upper.instanceId) {
      controller.selectBattleBeing(upper);
    }
    if (controller.selectedAttack?.id != dagit.id) {
      controller.selectAttack(dagit);
    }
    controller.selectBattleBeing(
      controller.activeBeings.firstWhere((being) => being.instanceId == target.instanceId),
    );
    final repeated = controller.attackSelectedTarget(exactHexRangeValidated: true);
    expect(repeated.ok, isFalse);
    expect(repeated.message, contains('already attacked'));
  });
}
