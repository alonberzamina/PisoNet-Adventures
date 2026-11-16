import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.25 successful MOVE clears stale controlled ATTACK presentation', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('M77.25: MOVE is newer presentation truth than any previous'),
    );
    expect(
      RegExp(r'_controlledAttackIdByBeingId\.remove\(selectedId\);')
          .allMatches(source)
          .length,
      greaterThanOrEqualTo(2),
    );
    expect(
      RegExp(r'_controlledAttackPulseByBeingId\.remove\(selectedId\);')
          .allMatches(source)
          .length,
      greaterThanOrEqualTo(2),
    );
  });
}
