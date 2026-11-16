
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI milestone keeps gameplay routes while replacing legacy navigation', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();

    expect(source, contains('DulaCourtScreen('));
    expect(source, contains('B235GameplayMigrationLabScreen('));
    expect(
      source,
      contains('battleTray:Map<String,int>.from(_activeTray(state))'),
    );
    expect(source, contains('courtId:_selectedCourtId'));
  });
}
