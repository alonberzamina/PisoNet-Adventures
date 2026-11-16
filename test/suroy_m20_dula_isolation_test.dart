import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M20 story access and marker reveal remain isolated from Dula', () {
    final files = <String>[
      File('lib/features/suroy/domain/suroy_book1_story_access_registry.dart').readAsStringSync(),
      File('lib/features/suroy/domain/suroy_adventure_markers.dart').readAsStringSync(),
      File('lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart').readAsStringSync(),
    ];

    for (final source in files) {
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('local_dula'), isFalse);
      expect(source.contains('DulaAi'), isFalse);
    }
  });
}
