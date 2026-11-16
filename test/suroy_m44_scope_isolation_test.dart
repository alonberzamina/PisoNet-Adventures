import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M44 Tikbalang implementation remains isolated inside Suroy', () {
    final paths = <String>[
      'lib/features/suroy/pve/domain/suroy_tikbalang_skill_contract.dart',
      'lib/features/suroy/pve/domain/suroy_tikbalang_skill_state.dart',
      'lib/features/suroy/pve/domain/suroy_tikbalang_skill_runtime.dart',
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
