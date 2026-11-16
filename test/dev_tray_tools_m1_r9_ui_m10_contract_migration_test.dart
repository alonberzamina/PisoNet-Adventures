
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M1-R9 six-rule settings survive M3.2.2 unified Dev Tray', () {
    final approved = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();
    final play = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    for (final label in <String>[
      'INITIAL ENERGY',
      'ENERGY GAIN / ROUND',
      'MAX MOVE / ATTACK PER BEING',
      'MAX ACTIONS PER TURN',
      'MAX SUMMONED BEINGS / GAME',
      'BATTLE TRAY COIN LIMIT',
    ]) {
      expect(approved, contains(label), reason: label);
    }

    for (final token in <String>[
      'rules.initialEnergy',
      'rules.energyGainPerRound',
      'rules.maxMoveOrAttackPerBeing',
      'rules.maxActionsPerTurn',
      'rules.maxSummonedBeingsPerGame',
      'rules.battleTrayCoinLimit',
    ]) {
      expect(play, contains(token), reason: token);
    }
  });

  test('UI-M10 contract now describes unified Dev Battle Tray', () {
    final approved = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();
    final play = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    final hubStart =
        approved.indexOf('class DevTrayHubScreen extends StatelessWidget');
    final settingsStart =
        approved.indexOf('class DevTestSettingsScreen extends StatefulWidget');

    expect(hubStart, greaterThanOrEqualTo(0));
    expect(settingsStart, greaterThan(hubStart));

    final hub = approved.substring(hubStart, settingsStart);

    expect(hub, contains('const TrayScreen(testTray: true)'));
    expect(hub, isNot(contains('TEST LOADOUT')));
    expect(hub, isNot(contains('GAMEPLAY TEST')));
    expect(hub, isNot(contains('OPEN TEST CAROUSEL')));
    expect(hub, isNot(contains('PREPARE TEST DULA')));

    for (final label in <String>[
      'TEST TRAY FORMAT',
      'TEST MATCH SETTINGS',
      'TEST TRAY CHECK',
      'BEGIN TEST DULA',
    ]) {
      expect(play, contains(label), reason: label);
    }
  });
}
