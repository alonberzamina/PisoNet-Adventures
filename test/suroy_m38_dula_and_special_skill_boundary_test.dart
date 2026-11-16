import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M38 remains Suroy-owned and does not port special skill effects', () {
    final paths = <String>[
      'lib/features/suroy/pve/domain/suroy_player_basic_attack.dart',
      'lib/features/suroy/pve/domain/suroy_pve_turn_state.dart',
      'lib/features/suroy/pve/domain/suroy_player_being_combat_runtime.dart',
    ];

    for (final path in paths) {
      final source = File(path).readAsStringSync();
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('dula_ai'), isFalse);
      expect(source.contains('Tae Throw'), isFalse);
      expect(source.contains('Flash Flood'), isFalse);
      expect(source.contains('Lost Trail'), isFalse);
      expect(source.contains('Smoke Burst'), isFalse);
      expect(source.contains('consumedCoinIds'), isFalse);
      expect(source.toLowerCase().contains('tribute'), isFalse);
    }
  });
}
