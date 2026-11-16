import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M39 skill/status framework remains Suroy-owned', () {
    final paths = <String>[
      'lib/features/suroy/pve/domain/suroy_special_skill.dart',
      'lib/features/suroy/pve/domain/suroy_pve_status_state.dart',
      'lib/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart',
    ];

    for (final path in paths) {
      final source = File(path).readAsStringSync();
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('dula_ai'), isFalse);
      expect(source.contains('consumedCoinIds'), isFalse);
      expect(source.toLowerCase().contains('tribute'), isFalse);
    }
  });
}
