
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M1-R9 tray header isolates Dev and production capacities', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    expect(source, contains('_activeTrayCount(state)'));
    expect(
      source,
      contains('DevTrayRulesStore.current.battleTrayCoinLimit'),
    );
    expect(source, contains('state.selectedTrayCapacity'));
    expect(
      source,
      contains('DevTestTrayStore.trayForLimit(_devTrayLimit)'),
    );
  });

  test('M1-R9 approved six Test Settings remain present', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    for (final label in <String>[
      'INITIAL ENERGY',
      'ENERGY GAIN / ROUND',
      'MAX MOVE / ATTACK PER BEING',
      'MAX ACTIONS PER TURN',
      'MAX SUMMONED BEINGS / GAME',
      'BATTLE TRAY COIN LIMIT',
    ]) {
      expect(source, contains(label), reason: label);
    }
  });
}
