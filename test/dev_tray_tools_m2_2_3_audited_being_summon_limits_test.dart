
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/dev_dula_runtime_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_engine.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

void main() {
  tearDown(DevDulaRuntimeScope.clear);

  test('M2.2.3 keeps M2.1 runtime constructors compatible', () {
    const rules = DevDulaRuntimeRules(
      initialEnergy: 5,
      energyGainPerRound: 2,
      maxActionsPerTurn: 5,
    );

    expect(rules.maxMoveOrAttackPerBeing, 2);
    expect(rules.maxSummonedBeingsPerGame, 3);
    expect(rules.valid, isTrue);
  });

  test('M2.2.3 validates explicit final Dev limits', () {
    const rules = DevDulaRuntimeRules(
      initialEnergy: 5,
      energyGainPerRound: 2,
      maxActionsPerTurn: 5,
      maxMoveOrAttackPerBeing: 3,
      maxSummonedBeingsPerGame: 5,
    );

    expect(rules.valid, isTrue);
    expect(rules.maxMoveOrAttackPerBeing, 3);
    expect(rules.maxSummonedBeingsPerGame, 5);
  });

  test('production move and attack round tracking remains unchanged', () {
    DevDulaRuntimeScope.clear();

    final match = DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
    );

    match.lastMovedRoundByBeing['a'] = match.round;
    match.lastAttackedRoundByBeing['b'] = match.round;

    expect(match.hasMovedThisRound('a'), isTrue);
    expect(match.hasAttackedThisRound('b'), isTrue);
  });

  test('Dev combined Being action budget uses current player turn', () {
    DevDulaRuntimeScope.begin(
      const DevDulaRuntimeRules(
        initialEnergy: 5,
        energyGainPerRound: 2,
        maxActionsPerTurn: 5,
        maxMoveOrAttackPerBeing: 3,
        maxSummonedBeingsPerGame: 5,
      ),
    );

    final match = DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
    );

    match.devBeingActionTurnByInstance['being'] = match.turnSequence;
    match.devBeingActionCountByInstance['being'] = 2;
    match.lastMovedRoundByBeing['being'] = match.round;
    match.lastAttackedRoundByBeing['being'] = match.round;

    expect(match.devBeingActionsThisTurn('being'), 2);
    expect(match.devBeingActionLimitReached('being'), isFalse);
    expect(match.hasMovedThisRound('being'), isFalse);
    expect(match.hasAttackedThisRound('being'), isFalse);

    match.devBeingActionCountByInstance['being'] = 3;

    expect(match.devBeingActionLimitReached('being'), isTrue);
    expect(match.hasMovedThisRound('being'), isTrue);
    expect(match.hasAttackedThisRound('being'), isTrue);

    match.turnSequence += 1;
    expect(match.devBeingActionsThisTurn('being'), 0);
  });

  test('Dev summon cap counts copies, so split Manananggal counts once', () {
    DevDulaRuntimeScope.begin(
      const DevDulaRuntimeRules(
        initialEnergy: 5,
        energyGainPerRound: 2,
        maxActionsPerTurn: 5,
        maxMoveOrAttackPerBeing: 3,
        maxSummonedBeingsPerGame: 3,
      ),
    );

    final match = DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
    );

    // This is the same authoritative counter incremented once after either
    // normal or split-body summon construction.
    match.playerABeingCopiesUsed['manananggal'] = 1;
    match.playerABeingCopiesUsed['aswang'] = 1;
    match.playerABeingCopiesUsed['duwende'] = 1;

    expect(match.summonedBeingsThisGame('player_a'), 3);
    expect(match.devSummonLimitReached('player_a'), isTrue);
  });

  test('Test Tray injects the final two settings into the runtime scope', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('DevTrayRulesStore.current.maxMoveOrAttackPerBeing'),
    );
    expect(
      source,
      contains('DevTrayRulesStore.current.maxSummonedBeingsPerGame'),
    );
  });

  test('audited summon guard precedes active-count validation', () {
    final source = File(
      'lib/features/dula/domain/dula_match_controller.dart',
    ).readAsStringSync();

    final summon = source.indexOf('M3ActionResult summonSelectedCoin');
    final cap = source.indexOf('devSummonLimitReached(currentPlayerId)', summon);
    final active = source.indexOf(
      'final activeCount = beingsForPlayer(currentPlayerId)',
      summon,
    );

    expect(summon, greaterThanOrEqualTo(0));
    expect(cap, greaterThan(summon));
    expect(active, greaterThan(cap));
  });

  test('Being command recorder is wired to move and attack markers', () {
    final source = File(
      'lib/features/dula/domain/dula_match_controller.dart',
    ).readAsStringSync();

    expect(source, contains('_recordDevBeingAction('));
    expect(source, contains('_devBeingActionSerial += 1'));
    expect(
      RegExp(r'_recordDevBeingAction\(').allMatches(source).length,
      greaterThan(2),
    );
  });
}
