import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action_executor.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

void main() {
  const executor = DulaAiActionExecutor();

  test('AI-M3 executes a freshly legal summon through the real controller', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      beingTrayQuantities: const {'aswang': 1},
    );
    final hexes = <String, int>{};
    const action = DulaAiAction(
      kind: DulaAiActionKind.summon,
      beingId: 'aswang',
      destinationZone: 0,
      globalHex: 2,
    );
    final result = executor.execute(
      match: match,
      aiPlayerId: 'player_a',
      expectedTurnSequence: match.turnSequence,
      action: action,
      beingHexByInstance: hexes,
    );

    expect(result.ok, isTrue);
    expect(match.activeBeings, hasLength(1));
    expect(hexes[result.spawnedInstanceId], 2);
    expect(match.playerAAllanEnergy, 3 - prototypeBeings
        .firstWhere((being) => being.id == 'aswang').chargeCost);
  });

  test('AI-M3 executes move, attack, and end turn through match legality', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment)
      ..round = 2;
    final aswang = prototypeBeings.firstWhere((being) => being.id == 'aswang');
    final duwende = prototypeBeings.firstWhere((being) => being.id == 'duwende');
    final aswangProfile = combatProfileFor('aswang');
    final duwendeProfile = combatProfileFor('duwende');
    match.activeBeings.addAll([
      BattleBeingInstance(instanceId: 'ai_aswang', ownerId: 'player_a',
          being: aswang, zoneIndex: 1, hp: aswangProfile.maxHp,
          maxHp: aswangProfile.maxHp),
      BattleBeingInstance(instanceId: 'human_duwende', ownerId: 'player_b',
          being: duwende, zoneIndex: 2, hp: duwendeProfile.maxHp,
          maxHp: duwendeProfile.maxHp),
    ]);
    final hexes = <String, int>{'ai_aswang': 7, 'human_duwende': 14};

    final move = executor.execute(
      match: match,
      aiPlayerId: 'player_a',
      expectedTurnSequence: match.turnSequence,
      action: const DulaAiAction(
        kind: DulaAiActionKind.move,
        actorInstanceId: 'ai_aswang',
        destinationZone: 2,
        globalHex: 12,
      ),
      beingHexByInstance: hexes,
    );
    expect(move.ok, isTrue);
    expect(hexes['ai_aswang']! ~/ 6, 2);

    final claw = aswangProfile.attacks.firstWhere((attack) =>
        attack.id == 'aswang_claw');
    final beforeHp = match.activeBeings
        .firstWhere((being) => being.instanceId == 'human_duwende').hp;
    final attack = executor.execute(
      match: match,
      aiPlayerId: 'player_a',
      expectedTurnSequence: match.turnSequence,
      action: DulaAiAction(
        kind: DulaAiActionKind.attackBeing,
        actorInstanceId: 'ai_aswang',
        attackId: claw.id,
        targetInstanceId: 'human_duwende',
      ),
      beingHexByInstance: hexes,
    );
    expect(attack.ok, isTrue);
    expect(attack.damageByInstanceId['human_duwende'], claw.damage);
    expect(match.activeBeings
        .firstWhere((being) => being.instanceId == 'human_duwende').hp,
        lessThan(beforeHp));

    final end = executor.execute(
      match: match,
      aiPlayerId: 'player_a',
      expectedTurnSequence: match.turnSequence,
      action: const DulaAiAction(kind: DulaAiActionKind.endTurn),
      beingHexByInstance: hexes,
    );
    expect(end.ok, isTrue);
    expect(match.currentPlayerId, 'player_b');
  });

  test('AI-M3 rejects stale, forged, off-turn, and post-victory actions', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      beingTrayQuantities: const {'aswang': 1},
    );
    final hexes = <String, int>{};
    const summon = DulaAiAction(
      kind: DulaAiActionKind.summon,
      beingId: 'aswang',
      destinationZone: 0,
      globalHex: 1,
    );

    expect(executor.execute(match: match, aiPlayerId: 'player_a',
      expectedTurnSequence: 999, action: summon,
      beingHexByInstance: hexes).stale, isTrue);
    expect(executor.execute(match: match, aiPlayerId: 'player_b',
      expectedTurnSequence: match.turnSequence, action: summon,
      beingHexByInstance: hexes).stale, isTrue);
    const forged = DulaAiAction(
      kind: DulaAiActionKind.summon,
      beingId: 'aswang',
      destinationZone: 4,
      globalHex: 25,
    );
    expect(executor.execute(match: match, aiPlayerId: 'player_a',
      expectedTurnSequence: match.turnSequence, action: forged,
      beingHexByInstance: hexes).stale, isTrue);
    match.matchOver = true;
    expect(executor.execute(match: match, aiPlayerId: 'player_a',
      expectedTurnSequence: match.turnSequence, action: summon,
      beingHexByInstance: hexes).stale, isTrue);
    expect(match.activeBeings, isEmpty);
  });
}
