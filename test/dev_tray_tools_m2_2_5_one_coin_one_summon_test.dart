
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/dev_dula_runtime_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_engine.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

void main() {
  tearDown(DevDulaRuntimeScope.clear);

  test('M2.2.5 preserves M2.1 constructor compatibility', () {
    const rules = DevDulaRuntimeRules(
      initialEnergy: 5,
      energyGainPerRound: 2,
      maxActionsPerTurn: 5,
    );

    expect(rules.maxMoveOrAttackPerBeing, 2);
    expect(rules.maxSummonedBeingsPerGame, 3);
    expect(rules.valid, isTrue);
  });

  test('M2.2.5 accepts explicit final limits', () {
    const rules = DevDulaRuntimeRules(
      initialEnergy: 5,
      energyGainPerRound: 2,
      maxActionsPerTurn: 5,
      maxMoveOrAttackPerBeing: 3,
      maxSummonedBeingsPerGame: 5,
    );

    expect(rules.valid, isTrue);
  });

  test('production keeps original move and attack tracking', () {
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

  test('Dev combined command cap blocks after selected count', () {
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

    match.devBeingActionTurnByInstance['x'] = match.turnSequence;
    match.devBeingActionCountByInstance['x'] = 2;
    match.lastMovedRoundByBeing['x'] = match.round;
    match.lastAttackedRoundByBeing['x'] = match.round;
    expect(match.devBeingActionLimitReached('x'), isFalse);

    match.devBeingActionCountByInstance['x'] = 3;
    expect(match.devBeingActionLimitReached('x'), isTrue);
    expect(match.hasMovedThisRound('x'), isTrue);
    expect(match.hasAttackedThisRound('x'), isTrue);

    match.turnSequence += 1;
    expect(match.devBeingActionsThisTurn('x'), 0);
  });

  test('Manananggal Upper plus Lower count as one summon', () {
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

    match.playerABeingCopiesUsed['manananggal'] = 1;
    expect(match.summonedBeingsThisGame('player_a'), 1);
    expect(match.devSummonLimitReached('player_a'), isFalse);

    match.playerABeingCopiesUsed['aswang'] = 1;
    match.playerABeingCopiesUsed['duwende'] = 1;

    expect(match.summonedBeingsThisGame('player_a'), 3);
    expect(match.devSummonLimitReached('player_a'), isTrue);
  });

  test('Test Tray injects both final Dev settings', () {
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

  test('summon count uses Being-copy counters without Manananggal weighting', () {
    final source = File(
      'lib/features/dula/domain/dula_match_controller.dart',
    ).readAsStringSync();

    expect(source, contains('summonedBeingsThisGame'));
    expect(source, contains('used.values.fold<int>'));
    expect(source, isNot(contains("entry.key == 'manananggal' ? 2 : 1")));
  });
}
