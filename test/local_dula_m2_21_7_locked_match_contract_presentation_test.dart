import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String compact(String value) => value.replaceAll(RegExp(r'\s+'), '');

void main() {
  test('M2.21.7 connected lobby presents the immutable match contract', () {
    final source = compact(
      File(
        'lib/features/dula/local/local_dula_lobby_screen.dart',
      ).readAsStringSync(),
    );

    expect(source, contains("title:'LOCKEDMATCHCONTRACT'"));
    expect(source, contains('finalrules=session.selectedMatchRules'));
    expect(source, contains("'STARTINGALN'"));
    expect(source, contains("'ALNGAIN/ROUND'"));
    expect(source, contains("'MOVE/ATTACKPERBEING'"));
    expect(source, contains("'ACTIONS/TURN'"));
    expect(source, contains("'MAXSUMMONEDBEINGS'"));
    expect(source, contains('rules.battleTrayCoinLimit'));
    expect(source, contains('rules.initialEnergy'));
    expect(source, contains('rules.energyGainPerRound'));
    expect(source, contains('rules.maxMoveOrAttackPerBeing'));
    expect(source, contains('rules.maxActionsPerTurn'));
    expect(source, contains('rules.maxSummonedBeingsPerGame'));
    expect(source, contains('rules.fingerprint.toUpperCase()'));
  });

  test('M2.21.7 portrait and landscape connected lobby include the contract', () {
    final source = compact(
      File(
        'lib/features/dula/local/local_dula_lobby_screen.dart',
      ).readAsStringSync(),
    );

    expect(source, contains('finalcontract=_lockedMatchContractPanel()'));
    expect(source, contains('court,SizedBox(height:gap),contract,'));
    expect(source, contains('SizedBox(height:gap),contract,],);'));
  });

  test('M2.21.7 locked contract has no rule editor controls', () {
    final raw = File(
      'lib/features/dula/local/local_dula_lobby_screen.dart',
    ).readAsStringSync();

    final start = raw.indexOf('Widget _lockedMatchContractPanel()');
    final end = raw.indexOf('Widget _courtPanel()', start);
    expect(start, greaterThanOrEqualTo(0));
    expect(end, greaterThan(start));

    final block = raw.substring(start, end);
    expect(block, isNot(contains('ChoiceChip')));
    expect(block, isNot(contains('onChanged:')));
    expect(block, isNot(contains('onPressed:')));
  });
}
