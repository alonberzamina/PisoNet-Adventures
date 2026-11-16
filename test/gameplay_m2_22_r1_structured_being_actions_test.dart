import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_engine.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_runtime_rules.dart';

DulaRuntimeRules rulesWithBeingLimit(int limit) => DulaRuntimeRules(
      initialEnergy: 3,
      energyGainPerRound: 1,
      maxMoveOrAttackPerBeing: limit,
      maxActionsPerTurn: 5,
      maxSummonedBeingsPerGame: 5,
    );

DulaMatchController matchWithBeingLimit(int limit) => DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
      runtimeRules: rulesWithBeingLimit(limit),
    )
      ..round = 2
      ..turnSequence = 7;

void main() {
  test('M2.22 R1 setting 2 is one Move plus one Attack', () {
    final match = matchWithBeingLimit(2);
    const id = 'being';

    match.lastMovedRoundByBeing[id] = match.round;
    match.devBeingActionTurnByInstance[id] = match.turnSequence;
    match.devBeingActionCountByInstance[id] = 1;

    expect(match.hasMovedThisRound(id), isTrue);
    expect(match.hasAttackedThisRound(id), isFalse);

    match.lastAttackedRoundByBeing[id] = match.round;
    match.devBeingActionCountByInstance[id] = 2;

    expect(match.hasMovedThisRound(id), isTrue);
    expect(match.hasAttackedThisRound(id), isTrue);
  });

  test('M2.22 R1 setting 3 unlocks one flexible bonus after baseline pair', () {
    final match = matchWithBeingLimit(3);
    const id = 'being';

    match.lastMovedRoundByBeing[id] = match.round;
    match.devBeingActionTurnByInstance[id] = match.turnSequence;
    match.devBeingActionCountByInstance[id] = 1;

    expect(match.hasMovedThisRound(id), isTrue);
    expect(match.hasAttackedThisRound(id), isFalse);

    match.lastAttackedRoundByBeing[id] = match.round;
    match.devBeingActionCountByInstance[id] = 2;

    expect(match.hasMovedThisRound(id), isFalse);
    expect(match.hasAttackedThisRound(id), isFalse);

    match.devBeingActionCountByInstance[id] = 3;
    expect(match.hasMovedThisRound(id), isTrue);
    expect(match.hasAttackedThisRound(id), isTrue);
  });

  test('M2.22 R1 normal Dula keeps original independent tracking', () {
    final match = DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
    )..round = 3;

    match.lastMovedRoundByBeing['being'] = 3;
    expect(match.hasMovedThisRound('being'), isTrue);
    expect(match.hasAttackedThisRound('being'), isFalse);
  });
}
