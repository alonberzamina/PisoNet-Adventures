import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

BattleBeingInstance manananggal(String id, String owner, int hex) {
  final being = prototypeBeings.firstWhere((item) => item.id == 'manananggal');
  final profile = combatProfileFor(being.id);
  return BattleBeingInstance(
    instanceId: id,
    ownerId: owner,
    being: being,
    zoneIndex: hex ~/ 6,
    hp: profile.maxHp,
    maxHp: profile.maxHp,
  );
}

void main() {
  test('engaged Manananggal uses standard one-hex Disengage', () {
    final origin = HexEngagementRules.globalHexAt(1, 4);
    final enemy = HexEngagementRules.globalHexAt(1, 5);
    final legal = HexEngagementRules.legalMovementHexes(
      beingId: 'manananggal',
      origin: origin,
      baseMove: 3,
      newlySummoned: false,
      occupiedHexes: <int>{enemy},
      enemyHexes: <int>{enemy},
    );

    expect(legal, isNotEmpty);
    expect(
      legal.every((hex) => HexEngagementRules.distance(origin, hex) == 1),
      isTrue,
    );
    expect(
      legal.every(
        (hex) => !HexEngagementRules.isEngagedAt(hex, <int>{enemy}),
      ),
      isTrue,
    );
  });

  test('unengaged Upper Body may use Move +3 to enter opponent Home', () {
    final origin = HexEngagementRules.globalHexAt(1, 6);
    final opponentHome = HexEngagementRules.globalHexAt(1, 9);
    final legal = HexEngagementRules.legalMovementHexes(
      beingId: 'manananggal',
      origin: origin,
      baseMove: 3,
      newlySummoned: false,
      occupiedHexes: const <int>{},
      enemyHexes: const <int>{},
    );

    expect(legal, contains(opponentHome));
  });

  test('Upper Body on opponent Home edge can attack Player with melee', () {
    final homeHex = HexEngagementRules.globalHexAt(1, 9);
    final upper = manananggal('maya-upper', 'player_a', homeHex);
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
    )..round = 2;
    match.activeBeings.add(upper);
    match.setBeingExactHex(upper.instanceId, homeHex);
    final melee = combatProfileFor('manananggal').attacks.firstWhere(
          (attack) => attack.range.name == 'melee' && attack.damage > 0,
        );

    expect(
      match.canBeingDirectlyAttackPlayer(
        attacker: upper,
        playerId: 'player_b',
        attack: melee,
        attackerGlobalHex: homeHex,
      ),
      isTrue,
    );
  });
}
