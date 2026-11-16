import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M65 entry-side foundation stays isolated from Dula networking', () {
    final domain = File(
      'lib/features/suroy/court/domain/suroy_court_entry_side.dart',
    ).readAsStringSync();
    final screen = File(
      'lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart',
    ).readAsStringSync();

    for (final source in <String>[domain, screen]) {
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('network'), isFalse);
      expect(source.contains('consumedCoinIds'), isFalse);
    }
  });
}
