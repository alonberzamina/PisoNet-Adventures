import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M10 cinematic remains isolated from Dula and Local Dula controllers', () {
    final screen = File('lib/features/suroy/presentation/suroy_endgame_court_screen.dart').readAsStringSync();
    final contract = File('lib/features/suroy/presentation/suroy_endgame_cinematic_contract.dart').readAsStringSync();
    final combined = '$screen\n$contract';
    expect(combined.contains('DulaMatchController'), isFalse);
    expect(combined.contains('LocalDula'), isFalse);
    expect(combined.contains('local_dula'), isFalse);
    expect(combined.contains('B1ForestTerrainPrototypeScreen'), isFalse);
  });
}
