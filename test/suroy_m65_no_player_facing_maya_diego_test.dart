import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M65 does not present Maya or Diego as Suroy player identity', () {
    final screen = File(
      'lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart',
    ).readAsStringSync();

    expect(screen.contains("'MAYA SIDE'"), isFalse);
    expect(screen.contains("'DIEGO SIDE'"), isFalse);
    expect(screen.contains("'PLAY AS MAYA'"), isFalse);
    expect(screen.contains("'PLAY AS DIEGO'"), isFalse);
  });
}
