import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M13 remains isolated from Dula and Local Dula controllers', () {
    final files = <String>[
      File('lib/features/suroy/presentation/suroy_aftermath_presentation.dart').readAsStringSync(),
      File('lib/features/suroy/presentation/suroy_endgame_court_screen.dart').readAsStringSync(),
    ];
    for (final s in files) {
      expect(s.contains('DulaMatchController'), isFalse);
      expect(s.contains('LocalDula'), isFalse);
      expect(s.contains('local_dula'), isFalse);
      expect(s.contains('DulaAi'), isFalse);
    }
  });
}
