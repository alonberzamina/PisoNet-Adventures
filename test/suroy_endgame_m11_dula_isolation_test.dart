import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M11 remains isolated from Dula and Local Dula combat controllers', () {
    final domain = File(
      'lib/features/suroy/domain/suroy_climax_gameplay.dart',
    ).readAsStringSync();
    final screen = File(
      'lib/features/suroy/presentation/suroy_endgame_court_screen.dart',
    ).readAsStringSync();
    for (final source in <String>[domain, screen]) {
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('local_dula'), isFalse);
      expect(source.contains('DulaAi'), isFalse);
    }
  });
}
