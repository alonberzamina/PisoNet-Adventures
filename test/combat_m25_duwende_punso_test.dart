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

  test('Punso uses a deterministic clipped three-hex footprint', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
    )..round = 2;
    final origin = HexEngagementRules.globalHexAt(1, 3);
    final primary = HexEngagementRules.globalHexAt(1, 4);
    final duwende = unit('maya-duwende', 'player_a', 'duwende', origin);
    match.activeBeings.add(duwende);
    match.setBeingExactHex(duwende.instanceId, origin);

    final affected = match.punsoAffectedHexes(
      duwende: duwende,
      targetHex: primary,
    );
    expect(affected, hasLength(3));
    expect(affected, contains(primary));
    expect(affected, isNot(contains(origin)));
    for (final side in affected.where((hex) => hex != primary)) {
      expect(HexEngagementRules.adjacentHexes(primary), contains(side));
    }
  });

  test('Punso denies affected enemies next MOVE but not ATTACK', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
    )..round = 2;
    final origin = HexEngagementRules.globalHexAt(1, 3);
    final primary = HexEngagementRules.globalHexAt(1, 4);
    final duwende = unit('maya-duwende', 'player_a', 'duwende', origin);
    match.activeBeings.add(duwende);
    match.setBeingExactHex(duwende.instanceId, origin);
    final affected = match.punsoAffectedHexes(
      duwende: duwende,
      targetHex: primary,
    );
    var index = 0;
    final enemies = <BattleBeingInstance>[];
    for (final hex in affected) {
      final enemy = unit('diego-$index', 'player_b', 'aswang', hex);
      enemies.add(enemy);
      match.activeBeings.add(enemy);
      match.setBeingExactHex(enemy.instanceId, hex);
      index += 1;
    }
    match.selectBattleBeing(duwende);
    match.selectAttack(combatProfileFor('duwende').attacks.firstWhere(
      (attack) => attack.id == 'duwende_earth_ripple',
    ));
    match.selectTargetHex(primary);

    final result = match.resolveSelectedAoe(attackerGlobalHex: origin);

    expect(result.ok, isTrue);
    expect(result.message, contains('3 MOVE DENIED'));
    for (final enemy in enemies) {
      expect(match.isMovementDisabled(enemy.instanceId), isTrue);
      expect(match.isAttackDisabled(enemy.instanceId), isFalse);
      expect(
        match.activeBeings
            .firstWhere((being) => being.instanceId == enemy.instanceId)
            .hp,
        combatProfileFor('aswang').maxHp,
      );
    }
    expect(match.isPunsoOnCooldown(duwende.instanceId), isTrue);
    match.round = 4;
    expect(match.isPunsoOnCooldown(duwende.instanceId), isFalse);
  });
}
