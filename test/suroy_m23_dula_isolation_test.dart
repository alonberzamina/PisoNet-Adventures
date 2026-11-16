import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M23 final battle state machine does not import Dula combat', () {
    final files = <String>[
      File('lib/features/suroy/domain/suroy_bakunawa_final_battle.dart').readAsStringSync(),
      File('lib/features/suroy/domain/suroy_final_boss_identity.dart').readAsStringSync(),
    ];

    for (final source in files) {
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('local_dula'), isFalse);
      expect(source.contains('DulaAi'), isFalse);
      expect(source.contains('../dula/'), isFalse);
    }
  });
}
