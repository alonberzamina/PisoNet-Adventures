import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';
import 'package:pisonet_adventures/features/dula/domain/personalized_combat_foundation.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_lan_session.dart';

void main() {
  test('COMBAT-M1 enables Being elimination for every tray format', () {
    expect(
      LocalDulaTrayFormat.values.every(
        (format) => format.usesBeingElimination,
      ),
      isTrue,
    );
    expect(DulaMatchController().beingEliminationVictoryEnabled, isTrue);
  });

  test('empty compatibility trays retain prototype Being reserves', () {
    final match = DulaMatchController();
    expect(match.hasUnusedBeingReserve('player_a'), isTrue);
    expect(match.hasUnusedBeingReserve('player_b'), isTrue);
    expect(match.evaluateBeingEliminationVictory(), isFalse);
    expect(match.matchOver, isFalse);
  });

  test('a surviving non-Player-attacker preserves the elimination path', () {
    final match = DulaMatchController(
      playerABeingTrayQuantities: const <String, int>{'kapre': 1},
      playerBBeingTrayQuantities: const <String, int>{'sirena': 1},
    );
    expect(match.mustSummonAtNextLegalOpportunity('player_a'), isTrue);
    expect(match.isBeingForceEliminated('player_a'), isFalse);
    expect(match.evaluateBeingEliminationVictory(), isFalse);
  });

  test('utility reserves do not prevent Being elimination', () {
    final match = DulaMatchController(
      playerABeingTrayQuantities: const <String, int>{'kapre': 1},
      playerBBeingTrayQuantities: const <String, int>{'sirena': 1},
      playerBTrapTrayQuantities: const <String, int>{'snare_wire': 2},
      playerBPowerTrayQuantities: const <String, int>{'ipo_ipo': 1},
    );
    match.playerBBeingCopiesUsed['sirena'] = 1;
    expect(match.evaluateBeingEliminationVictory(), isTrue);
    expect(match.winnerPlayerId, 'player_a');
  });

  test('simultaneous complete force exhaustion is a draw', () {
    final match = DulaMatchController(
      playerABeingTrayQuantities: const <String, int>{'kapre': 1},
      playerBBeingTrayQuantities: const <String, int>{'sirena': 1},
    );
    match.playerABeingCopiesUsed['kapre'] = 1;
    match.playerBBeingCopiesUsed['sirena'] = 1;
    expect(match.evaluateBeingEliminationVictory(), isTrue);
    expect(match.winnerPlayerId, 'draw');
  });

  test('a defeating attack evaluates force elimination immediately', () {
    final aswang = prototypeBeings.firstWhere((being) => being.id == 'aswang');
    final sirena = prototypeBeings.firstWhere((being) => being.id == 'sirena');
    final match = DulaMatchController(
      playerABeingTrayQuantities: const <String, int>{'aswang': 1},
      playerBBeingTrayQuantities: const <String, int>{'sirena': 1},
    )..round = 2;
    final attacker = BattleBeingInstance(
      instanceId: 'maya-aswang',
      ownerId: 'player_a',
      being: aswang,
      zoneIndex: 1,
      hp: 125,
      maxHp: 125,
    );
    final target = BattleBeingInstance(
      instanceId: 'diego-sirena',
      ownerId: 'player_b',
      being: sirena,
      zoneIndex: 1,
      hp: 1,
      maxHp: 85,
    );
    match.playerABeingCopiesUsed['aswang'] = 1;
    match.playerBBeingCopiesUsed['sirena'] = 1;
    match.activeBeings.addAll(<BattleBeingInstance>[attacker, target]);
    match.selectBattleBeing(attacker);
    match.selectAttack(match.selectedCombatProfile!.basicAttack);
    match.selectBattleBeing(target);

    expect(
      match.attackSelectedTarget(exactHexRangeValidated: true).ok,
      isTrue,
    );
    expect(match.matchOver, isTrue);
    expect(match.winnerPlayerId, 'player_a');
  });

  test('legacy snapshots without the flag migrate to universal elimination', () {
    final original = DulaMatchController(
      playerABeingTrayQuantities: const <String, int>{'kapre': 1},
      playerBBeingTrayQuantities: const <String, int>{'sirena': 1},
    );
    final snapshot = DulaMatchSnapshotCodec.encode(original)
      ..remove('beingEliminationVictoryEnabled');
    final restored = DulaMatchSnapshotCodec.decode(snapshot);
    expect(restored.beingEliminationVictoryEnabled, isTrue);
  });

  test('status and temporary terrain contracts survive serialization', () {
    const status = PersonalizedCombatStatus(
      kind: PersonalizedCombatStatusKind.nakalinis,
      sourceInstanceId: 'maya-tiyanak',
      targetInstanceId: 'diego-kapre',
      expiryClock: CombatExpiryClock.targetTurnEnd,
      remainingTicks: 1,
    );
    const terrain = TemporaryTerrainEffect(
      effectId: 'maya-sirena-flood-1',
      kind: TemporaryTerrainKind.flashFloodWater,
      sourceInstanceId: 'maya-sirena',
      ownerId: 'player_a',
      hexes: <int>{11, 12, 13},
      expiryClock: CombatExpiryClock.roundTransition,
      remainingTicks: 2,
    );
    final restoredStatus = PersonalizedCombatStatus.fromJson(status.toJson());
    final restoredTerrain = TemporaryTerrainEffect.fromJson(terrain.toJson());
    expect(restoredStatus.kind, PersonalizedCombatStatusKind.nakalinis);
    expect(restoredStatus.remainingTicks, 1);
    expect(restoredTerrain.kind, TemporaryTerrainKind.flashFloodWater);
    expect(restoredTerrain.hexes, <int>{11, 12, 13});
    expect(restoredTerrain.remainingTicks, 2);
  });

  test('COMBAT-M1 introduces no LUSOB action', () {
    final source = File(
      'lib/features/dula/domain/dula_match_controller.dart',
    ).readAsStringSync().toLowerCase();
    expect(source, isNot(contains('lusob')));
  });
}
