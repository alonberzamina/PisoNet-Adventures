import 'package:flutter_test/flutter_test.dart';
import 'dart:io';

void main() {
  test('M5 Suroy climax files stay isolated from Dula/Local Dula', () {
    final paths = <String>[
      'lib/features/suroy/domain/suroy_climax_encounter.dart',
      'lib/features/suroy/domain/suroy_encounter_state.dart',
      'lib/features/suroy/domain/suroy_endgame_prototype.dart',
    ];
    for (final path in paths) {
      final text = File(path).readAsStringSync().toLowerCase();
      expect(text.contains('dula_match_controller'), isFalse, reason: path);
      expect(text.contains('local_dula'), isFalse, reason: path);
      expect(text.contains('lan_session'), isFalse, reason: path);
      expect(text.contains('dula_match_snapshot'), isFalse, reason: path);
    }
  });
}
