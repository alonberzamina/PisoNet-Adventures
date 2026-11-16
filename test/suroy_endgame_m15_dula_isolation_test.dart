import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M15 production entry does not depend on Dula controllers or networking', () {
    final files = <String>[
      File('lib/features/suroy/domain/suroy_story_entry.dart').readAsStringSync(),
      File('lib/features/suroy/presentation/suroy_story_mode_entry.dart').readAsStringSync(),
      File('lib/features/suroy/presentation/suroy_endgame_court_screen.dart').readAsStringSync(),
    ];

    for (final source in files) {
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('local_dula'), isFalse);
      expect(source.contains('DulaAi'), isFalse);
    }
  });
}
