import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M25 Bakunawa presentation remains isolated from Dula systems', () {
    final files = <String>[
      File(
        'lib/features/suroy/presentation/suroy_bakunawa_battlefield_presentation.dart',
      ).readAsStringSync(),
      File(
        'lib/features/suroy/presentation/suroy_bakunawa_final_battle_screen.dart',
      ).readAsStringSync(),
    ];

    for (final source in files) {
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('local_dula'), isFalse);
      expect(source.contains('DulaAi'), isFalse);
    }
  });
}
