import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M21 marker activation and encounter handoff remain Suroy-owned', () {
    final files = <String>[
      File('lib/features/suroy/domain/suroy_marker_activation.dart').readAsStringSync(),
      File('lib/features/suroy/domain/suroy_adventure_markers.dart').readAsStringSync(),
      File('lib/features/suroy/presentation/suroy_marker_encounter_screen.dart').readAsStringSync(),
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
