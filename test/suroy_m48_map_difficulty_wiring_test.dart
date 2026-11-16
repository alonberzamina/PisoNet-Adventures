import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M48 Story Court applies difficulty to combat, Nakaugat, objectives and pressure', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('this.encounterDifficulty = SuroyEncounterDifficulty.normal'),
    );
    expect(source, contains('final SuroyEncounterCombatModifiers? encounterModifiers'));
    expect(source, contains('_activeCombatModifiers.applyToObjective'));
    expect(source, contains('_activeCombatModifiers.applyToPressure'));
    expect(
      source,
      contains('damagePercent: _activeCombatModifiers.gabaDamagePercent'),
    );
    expect(
      source,
      contains('healPerRound: _activeCombatModifiers.nakaugatHealPerRound'),
    );
  });
}
