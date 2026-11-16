import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

void main() {
  BattleBeingInstance unit({
    required String id,
    required String owner,
    required String beingId,
    required int zone,
    required int hp,
  }) {
    final being = prototypeBeings.firstWhere((item) => item.id == beingId);
    return BattleBeingInstance(
      instanceId: id,
      ownerId: owner,
      being: being,
      zoneIndex: zone,
      hp: hp,
      maxHp: combatProfileFor(beingId).maxHp,
    );
  }

  test('Pitik-Bato deals exactly 22 from Village or Forest', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment)
      ..round = 2;
    final affinityZone = match.courtDefinition.zones.indexWhere(
      (zone) => zone.effectiveAffinities.contains(AffinityType.village),
    );
    final duwende = unit(
      id: 'maya-duwende',
      owner: 'player_a',
      beingId: 'duwende',
      zone: affinityZone,
      hp: 105,
    );
    final target = unit(
      id: 'diego-aswang',
      owner: 'player_b',
      beingId: 'aswang',
      zone: affinityZone,
      hp: 100,
    );
    final pitik = combatProfileFor('duwende').attacks.firstWhere(
      (attack) => attack.id == 'duwende_stone_toss',
    );
    match.activeBeings.addAll(<BattleBeingInstance>[duwende, target]);
    match.selectBattleBeing(duwende);
    match.selectAttack(pitik);
    match.selectBattleBeing(target);

    final result = match.attackSelectedTarget();

    expect(result.ok, isTrue);
    expect(result.message, contains('22 damage'));
    expect(result.message, contains('VILLAGE/FOREST +6 DAMAGE'));
    expect(
      match.activeBeings
          .firstWhere((being) => being.instanceId == target.instanceId)
          .hp,
      78,
    );
  });

  test('Pitik-Bato affinity bonus is one fixed +6 and never stacks', () {
    final match = DulaMatchController();
    final dualZone = match.courtDefinition.zones.indexWhere((zone) {
      final affinities = zone.effectiveAffinities;
      return affinities.contains(AffinityType.village) &&
          affinities.contains(AffinityType.forest);
    });
    final singleZone = match.courtDefinition.zones.indexWhere((zone) {
      final affinities = zone.effectiveAffinities;
      return affinities.contains(AffinityType.village) ||
          affinities.contains(AffinityType.forest);
    });
    final zone = dualZone >= 0 ? dualZone : singleZone;
    final duwende = unit(
      id: 'duwende-a',
      owner: 'player_a',
      beingId: 'duwende',
      zone: zone,
      hp: 105,
    );
    final target = unit(
      id: 'target-a',
      owner: 'player_b',
      beingId: 'kapre',
      zone: zone,
      hp: 150,
    );
    final pitik = combatProfileFor('duwende').attacks.first;
    expect(
      match.pitikBatoAffinityBonusFor(
        attacker: duwende,
        target: target,
        attack: pitik,
      ),
      6,
    );
  });
}
