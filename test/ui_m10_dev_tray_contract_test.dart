
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Dev Tray remains development-only and isolated', () {
    final approved = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();
    final play = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    expect(approved, contains('static bool get visible => kDebugMode'));
    expect(
      approved,
      contains("subtitle: 'Development build only · isolated test data'"),
    );
    expect(
      approved,
      contains('const TrayScreen(testTray: true)'),
    );

    expect(
      play,
      contains('DevTestTrayStore.trayForLimit(_devTrayLimit)'),
    );
    expect(
      play,
      contains('DevTestTrayStore.countForLimit(_devTrayLimit)'),
    );
    expect(
      play,
      contains('DevTestTrayStore.ensureFilledForLimit(limit)'),
    );
  });

  test('Unified Dev Tray restores compact DEV BUILD ONLY badge', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    expect(source, contains("label: 'DEV BUILD ONLY'"));
    expect(source, contains('icon: Icons.science_outlined'));
  });

  test('Unified Dev Tray exposes Battle Tray parity controls', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    for (final label in <String>[
      'TEST TRAY FORMAT',
      'TEST MATCH SETTINGS',
      'TEST TRAY CHECK',
      'EDIT TEST SETTINGS',
      'BEGIN TEST DULA',
    ]) {
      expect(source, contains(label), reason: label);
    }

    expect(source, contains('BattleTrayFormat.values'));
    expect(source, contains('_setDevTrayLimit(format.capacity)'));
  });

  test('Obsolete Dev hub actions stay removed', () {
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

    expect(hub, isNot(contains('TEST LOADOUT')));
    expect(hub, isNot(contains('GAMEPLAY TEST')));
    expect(hub, isNot(contains('OPEN TEST CAROUSEL')));
    expect(hub, isNot(contains('PREPARE TEST DULA')));
  });
}
