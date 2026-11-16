
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI milestone keeps gameplay migration isolated behind development tray', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    expect(source, contains('widget.testTray'));
    expect(source, contains('DevTestTrayStore.trayForLimit(_devTrayLimit)'));
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    expect(
      compact,
      contains('widget.testTray?B235GameplayMigrationLabScreen('),
    );
    expect(
      compact,
      contains(':DulaCourtScreen('),
    );
    expect(
      source,
      contains('Map<String,int>.from(_activeTray(state))'),
    );
  });
}
