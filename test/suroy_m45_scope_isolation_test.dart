import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M45 Kapre implementation remains Suroy-owned', () {
    final paths = <String>[
      'lib/features/suroy/pve/domain/suroy_kapre_skill_contract.dart',
      'lib/features/suroy/pve/domain/suroy_kapre_skill_state.dart',
      'lib/features/suroy/pve/domain/suroy_kapre_skill_runtime.dart',
    ];

    for (final path in paths) {
      final source = File(path).readAsStringSync();
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('dula_ai'), isFalse);
      expect(source.contains('consumedCoinIds'), isFalse);
      expect(source.toLowerCase().contains('tribute'), isFalse);
      expect(source.contains('Nakaugat'), isFalse);
    }
  });
}
