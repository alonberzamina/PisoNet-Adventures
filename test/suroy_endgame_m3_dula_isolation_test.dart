import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M3 production files remain isolated from Dula and Local Dula', () {
    final paths = <String>[
      'lib/features/suroy/domain/legendary_manifestation.dart',
      'lib/features/suroy/domain/kaptan_endgame_definition.dart',
    ];
    const forbidden = <String>[
      'dula_match_controller',
      'features/dula/local',
      'local_dula',
      'dula_match_snapshot',
      'ai_match',
    ];
    for (final path in paths) {
      final text = File(path).readAsStringSync().toLowerCase();
      for (final token in forbidden) {
        expect(text, isNot(contains(token)), reason: '$path must not import/reference $token');
      }
    }
  });
}
