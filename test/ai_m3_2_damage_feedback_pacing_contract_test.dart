import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AI-M3.2 keeps a readable human-like action cadence', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source, contains('Duration(milliseconds:1200)'));
    expect(source, contains('Duration(milliseconds:750)'));
  });

  test('AI-M3.2 routes AI damage through Court floating feedback', () {
    final court = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final executor = File(
      'lib/features/dula/ai/dula_ai_action_executor.dart',
    ).readAsStringSync();

    expect(executor, contains('damageByInstanceId'));
    expect(executor, contains('heartLossPlayerIds'));
    expect(court, contains('_floatingDamageByInstance[entry.key]=entry.value'));
    expect(court, contains('_recoilPulseByInstance[entry.key]'));
    expect(court, contains('_beingHexByInstance.remove(id)'));
  });
}
