import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_engine.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';
import 'package:pisonet_adventures/features/dula/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';
import 'package:pisonet_adventures/features/dula/domain/personalized_combat_foundation.dart';

void main() {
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

  DulaMatchController court15() => DulaMatchController(
        ruleset: DulaRuleset.allanDeployment,
        courtDefinition: BibayCourtManifest.byId(HexEngagementRules.courtId),
      )..round = 2;

  test('Balat-Kayo locks voluntary actions and has R+2 cooldown', () {
    final match = court15();
    final hex = HexEngagementRules.globalHexAt(1, 3);
    final aswang = unit('maya-aswang', 'player_a', 'aswang', hex);
    match.activeBeings.add(aswang);
    match.setBeingExactHex(aswang.instanceId, hex);
    match.selectBattleBeing(aswang);
    match.selectAttack(combatProfileFor('aswang').attacks.firstWhere(
      (attack) => attack.id == 'aswang_balat_kayo',
    ));

    expect(match.activateBalatKayo().ok, isTrue);
    expect(match.isBalatKayoActive(aswang.instanceId), isTrue);
    expect(match.hasMovedThisRound(aswang.instanceId), isTrue);
    expect(match.hasAttackedThisRound(aswang.instanceId), isTrue);
    expect(match.isMovementDisabled(aswang.instanceId), isTrue);
    expect(match.isBalatKayoOnCooldown(aswang.instanceId), isTrue);
    match.round = 4;
    expect(match.isBalatKayoOnCooldown(aswang.instanceId), isFalse);
  });

  test('direct attacks are blocked but Luring Song may pull disguise', () {
    final match = court15();
    final aswangHex = HexEngagementRules.globalHexAt(1, 3);
    final enemyHex = HexEngagementRules.globalHexAt(1, 5);
    final aswang = unit('maya-aswang', 'player_a', 'aswang', aswangHex);
    final sirena = unit('diego-sirena', 'player_b', 'sirena', enemyHex);
    match.activeBeings.addAll(<BattleBeingInstance>[aswang, sirena]);
    match.setBeingExactHex(aswang.instanceId, aswangHex);
    match.setBeingExactHex(sirena.instanceId, enemyHex);
    match.personalizedCombatStatuses.add(
      const PersonalizedCombatStatus(
        kind: PersonalizedCombatStatusKind.balatKayo,
        sourceInstanceId: 'maya-aswang',
        targetInstanceId: 'maya-aswang',
        expiryClock: CombatExpiryClock.sourceTurnStart,
        remainingTicks: 1,
      ),
    );
    match.currentPlayerId = 'player_b';
    match.selectBattleBeing(sirena);
    match.selectAttack(combatProfileFor('sirena').attacks.firstWhere(
      (attack) => attack.id == 'sirena_claw',
    ));
    expect(match.isLegalTarget(aswang), isFalse);
    match.selectAttack(combatProfileFor('sirena').attacks.firstWhere(
      (attack) => attack.id == 'sirena_luring_song',
    ));
    expect(match.isLegalTarget(aswang), isTrue);
  });

  test('Flash Flood reveals Balat-Kayo without refund and state syncs', () {
    final match = court15();
    final aswangHex = HexEngagementRules.globalHexAt(1, 4);
    final sirenaHex = HexEngagementRules.globalHexAt(1, 2);
    final aswang = unit('diego-aswang', 'player_b', 'aswang', aswangHex);
    final sirena = unit('maya-sirena', 'player_a', 'sirena', sirenaHex);
    match.activeBeings.addAll(<BattleBeingInstance>[sirena, aswang]);
    match.setBeingExactHex(sirena.instanceId, sirenaHex);
    match.setBeingExactHex(aswang.instanceId, aswangHex);
    match.personalizedCombatStatuses.add(
      const PersonalizedCombatStatus(
        kind: PersonalizedCombatStatusKind.balatKayo,
        sourceInstanceId: 'diego-aswang',
        targetInstanceId: 'diego-aswang',
        expiryClock: CombatExpiryClock.sourceTurnStart,
        remainingTicks: 1,
      ),
    );
    match.balatKayoLastUsedRoundByBeing[aswang.instanceId] = 2;
    match.lastMovedRoundByBeing[aswang.instanceId] = 2;
    match.lastAttackedRoundByBeing[aswang.instanceId] = 2;
    match.selectBattleBeing(sirena);
    match.selectAttack(combatProfileFor('sirena').attacks.firstWhere(
      (attack) => attack.id == 'sirena_water_lash',
    ));
    match.selectTargetHex(aswangHex);

    expect(match.resolveSelectedAoe(attackerGlobalHex: sirenaHex).ok, isTrue);
    expect(match.isBalatKayoActive(aswang.instanceId), isFalse);
    expect(match.hasMovedThisRound(aswang.instanceId), isTrue);
    expect(match.hasAttackedThisRound(aswang.instanceId), isTrue);

    final restored = DulaMatchSnapshotCodec.decode(
      DulaMatchSnapshotCodec.encode(match),
    );
    expect(restored.balatKayoLastUsedRoundByBeing[aswang.instanceId], 2);
  });

  test('Diego disguise survives Maya turn and expires at Diego turn start', () {
    final match = court15()
      ..currentPlayerId = 'player_b'
      ..playerAActions = DulaEngine.maxActionsPerPlayerPerRound - 1
      ..playerBActions = DulaEngine.maxActionsPerPlayerPerRound - 2;
    final hex = HexEngagementRules.globalHexAt(1, 3);
    final aswang = unit('diego-aswang', 'player_b', 'aswang', hex);
    match.activeBeings.add(aswang);
    match.setBeingExactHex(aswang.instanceId, hex);
    match.selectBattleBeing(aswang);
    match.selectAttack(combatProfileFor('aswang').attacks.firstWhere(
      (attack) => attack.id == 'aswang_balat_kayo',
    ));

    expect(match.activateBalatKayo().ok, isTrue);
    expect(match.passAction().ok, isTrue);
    expect(match.currentPlayerId, 'player_a');
    expect(match.isBalatKayoActive(aswang.instanceId), isTrue);

    expect(match.passAction().ok, isTrue);
    expect(match.currentPlayerId, 'player_b');
    expect(match.isBalatKayoActive(aswang.instanceId), isFalse);
  });

  test('Balat-Kayo and Flash Flood return specific unavailable feedback', () {
    final match = court15();
    final aswangHex = HexEngagementRules.globalHexAt(1, 3);
    final sirenaHex = HexEngagementRules.globalHexAt(1, 4);
    final aswang = unit('maya-aswang', 'player_a', 'aswang', aswangHex);
    final sirena = unit('maya-sirena', 'player_a', 'sirena', sirenaHex);
    match.activeBeings.addAll(<BattleBeingInstance>[aswang, sirena]);
    match.setBeingExactHex(aswang.instanceId, aswangHex);
    match.setBeingExactHex(sirena.instanceId, sirenaHex);
    match.lastMovedRoundByBeing[aswang.instanceId] = match.round;
    expect(
      match.balatKayoUnavailableMessage(aswang),
      'BALAT-KAYO — CANNOT USE AFTER MOVING',
    );
    match.temporaryTerrainEffects.add(TemporaryTerrainEffect(
      effectId: 'maya-sirena:flash_flood',
      kind: TemporaryTerrainKind.flashFloodWater,
      sourceInstanceId: sirena.instanceId,
      ownerId: sirena.ownerId,
      hexes: <int>{sirenaHex},
      expiryClock: CombatExpiryClock.roundTransition,
      remainingTicks: 2,
    ));
    expect(
      match.flashFloodUnavailableMessage(sirena),
      'FLASH FLOOD — ALREADY ACTIVE',
    );
  });
}
