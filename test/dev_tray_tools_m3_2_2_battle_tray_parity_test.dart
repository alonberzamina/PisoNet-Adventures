
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M3.2.2 Dev hub opens unified Battle Tray workspace', () {
    final approved = File(
      'lib/features/home/presentation/approved_screens.dart',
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
  });

  test('M3.2.2 Dev Tray mirrors Battle Tray hierarchy', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    expect(source, contains("'TEST TRAY FORMAT'"));
    expect(source, contains("'TEST MATCH SETTINGS'"));
    expect(source, contains("'TEST TRAY CHECK'"));
    expect(source, contains("'BEGIN TEST DULA'"));
    expect(source, contains("ValueKey('dev-tray-format-\${format.name}')"));
    expect(source, contains('_setDevTrayLimit(format.capacity)'));
    expect(source, contains('DevTestTrayStore.ensureFilledForLimit(limit)'));
  });

  test('M3.2.2 keeps approved six Dev settings in parity panel', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    for (final label in <String>[
      'INITIAL ENERGY',
      'GAIN / ROUND',
      'MOVE / ATTACK PER BEING',
      'ACTIONS / TURN',
      'SUMMONS / GAME',
      'TRAY LIMIT',
    ]) {
      expect(source, contains(label), reason: label);
    }

    expect(source, contains("'EDIT TEST SETTINGS'"));
  });

  test('M3.2.2 removes Suroy and visible affinity controls from TrayScreen', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    final trayStart =
        source.indexOf('class _TrayScreenState extends State<TrayScreen>');
    final trayEnd =
        source.indexOf('class _BattleTrayValidationItem', trayStart);
    expect(trayStart, greaterThanOrEqualTo(0));
    expect(trayEnd, greaterThan(trayStart));

    final tray = source.substring(trayStart, trayEnd);
    expect(tray, isNot(contains("label: 'SUROY'")));
    expect(tray, isNot(contains("'ACTIVE DEV MATCH RULES'")));

    final courtStart =
        tray.indexOf('final selectedCourt = BibayCourtManifest.byId');
    final pagination = tray.indexOf('final pagination =', courtStart);
    final court = tray.substring(courtStart, pagination);
    expect(court, isNot(contains("'AFFINITY'")));
    expect(court, isNot(contains('AffinityEffectType.values')));
  });

  test('M3.2.2 production Battle Tray contracts remain present', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    expect(source, contains('if (!widget.testTray) {'));
    expect(source, contains("'TRAY FORMAT'"));
    expect(source, contains("'SUMMONING DEVICE'"));
    expect(source, contains("'OPEN COLLECTION'"));
    expect(source, contains("'TRAY CHECK'"));
    expect(source, contains("'SAVE ACTIVE BATTLE TRAY'"));
    expect(source, contains('state.setBattleTrayFormat(format)'));
  });
}
