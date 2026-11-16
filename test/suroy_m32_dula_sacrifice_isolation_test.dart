import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M32 pressure subsystem is isolated from Dula and sacrifice mechanics', () {
    final files = <String>[
      'lib/features/suroy/objectives/domain/suroy_objective_pressure.dart',
      'lib/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart',
      'lib/features/suroy/objectives/domain/suroy_objective_pressure_catalog.dart',
    ];

    for (final path in files) {
      final source = File(path).readAsStringSync();
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('consumeCoin('), isFalse);
      expect(source.contains('returnedToCore'), isFalse);
    }
  });
}
