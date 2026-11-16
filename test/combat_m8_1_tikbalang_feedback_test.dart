import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('COMBAT-M8.1 exposes Ikot-Ikot cooldown and Paikot-ikot feedback', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('IKOT-IKOT — UNAVAILABLE · READY IN ROUND'),
    );
    expect(
      RegExp('PAIKOT-IKOT — NEXT MOVE WILL BE RANDOMIZED')
          .allMatches(source)
          .length,
      greaterThanOrEqualTo(2),
    );
    expect(source, contains("attack.id=='tikbalang_lost_trail'"));
    expect(source, contains('match.isIkotIkotOnCooldown'));
    expect(source, contains('match.hasPaikotIkot'));
  });
}
