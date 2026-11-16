import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76 wires Biringan through current Story registry pressure and fog access', () {
    final registry = File(
      'lib/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart',
    ).readAsStringSync();
    final pressure = File(
      'lib/features/suroy/objectives/domain/suroy_objective_pressure_catalog.dart',
    ).readAsStringSync();
    final access = File(
      'lib/features/suroy/domain/suroy_book1_story_access_registry.dart',
    ).readAsStringSync();

    expect(registry, contains('SuroyBook1EndgameBiringanProfile.objective'));
    expect(pressure, contains('SuroyBook1EndgameBiringanProfile.pressure'));
    expect(access, contains('book1.biringan.endgame_hold_ground'));
    expect(access, contains('SuroyBook1EndgameBiringanProfile.initialRevealHexes'));
  });
}
