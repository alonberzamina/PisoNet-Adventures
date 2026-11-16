import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M25 battlefield presentation adds no timer-backed sequencing', () {
    final files = <String>[
      File(
        'lib/features/suroy/presentation/suroy_bakunawa_battlefield_presentation.dart',
      ).readAsStringSync(),
      File(
        'lib/features/suroy/presentation/suroy_bakunawa_final_battle_screen.dart',
      ).readAsStringSync(),
    ];

    for (final source in files) {
      expect(source.contains('Timer('), isFalse);
      expect(source.contains('Future.delayed'), isFalse);
    }
  });
}
