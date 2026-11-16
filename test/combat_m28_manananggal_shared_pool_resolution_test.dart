import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/personalized_combat_foundation.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  BattleBeingInstance unit(String id, String owner, String beingId, int hex,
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

  DulaMatchController match() => DulaMatchController(
        ruleset: DulaRuleset.allanDeployment,
        courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
      )..round = 2;

  void addSplit(
    DulaMatchController battle, {
    required int upperHex,
    required int lowerHex,
    int hp = 100,
  }) {
    final upper = unit('split', 'player_b', 'manananggal', upperHex, hp: hp);
    final lower = unit(
      'split:lower',
      'player_b',
      'manananggal',
      lowerHex,
      hp: hp,
    );
    battle.activeBeings.addAll(<BattleBeingInstance>[upper, lower]);
    battle.setBeingExactHex(upper.instanceId, upperHex);
    battle.setBeingExactHex(lower.instanceId, lowerHex);
    battle.manananggalSplitBodies['split'] = ManananggalSplitBodyState(
      linkId: 'split',
      ownerId: 'player_b',
      upperInstanceId: upper.instanceId,
      lowerInstanceId: lower.instanceId,
      sharedHp: hp,
      maxHp: 100,
    );
  }

  test('Hampas hits a remote-upper split pool exactly once for 32', () {
    final battle = match();
    final kapreHex = HexEngagementRules.globalHexAt(1, 4);
    final targetHex = HexEngagementRules.globalHexAt(1, 5);
    final kapre = unit('kapre', 'player_a', 'kapre', kapreHex);
    battle.activeBeings.add(kapre);
    battle.setBeingExactHex(kapre.instanceId, kapreHex);
    addSplit(battle, upperHex: targetHex, lowerHex: 29);
    battle.selectBattleBeing(kapre);
    battle.selectAttack(combatProfileFor('kapre').attacks.firstWhere(
      (attack) => attack.id == 'kapre_heavy_strike',
    ));
    battle.selectTargetHex(targetHex);

    expect(battle.resolveSelectedAoe().ok, isTrue);
    expect(battle.manananggalSplitBodies['split']!.sharedHp, 68);
    expect(
      battle.activeBeings
          .where((being) => being.being.id == 'manananggal')
          .map((being) => being.hp),
      everyElement(68),
    );
  });

  test('AOE covering both parts uses lower vulnerability once, not twice', () {
    final battle = match();
    final kapreHex = HexEngagementRules.globalHexAt(1, 4);
    final targetHex = HexEngagementRules.globalHexAt(1, 5);
    final footprint = <int>{
      targetHex,
      ...HexEngagementRules.adjacentHexes(kapreHex).toSet().intersection(
        HexEngagementRules.adjacentHexes(targetHex).toSet(),
      ),
    };
    final lowerHex = footprint.firstWhere((hex) => hex != targetHex);
    final kapre = unit('kapre', 'player_a', 'kapre', kapreHex);
    battle.activeBeings.add(kapre);
    battle.setBeingExactHex(kapre.instanceId, kapreHex);
    addSplit(battle, upperHex: targetHex, lowerHex: lowerHex);
    battle.selectBattleBeing(kapre);
    battle.selectAttack(combatProfileFor('kapre').attacks.firstWhere(
      (attack) => attack.id == 'kapre_heavy_strike',
    ));
    battle.selectTargetHex(targetHex);

    expect(battle.resolveSelectedAoe().ok, isTrue);
    expect(battle.manananggalSplitBodies['split']!.sharedHp, 52);
  });

  test('Village affinity heals the shared pool once and syncs both parts', () {
    final battle = match()..currentPlayerId = 'player_a';
    addSplit(battle, upperHex: 3, lowerHex: 29, hp: 50);

    expect(battle.passAction().ok, isTrue);
    expect(battle.passAction().ok, isTrue);

    expect(battle.manananggalSplitBodies['split']!.sharedHp, 58);
    expect(
      battle.activeBeings
          .where((being) => being.being.id == 'manananggal')
          .map((being) => being.hp),
      everyElement(58),
    );
    expect(battle.lastZoneAffinityHeals, hasLength(1));
    expect(battle.lastZoneAffinityHeals['split'], 8);
  });
}
