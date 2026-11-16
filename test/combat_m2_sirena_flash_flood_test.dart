import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/personalized_combat_foundation.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

BattleBeingInstance unit({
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
    maxHp: hp,
  );
}

void main() {
  test('COMBAT-M2 exposes Flash Flood as Sirena terrain control', () {
    final attack = combatProfileFor('sirena').attacks.firstWhere(
          (item) => item.id == 'sirena_water_lash',
        );
    expect(attack.name, 'Flash Flood');
    expect(attack.damage, 0);
    expect(attack.playerReach, isFalse);
    expect(attack.effectType.name, 'terrain');
    expect(attack.area.name, 'zone');
  });

  test('Court 15 Flash Flood creates seven Water hexes without damage', () {
    final attackerHex = HexEngagementRules.globalHexAt(1, 3);
    final primaryHex = HexEngagementRules.globalHexAt(1, 4);
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
    )..round = 2;
    final sirena = unit(
      id: 'maya-sirena',
      owner: 'player_a',
      beingId: 'sirena',
      hex: attackerHex,
      hp: 85,
    );
    final target = unit(
      id: 'diego-aswang',
      owner: 'player_b',
      beingId: 'aswang',
      hex: primaryHex,
      hp: 125,
    );
    match.activeBeings.addAll(<BattleBeingInstance>[sirena, target]);
    match.setBeingExactHex(sirena.instanceId, attackerHex);
    match.setBeingExactHex(target.instanceId, primaryHex);
    match.selectBattleBeing(sirena);
    match.selectAttack(combatProfileFor('sirena').attacks.firstWhere(
          (item) => item.id == 'sirena_water_lash',
        ));
    match.selectTargetHex(primaryHex);

    expect(match.selectedAoeAffectedHexes, hasLength(7));
    expect(match.resolveSelectedAoe(attackerGlobalHex: attackerHex).ok, isTrue);
    expect(match.temporaryWaterHexes, hasLength(7));
    expect(match.temporaryWaterHexes, contains(attackerHex));
    expect(match.affinitiesAtHex(attackerHex), contains(AffinityType.water));
    expect(match.isSirenaWaterTravelActive(sirena), isTrue);
    expect(
      match.activeBeings
          .firstWhere((being) => being.instanceId == target.instanceId)
          .hp,
      125,
    );
    match.selectBattleBeing(sirena);
    match.selectAttack(combatProfileFor('sirena').attacks.firstWhere(
          (item) => item.id == 'sirena_water_lash',
        ));
    expect(match.isLegalTargetHex(primaryHex), isFalse);
  });

  test('Flash Flood cannot be spammed and expires after two transitions', () {
    final match = DulaMatchController();
    match.temporaryTerrainEffects.add(
      const TemporaryTerrainEffect(
        effectId: 'maya-sirena:flash_flood',
        kind: TemporaryTerrainKind.flashFloodWater,
        sourceInstanceId: 'maya-sirena',
        ownerId: 'player_a',
        hexes: <int>{6, 7, 8, 9, 10, 11, 12},
        expiryClock: CombatExpiryClock.roundTransition,
        remainingTicks: 2,
      ),
    );

    expect(match.hasActiveFlashFlood('maya-sirena'), isTrue);
    match.advanceTemporaryTerrainForNewRound();
    expect(match.temporaryTerrainEffects.single.remainingTicks, 1);
    match.advanceTemporaryTerrainForNewRound();
    expect(match.hasActiveFlashFlood('maya-sirena'), isFalse);
    expect(match.temporaryWaterHexes, isEmpty);
  });

  test('Flash Flood survives Local Dula snapshot synchronization', () {
    final match = DulaMatchController();
    match.temporaryTerrainEffects.add(
      const TemporaryTerrainEffect(
        effectId: 'maya-sirena:flash_flood',
        kind: TemporaryTerrainKind.flashFloodWater,
        sourceInstanceId: 'maya-sirena',
        ownerId: 'player_a',
        hexes: <int>{6, 7, 8, 9, 10, 11, 12},
        expiryClock: CombatExpiryClock.roundTransition,
        remainingTicks: 2,
      ),
    );

    final restored = DulaMatchSnapshotCodec.decode(
      DulaMatchSnapshotCodec.encode(match),
    );
    expect(restored.temporaryTerrainEffects, hasLength(1));
    expect(restored.temporaryWaterHexes, <int>{6, 7, 8, 9, 10, 11, 12});
    expect(restored.temporaryTerrainEffects.single.remainingTicks, 2);
  });
}
