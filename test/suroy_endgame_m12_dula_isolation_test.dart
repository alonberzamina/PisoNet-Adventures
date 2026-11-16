import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M12 presentation remains isolated from Dula and Local Dula controllers', () {
    final sources = <String>[
      File(
        'lib/features/suroy/presentation/suroy_holy_rain_presentation.dart',
      ).readAsStringSync(),
      File(
        'lib/features/suroy/presentation/suroy_endgame_court_screen.dart',
      ).readAsStringSync(),
    ];

    for (final source in sources) {
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('local_dula'), isFalse);
      expect(source.contains('DulaAi'), isFalse);
    }
  });
}
