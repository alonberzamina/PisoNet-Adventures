import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M74 wires Davao through existing Story registry and pressure catalog', () {
    final registry = File(
      'lib/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart',
    ).readAsStringSync();
    final pressure = File(
      'lib/features/suroy/objectives/domain/suroy_objective_pressure_catalog.dart',
    ).readAsStringSync();

    expect(registry, contains('SuroyBook1EndgameDavaoProfile.objective'));
    expect(registry, contains('SuroyBook1EndgameDavaoProfile.storyNodeId'));
    expect(pressure, contains('SuroyBook1EndgameDavaoProfile.pressure'));
  });
}
