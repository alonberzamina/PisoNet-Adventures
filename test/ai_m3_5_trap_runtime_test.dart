import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/core/models/trap_coin.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/data/prototype_traps.dart';
import 'package:pisonet_adventures/features/dula/ai/baguhan_dula_ai_controller.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action_executor.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_state.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_legal_action_enumerator.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

void main() {
  const enumerator = DulaLegalActionEnumerator();
  const executor = DulaAiActionExecutor();

  test('AI-M3.5 AI deploys only on a legal unoccupied exact hex', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      trapTrayQuantities: const {'snare_wire': 1},
    );
    final hexes = <String, int>{'occupied_marker': 0};
    final legal = enumerator.enumerate(
      match: match,
      playerId: 'player_a',
      occupiedHexes: hexes.values.toSet(),
      courtHexes: List<int>.generate(30, (index) => index),
    );
    final deployments = legal
        .where((action) => action.kind == DulaAiActionKind.deployTrap)
        .toList(growable: false);

    expect(deployments, isNotEmpty);
    expect(deployments.any((action) => action.globalHex == 0), isFalse);
    final action = deployments.first;
    final result = executor.execute(
      match: match,
      aiPlayerId: 'player_a',
      expectedTurnSequence: match.turnSequence,
      action: action,
      beingHexByInstance: hexes,
    );

    expect(result.ok, isTrue);
    expect(match.deployedTraps, hasLength(1));
    expect(match.deployedTraps.single.ownerId, 'player_a');
    expect(match.deployedTraps.single.trap.id, 'snare_wire');
    expect(match.deployedTraps.single.globalHex, action.globalHex);
  });

  DulaMatchController pendingLegacyTrap() {
    final match = DulaMatchController();
    final aswang = prototypeBeings.firstWhere((being) => being.id == 'aswang');
    final profile = combatProfileFor('aswang');
    final entering = BattleBeingInstance(
      instanceId: 'human_entering',
      ownerId: 'player_a',
      being: aswang,
      zoneIndex: 1,
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );
    final ipoIpo = prototypeTraps.firstWhere((trap) => trap.id == 'ipo_ipo');
    match.activeBeings.add(entering);
    match.deployedTraps.add(DeployedTrapInstance(
      instanceId: 'ai_legacy_ipo_ipo',
      ownerId: 'player_b',
      trap: ipoIpo,
      zoneIndex: 1,
      globalHex: 8,
    ));
    expect(match.exactHexEntryTriggersTrap(entering, 8), isTrue);
    expect(match.hasPendingManualDeployedTrap, isTrue);
    return match;
  }

  test('AI-M3.5 AI may activate its pending manual Trap off-turn', () async {
    final match = pendingLegacyTrap();
    final legal = enumerator.enumerate(match: match, playerId: 'player_b');
    final state = DulaAiStateView.fromMatch(
      match: match,
      viewerPlayerId: 'player_b',
    );
    final decision = await BaguhanDulaAiController(seed: 35).decide(
      state: state,
      legalActions: legal,
    );

    expect(decision, isNotNull);
    expect(decision!.action.kind, DulaAiActionKind.acceptTrap);
    final result = executor.execute(
      match: match,
      aiPlayerId: 'player_b',
      expectedTurnSequence: decision.turnSequence,
      action: decision.action,
      beingHexByInstance: <String, int>{'human_entering': 8},
    );

    expect(result.ok, isTrue);
    expect(match.hasPendingManualDeployedTrap, isFalse);
    expect(match.deployedTraps, isEmpty);
  });

  test('AI-M3.5 AI may hold a manual Trap and leave it deployed', () {
    final match = pendingLegacyTrap();
    final result = executor.execute(
      match: match,
      aiPlayerId: 'player_b',
      expectedTurnSequence: match.turnSequence,
      action: const DulaAiAction(kind: DulaAiActionKind.declineTrap),
      beingHexByInstance: <String, int>{'human_entering': 8},
    );

    expect(result.ok, isTrue);
    expect(match.hasPendingManualDeployedTrap, isFalse);
    expect(match.deployedTraps, hasLength(1));
  });
}
