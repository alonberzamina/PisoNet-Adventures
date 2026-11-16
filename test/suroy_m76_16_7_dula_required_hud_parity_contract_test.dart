import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.16.7 replaces Dula match-center chrome with Suroy objective center', () {
    final hud = File(
      'lib/features/suroy/pixel_parity/presentation/dula_combat_hud_parity.dart',
    ).readAsStringSync();
    final copiedDula = File(
      'lib/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(copiedDula, contains('final Widget? centerOverride;'));
    expect(copiedDula, contains('child:centerOverride ?? Row('));
    expect(hud, contains('class _SuroyObjectiveCenterHud'));
    expect(hud, contains("Key('m76_16_7_center_objective_status')"));
    expect(hud, contains("Key('m76_16_7_center_objective_action')"));
    expect(hud, isNot(contains("Key('m76_16_4_pixel_objective')")));
  });

  test('M76.16.7 keeps full TURN MOVE ATTACK orb track visible', () {
    final hud = File(
      'lib/features/suroy/pixel_parity/presentation/dula_combat_hud_parity.dart',
    ).readAsStringSync();

    expect(hud, contains('widget.actionsRemaining.clamp(0, 5)'));
    expect(hud, contains('widget.actionsRemaining.clamp(0, 5)'));
    expect(hud, contains('actions: _actions'));
    expect(hud, contains('maxActions: 5'));
    expect(hud, contains('showTurnOrbs: true'));
  });

  test('M76.16.7 routine successful movement stays silent in Nanai', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(screen, isNot(contains("'SIRENA - WATER TRAVEL: '")));
    expect(screen, isNot(contains(r"'${selectedBeing.kind.name.toUpperCase()} moved '")));
    expect(screen, contains('Do not open Nanai for routine motion.'));
  });

  test('M76.16.7 remains isolated from live Dula', () {
    for (final path in <String>[
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
      'lib/features/suroy/pixel_parity/presentation/dula_combat_hud_parity.dart',
      'lib/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart',
    ]) {
      final source = File(path).readAsStringSync();
      expect(source, isNot(contains("import '../dula/")));
      expect(source, isNot(contains('features/dula/')));
    }
  });
}
