
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/home/domain/dev_tray_rules.dart';

void main() {
  setUp(DevTrayRulesStore.reset);

  test('approved Dev rule values are locked', () {
    expect(DevTrayRules.allowedInitialEnergy, <int>[3, 4, 5]);
    expect(DevTrayRules.allowedEnergyGainPerRound, <int>[1, 2]);
    expect(DevTrayRules.allowedMaxMoveOrAttackPerBeing, <int>[2, 3]);
    expect(DevTrayRules.allowedMaxActionsPerTurn, <int>[3, 4, 5]);
    expect(DevTrayRules.allowedMaxSummonedBeingsPerGame, <int>[3, 4, 5]);
    expect(DevTrayRules.allowedBattleTrayCoinLimit, <int>[5, 8, 12]);
  });

  test('Dev Test Settings is backed by DevTrayRulesStore', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(source, contains('DEV MATCH RULES'));
    expect(source, contains('DevTrayRulesStore.save'));
    expect(source, contains('DevTrayRulesStore.reset'));
  });
}
