
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('R3 preserves M3.2.2 unified Dev Battle Tray architecture', () {
    final play = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();
    final approved = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(play, contains("'DEV BUILD ONLY'"));
    expect(play, contains("'TEST MATCH SETTINGS'"));
    expect(play, contains("'TEST TRAY CHECK'"));
    expect(play, contains("'BEGIN TEST DULA'"));
    expect(play, contains('DevTestTrayStore.trayForLimit(_devTrayLimit)'));

    expect(
      approved,
      contains('Widget build(BuildContext context) => const TrayScreen(testTray: true);'),
    );
  });

  test('R3 does not reintroduce removed Dev controls', () {
    final play = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    final trayStart =
        play.indexOf('class _TrayScreenState extends State<TrayScreen>');
    final trayEnd =
        play.indexOf('class _BattleTrayValidationItem', trayStart);

    expect(trayStart, greaterThanOrEqualTo(0));
    expect(trayEnd, greaterThan(trayStart));

    final tray = play.substring(trayStart, trayEnd);
    expect(tray, isNot(contains("'ACTIVE DEV MATCH RULES'")));
    expect(tray, isNot(contains("label: 'SUROY'")));
    expect(tray, isNot(contains('AffinityEffectType.values')));
  });
}
