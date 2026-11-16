
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M3.2.1-R5 fills isolated Dev tray during TrayScreen initState', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    final initStart = source.indexOf('void initState()');
    expect(initStart, greaterThanOrEqualTo(0));

    final initEnd = source.indexOf('@override', initStart + 20);
    expect(initEnd, greaterThan(initStart));

    final initBlock = source.substring(initStart, initEnd);
    expect(initBlock, contains('_ensureDevTrayFilled();'));
  });

  test('M3.2.1-R5 Test Dula still launches isolated tray snapshot', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('battleTray:Map<String,int>.from(_activeTray(state))'),
    );
    expect(source, contains('DevTestTrayStore.trayForLimit(_devTrayLimit)'));
  });
}
