import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M16 resume and recovery remain isolated from Dula systems', () {
    final files = <String>[
      File('lib/features/suroy/domain/suroy_journey_resume.dart').readAsStringSync(),
      File('lib/features/suroy/presentation/suroy_journey_resume_screen.dart').readAsStringSync(),
      File('lib/features/suroy/presentation/suroy_story_mode_entry.dart').readAsStringSync(),
    ];

    for (final source in files) {
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('local_dula'), isFalse);
      expect(source.contains('DulaAi'), isFalse);
    }
  });
}
