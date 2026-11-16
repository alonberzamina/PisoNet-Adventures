import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/ai/baguhan_dula_ai_controller.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_action.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_ai_state.dart';
import 'package:pisonet_adventures/features/dula/ai/dula_legal_action_enumerator.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

void main() {
  DulaMatchController deploymentMatch() => DulaMatchController(
        ruleset: DulaRuleset.allanDeployment,
        beingTrayQuantities: const {'aswang': 1, 'duwende': 1},
      );

  test('AI-M2 Baguhan chooses only an action supplied as legal', () async {
    final match = deploymentMatch();
    final state = DulaAiStateView.fromMatch(
      match: match, viewerPlayerId: 'player_a',
    );
    final legal = const DulaLegalActionEnumerator().enumerate(
      match: match,
      playerId: 'player_a',
      courtHexes: List<int>.generate(30, (index) => index),
    );
    final decision = await BaguhanDulaAiController(seed: 21).decide(
      state: state, legalActions: legal,
    );

    expect(decision, isNotNull);
    expect(legal, contains(decision!.action));
    expect(decision.turnSequence, match.turnSequence);
    expect(decision.action.kind, isNot(DulaAiActionKind.endTurn));
    expect(match.activeBeings, isEmpty, reason: 'Decision must not execute.');
  });

  test('AI-M2 identical seeds and state choose identical sequences', () async {
    final match = deploymentMatch();
    final state = DulaAiStateView.fromMatch(
      match: match, viewerPlayerId: 'player_a',
    );
    final legal = const DulaLegalActionEnumerator().enumerate(
      match: match, playerId: 'player_a',
    );
    final first = BaguhanDulaAiController(seed: 1052);
    final second = BaguhanDulaAiController(seed: 1052);

    final firstKeys = <String>[];
    final secondKeys = <String>[];
    for (var index = 0; index < 8; index++) {
      firstKeys.add((await first.decide(state: state, legalActions: legal))!
          .action.stableKey);
      secondKeys.add((await second.decide(state: state, legalActions: legal))!
          .action.stableKey);
    }
    expect(firstKeys, secondKeys);
  });

  test('AI-M2 input order cannot change a fixed-seed decision', () async {
    final match = deploymentMatch();
    final state = DulaAiStateView.fromMatch(
      match: match, viewerPlayerId: 'player_a',
    );
    final legal = const DulaLegalActionEnumerator().enumerate(
      match: match, playerId: 'player_a',
    );
    final reversed = legal.reversed.toList(growable: false);

    final normalDecision = await BaguhanDulaAiController(seed: 8)
        .decide(state: state, legalActions: legal);
    final reversedDecision = await BaguhanDulaAiController(seed: 8)
        .decide(state: state, legalActions: reversed);
    expect(normalDecision!.action, reversedDecision!.action);
  });

  test('AI-M2 ends turn when end turn is the sole legal command', () async {
    final match = deploymentMatch();
    final state = DulaAiStateView.fromMatch(
      match: match, viewerPlayerId: 'player_a',
    );
    final decision = await BaguhanDulaAiController(seed: 3).decide(
      state: state,
      legalActions: const [DulaAiAction(kind: DulaAiActionKind.endTurn)],
    );
    expect(decision!.action.kind, DulaAiActionKind.endTurn);
  });

  test('AI-M2 refuses off-turn, empty, and post-victory decisions', () async {
    final match = deploymentMatch();
    final controller = BaguhanDulaAiController(seed: 5);
    final offTurn = DulaAiStateView.fromMatch(
      match: match, viewerPlayerId: 'player_b',
    );
    expect(await controller.decide(
      state: offTurn,
      legalActions: const [DulaAiAction(kind: DulaAiActionKind.endTurn)],
    ), isNull);

    final onTurn = DulaAiStateView.fromMatch(
      match: match, viewerPlayerId: 'player_a',
    );
    expect(await controller.decide(state: onTurn, legalActions: const []),
        isNull);

    match.matchOver = true;
    final finished = DulaAiStateView.fromMatch(
      match: match, viewerPlayerId: 'player_a',
    );
    expect(await controller.decide(
      state: finished,
      legalActions: const [DulaAiAction(kind: DulaAiActionKind.endTurn)],
    ), isNull);
  });
}
