import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M40 Story Court requires an explicitly selected GABA target', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('_selectedGabaEnemyId'));
    expect(source, contains('_selectedActiveGabaEnemyId'));
    expect(source, contains("Key('m40_target_status')"));
    expect(source, contains("'Select a GABA Being target first.'"));
    expect(source, contains("'m40_target_\${enemy.runtimeId}'"));
    expect(source, contains('selected: selected'));
  });
}
