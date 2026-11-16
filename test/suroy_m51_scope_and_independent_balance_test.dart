import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M51 remains Suroy-owned and does not import Dula combat architecture', () {
    final runtime = File(
      'lib/features/suroy/pve/domain/suroy_manananggal_skill_runtime.dart',
    ).readAsStringSync();
    final terrain = File(
      'lib/features/suroy/pve/domain/suroy_terrain_dispersion.dart',
    ).readAsStringSync();

    for (final source in <String>[runtime, terrain]) {
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('dula_ai'), isFalse);
      expect(source.contains('Player Heart'), isFalse);
    }
  });
}
