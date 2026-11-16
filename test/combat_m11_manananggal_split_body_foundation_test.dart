import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/personalized_combat_foundation.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main() {
  test('lower body takes rounded-up fifty-percent additional shared damage', () {
    const state = ManananggalSplitBodyState(
      linkId: 'split-1', ownerId: 'player_a',
      upperInstanceId: 'upper-1', lowerInstanceId: 'lower-1',
      sharedHp: 100, maxHp: 100,
    );
    expect(state.takeDamage(25, ManananggalBodyPart.upper).sharedHp, 75);
    expect(state.takeDamage(25, ManananggalBodyPart.lower).sharedHp, 62);
  });

  test('only upper body moves and its allowance is three', () {
    final match = DulaMatchController();
    expect(match.canManananggalBodyMove(ManananggalBodyPart.upper), isTrue);
    expect(match.manananggalMoveAllowance(ManananggalBodyPart.upper), 3);
    expect(match.canManananggalBodyMove(ManananggalBodyPart.lower), isFalse);
    expect(match.manananggalMoveAllowance(ManananggalBodyPart.lower), 0);
  });

  test('upper spawn is adjacent, empty and biased toward Court center', () {
    final match = DulaMatchController(
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
    );
    final lower = HexEngagementRules.globalHexAt(1, 1);
    final upper = match.manananggalUpperSpawnHex(
      ownerId: 'player_a', lowerHex: lower, occupiedHexes: <int>{lower},
    );
    expect(upper, isNotNull);
    expect(HexEngagementRules.distance(lower, upper!), 1);
    expect(HexEngagementRules.coordinates(upper).$2, greaterThan(1));
  });

  test('split identity and shared HP survive synchronized snapshot', () {
    final match = DulaMatchController();
    const state = ManananggalSplitBodyState(
      linkId: 'split-1', ownerId: 'player_a',
      upperInstanceId: 'upper-1', lowerInstanceId: 'lower-1',
      sharedHp: 73, maxHp: 100,
    );
    match.manananggalSplitBodies[state.linkId] = state;
    final restored = DulaMatchSnapshotCodec.decode(
      DulaMatchSnapshotCodec.encode(match),
    );
    expect(restored.manananggalSplitBodies['split-1']!.sharedHp, 73);
    expect(restored.manananggalSplitBodies['split-1']!.lowerInstanceId, 'lower-1');
  });
}
