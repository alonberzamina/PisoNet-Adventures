import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.16.6.5 Dula combat topology is isolated to Suroy parity layer', () {
    final legacy = File(
      'lib/features/suroy/pve/domain/suroy_pve_combat_runtime.dart',
    ).readAsStringSync();
    final parity = File(
      'lib/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart',
    ).readAsStringSync();
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(legacy, contains('final ar = a ~/ 3;'));
    expect(legacy, isNot(contains('final zoneA = a ~/ 6;')));

    expect(parity, contains('class SuroyDulaPveCombatRules'));
    expect(parity, contains('final zoneA = a ~/ 6;'));

    expect(screen, contains('_activePveCombatRules'));
    expect(screen, contains('const SuroyDulaPveCombatRules()'));
    expect(screen, contains('_activeTikbalangSkillRuntime.useSipa'));
    expect(screen, contains('_activeDuwendeSkillRuntime.usePitikBato'));
    expect(screen, contains('_activeSirenaSkillRuntime.useLuringSong'));

    expect(screen, isNot(contains('features/dula/')));
    expect(parity, isNot(contains('features/dula/')));
  });
}
