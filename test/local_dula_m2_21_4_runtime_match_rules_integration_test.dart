import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/dev_dula_runtime_rules.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_engine.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_runtime_rules.dart';

void main() {
  const localRules = DulaRuntimeRules(
    initialEnergy: 5,
    energyGainPerRound: 2,
    maxMoveOrAttackPerBeing: 3,
    maxActionsPerTurn: 5,
    maxSummonedBeingsPerGame: 5,
  );

  test('explicit runtime rules control core Local Dula gameplay limits', () {
    final match = DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
      runtimeRules: localRules,
    );

    expect(match.playerAAllanEnergy, 5);
    expect(match.playerBAllanEnergy, 5);
    expect(match.maxActionsPerTurn, 5);
    expect(match.devEnergyGainPerRound, 2);
    expect(match.devMaxMoveOrAttackPerBeing, 3);
    expect(match.devMaxSummonedBeingsPerGame, 5);

    match.devBeingActionTurnByInstance['being-a'] = match.turnSequence;
    match.devBeingActionCountByInstance['being-a'] = 2;
    expect(match.devBeingActionLimitReached('being-a'), isFalse);
    match.devBeingActionCountByInstance['being-a'] = 3;
    expect(match.devBeingActionLimitReached('being-a'), isTrue);

    match.playerABeingCopiesUsed['aswang'] = 4;
    expect(match.devSummonLimitReached('player_a'), isFalse);
    match.playerABeingCopiesUsed['tiyanak'] = 1;
    expect(match.devSummonLimitReached('player_a'), isTrue);
  });

  test('snapshot round trip preserves explicit runtime rules', () {
    final original = DulaMatchController(
      engine: DulaEngine(),
      ruleset: DulaRuleset.allanDeployment,
      runtimeRules: localRules,
    );
    final encoded = DulaMatchSnapshotCodec.encode(original);
    final decoded = DulaMatchSnapshotCodec.decode(encoded);

    expect(decoded.runtimeRules, isNotNull);
    expect(decoded.runtimeRules!.initialEnergy, 5);
    expect(decoded.runtimeRules!.energyGainPerRound, 2);
    expect(decoded.runtimeRules!.maxMoveOrAttackPerBeing, 3);
    expect(decoded.runtimeRules!.maxActionsPerTurn, 5);
    expect(decoded.runtimeRules!.maxSummonedBeingsPerGame, 5);
    expect(decoded.maxActionsPerTurn, 5);
  });

  test('explicit production rules take precedence over Dev scope', () {
    DevDulaRuntimeScope.begin(const DevDulaRuntimeRules(
      initialEnergy: 3,
      energyGainPerRound: 1,
      maxActionsPerTurn: 3,
      maxMoveOrAttackPerBeing: 2,
      maxSummonedBeingsPerGame: 3,
    ));
    addTearDown(DevDulaRuntimeScope.clear);

    final match = DulaMatchController(
      ruleset: DulaRuleset.allanDeployment,
      runtimeRules: localRules,
    );
    expect(match.playerAAllanEnergy, 5);
    expect(match.maxActionsPerTurn, 5);
    expect(match.devMaxMoveOrAttackPerBeing, 3);
  });

  test('Local Dula host creates controller from agreed room rules', () {
    final source = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync().replaceAll(RegExp(r'\s+'), '');

    expect(source, contains('finalagreedRules=session.selectedMatchRules;'));
    expect(source, contains('finalruntimeRules=DulaRuntimeRules('));
    expect(source, contains('runtimeRules:runtimeRules,'));
    expect(source, contains("'matchRules':agreedRules.toJson(),"));
    expect(source, contains("'rulesFingerprint':agreedRules.fingerprint,"));
  });
}
