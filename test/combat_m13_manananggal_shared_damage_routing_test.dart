import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/personalized_combat_foundation.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  test('both Manananggal figures display one shared HP pool', () {
    final match = DulaMatchController(
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
    );
    final being = prototypeBeings.firstWhere((item) => item.id == 'manananggal');
    final upper = BattleBeingInstance(
      instanceId: 'split-1',
      ownerId: 'player_a',
      being: being,
      zoneIndex: 1,
      hp: 100,
      maxHp: 100,
    );
    final lower = BattleBeingInstance(
      instanceId: 'split-1:lower',
      ownerId: 'player_a',
      being: being,
      zoneIndex: 1,
      hp: 100,
      maxHp: 100,
    );
    match.activeBeings.addAll(<BattleBeingInstance>[upper, lower]);
    match.manananggalSplitBodies['split-1'] = const ManananggalSplitBodyState(
      linkId: 'split-1',
      ownerId: 'player_a',
      upperInstanceId: 'split-1',
      lowerInstanceId: 'split-1:lower',
      sharedHp: 100,
      maxHp: 100,
    );

    expect(
      match.applyDamageToBeingAtIndex(targetIndex: 1, baseDamage: 20),
      30,
    );
    expect(match.activeBeings.map((item) => item.hp), everyElement(70));
    expect(match.manananggalSplitBodies['split-1']!.sharedHp, 70);

    expect(
      match.applyDamageToBeingAtIndex(targetIndex: 0, baseDamage: 20),
      20,
    );
    expect(match.activeBeings.map((item) => item.hp), everyElement(50));
    expect(match.manananggalSplitBodies['split-1']!.sharedHp, 50);
  });

  test('defeating either body defeats and releases both figures', () {
    final match = DulaMatchController(
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
    );
    final being = prototypeBeings.firstWhere((item) => item.id == 'manananggal');
    match.activeBeings.addAll(<BattleBeingInstance>[
      BattleBeingInstance(
        instanceId: 'split-2',
        ownerId: 'player_b',
        being: being,
        zoneIndex: 2,
        hp: 40,
        maxHp: 100,
      ),
      BattleBeingInstance(
        instanceId: 'split-2:lower',
        ownerId: 'player_b',
        being: being,
        zoneIndex: 2,
        hp: 40,
        maxHp: 100,
      ),
    ]);
    match.manananggalSplitBodies['split-2'] = const ManananggalSplitBodyState(
      linkId: 'split-2',
      ownerId: 'player_b',
      upperInstanceId: 'split-2',
      lowerInstanceId: 'split-2:lower',
      sharedHp: 40,
      maxHp: 100,
    );
    match.setBeingExactHex('split-2', 8);
    match.setBeingExactHex('split-2:lower', 9);

    expect(
      match.applyDamageToBeingAtIndex(targetIndex: 1, baseDamage: 30),
      40,
    );
    match.releaseDefeatedBeingHexes();

    expect(match.activeBeings.map((item) => item.isDefeated), everyElement(isTrue));
    expect(match.exactHexByBeingInstance, isNot(contains('split-2')));
    expect(match.exactHexByBeingInstance, isNot(contains('split-2:lower')));
  });
}
