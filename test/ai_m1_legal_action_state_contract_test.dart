import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/battle_being_instance.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';
import 'package:pisonet_adventures/data/prototype_traps.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_state.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_legal_action_enumerator.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

void main() {
  test('AI-M1 fixed seed produces an identical deterministic sequence', () {
    final first = DulaAiRandom(1051);
    final second = DulaAiRandom(1051);
    expect(
      List<int>.generate(12, (_) => first.nextInt(97)),
      List<int>.generate(12, (_) => second.nextInt(97)),
    );
  });

  test('AI-M1 state view hides unrevealed enemy Trap information', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      trapTrayQuantities: const {'snare_wire': 2},
    );
    final snare = prototypeTraps.firstWhere((trap) => trap.id == 'snare_wire');
    expect(match.deployTrap(
      playerId: 'player_a', trap: snare, zoneIndex: 0, globalHex: 0,
    ).ok, isTrue);
    expect(match.deployTrap(
      playerId: 'player_b', trap: snare, zoneIndex: 4, globalHex: 24,
    ).ok, isTrue);

    final hidden = DulaAiStateView.fromMatch(
      match: match, viewerPlayerId: 'player_b',
    );
    expect(hidden.visibleTraps.map((trap) => trap.instanceId),
        isNot(contains(match.deployedTraps.first.instanceId)));
    expect(hidden.visibleTraps, hasLength(1));

    final revealed = DulaAiStateView.fromMatch(
      match: match,
      viewerPlayerId: 'player_b',
      revealedEnemyTrapInstanceIds: {match.deployedTraps.first.instanceId},
    );
    expect(revealed.visibleTraps, hasLength(2));
  });

  test('AI-M1 enumerator is read-only, sorted, and only acts on its turn', () {
    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      beingTrayQuantities: const {'aswang': 1},
    );
    final beforeLog = List<String>.from(match.battleLog);
    final actions = const DulaLegalActionEnumerator().enumerate(
      match: match, playerId: 'player_a', courtHexes: List<int>.generate(30, (i) => i),
    );

    expect(actions, contains(const DulaAiAction(
      kind: DulaAiActionKind.summon,
      beingId: 'aswang',
      destinationZone: 0,
      globalHex: 0,
    )));
    expect(actions.where((action) => action.kind == DulaAiActionKind.summon),
        hasLength(6));
    expect(actions.last.kind, DulaAiActionKind.endTurn);
    expect(actions.map((action) => action.stableKey).toList(),
        orderedEquals((actions.toList()..sort()).map((action) => action.stableKey)));
    expect(match.activeBeings, isEmpty);
    expect(match.battleLog, beforeLog);
    expect(const DulaLegalActionEnumerator().enumerate(
      match: match, playerId: 'player_b',
    ), isEmpty);
  });

  test('AI-M1 enumerates legal move, attack, direct attack, and end turn', () {
    final match = DulaMatchController(ruleset: DulaRuleset.allanDeployment);
    match.round = 2;
    final aswang = prototypeBeings.firstWhere((being) => being.id == 'aswang');
    final duwende = prototypeBeings.firstWhere((being) => being.id == 'duwende');
    final aswangProfile = combatProfileFor('aswang');
    final duwendeProfile = combatProfileFor('duwende');
    match.activeBeings.addAll([
      BattleBeingInstance(instanceId: 'a', ownerId: 'player_a', being: aswang,
          zoneIndex: 3, hp: aswangProfile.maxHp, maxHp: aswangProfile.maxHp),
      BattleBeingInstance(instanceId: 'b', ownerId: 'player_b', being: duwende,
          zoneIndex: 3, hp: duwendeProfile.maxHp, maxHp: duwendeProfile.maxHp),
    ]);

    final actions = const DulaLegalActionEnumerator().enumerate(
      match: match, playerId: 'player_a',
    );
    expect(actions.any((action) => action.kind == DulaAiActionKind.move), isTrue);
    expect(actions.any((action) => action.kind == DulaAiActionKind.attackBeing), isTrue);
    expect(actions.any((action) => action.kind == DulaAiActionKind.endTurn), isTrue);

    match.activeBeings.removeWhere((being) => being.instanceId == 'b');
    final unguarded = const DulaLegalActionEnumerator().enumerate(
      match: match, playerId: 'player_a',
    );
    expect(unguarded.any((action) => action.kind == DulaAiActionKind.attackPlayer), isTrue);
  });

  test('AI-M1 returns no post-victory actions', () {
    final match = DulaMatchController()..matchOver = true;
    expect(const DulaLegalActionEnumerator().enumerate(
      match: match, playerId: 'player_a',
    ), isEmpty);
  });
}
