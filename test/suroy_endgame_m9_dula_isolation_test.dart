import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M9 screen stays isolated from Dula match and Local Dula controllers', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_endgame_court_screen.dart',
    ).readAsStringSync();

    expect(source.contains('DulaMatchController'), isFalse);
    expect(source.contains('local_dula'), isFalse);
    expect(source.contains('LocalDula'), isFalse);
    expect(source.contains('B1ForestTerrainPrototypeScreen'), isFalse);
    expect(source.contains('DulaAi'), isFalse);
  });
}
