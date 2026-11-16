
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/dev_dula_runtime_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_engine.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';

void main() {
  tearDown(DevDulaRuntimeScope.clear);

  test('M2.1 runtime scope validates approved values', () {
    expect(
      const DevDulaRuntimeRules(
        initialEnergy: 5,
        energyGainPerRound: 2,
        maxActionsPerTurn: 5,
      ).valid,
      isTrue,
    );

    expect(
      const DevDulaRuntimeRules(
        initialEnergy: 9,
        energyGainPerRound: 2,
        maxActionsPerTurn: 5,
      ).valid,
      isFalse,
    );
  });

  test('M2.1 production controller keeps legacy energy and actions', () {
    DevDulaRuntimeScope.clear();
    final match = DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
    );

    expect(match.allanEnergyFor('player_a'), 3);
    expect(match.allanEnergyFor('player_b'), 3);
    expect(match.maxActionsPerTurn, DulaEngine.maxActionsPerPlayerPerRound);
  });

  test('M2.1 Dev controller starts with selected energy and action budget', () {
    DevDulaRuntimeScope.begin(
      const DevDulaRuntimeRules(
        initialEnergy: 5,
        energyGainPerRound: 2,
        maxActionsPerTurn: 4,
      ),
    );

    final match = DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
    );

    expect(match.allanEnergyFor('player_a'), 5);
    expect(match.allanEnergyFor('player_b'), 5);
    expect(match.maxActionsPerTurn, 4);
    expect(match.devEnergyGainPerRound, 2);
  });

  test('M2.1 Test Tray begins and clears isolated runtime scope', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    expect(source, contains('DevDulaRuntimeScope.begin'));
    expect(source, contains('DevDulaRuntimeScope.clear'));
    expect(source, contains('DevTrayRulesStore.current.initialEnergy'));
    expect(source, contains('DevTrayRulesStore.current.energyGainPerRound'));
    expect(source, contains('DevTrayRulesStore.current.maxActionsPerTurn'));
  });

  test('M2.1 controller uses dynamic action and round-energy contracts', () {
    final source = File(
      'lib/features/dula/domain/dula_match_controller.dart',
    ).readAsStringSync();

    expect(source, contains('int get maxActionsPerTurn'));
    expect(source, contains('devEnergyGainPerRound'));
    expect(
      source,
      contains(
        '(playerAAllanEnergy + devEnergyGainPerRound).clamp(0, 5)',
      ),
    );
    expect(
      source,
      contains(
        '(playerBAllanEnergy + devEnergyGainPerRound).clamp(0, 5)',
      ),
    );
  });
}
