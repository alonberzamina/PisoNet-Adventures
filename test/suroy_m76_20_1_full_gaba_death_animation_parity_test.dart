import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.20.1 transient GABA requests normal defeat playback on mount', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_court_presentation_parity.dart',
    ).readAsStringSync();

    expect(court, contains('final bool defeatOnMount;'));
    expect(court, contains('defeatOnMount: true,'));
    expect(court, contains('Timer(const Duration(milliseconds: 1550)'));
  });

  test('M76.20.1 copied court forwards death playback into BeingBattleFigure', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(court, contains('defeated:being.isDefeated'));
    expect(court, contains('defeatOnMount: being.isDefeated,'));
    expect(court, contains('gabaManifestationInstanceIds.contains('));
  });

  test('M76.20.1 newly mounted defeat starts at frame zero', () {
    final art = File(
      'lib/features/suroy/pixel_parity/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(art, contains('this.defeatOnMount = false'));
    expect(
      art,
      contains('_defeatOnMountPending=widget.defeated && widget.defeatOnMount;'),
    );
    expect(
      art,
      contains(
        'if(widget.defeated && !widget.defeatOnMount)_defeatController.value=1;',
      ),
    );
    expect(art, contains('_defeatController.value=0;'));
    expect(art, contains('AccessibilityMotion.playOrComplete('));
  });

  test('M76.20.1 retains normal per-Being Dula defeat runtimes', () {
    final art = File(
      'lib/features/suroy/pixel_parity/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(art, contains('TiyanakAnimationState.defeat'));
    expect(art, contains('aswangAnimationContracts[AswangAnimationState.defeat]'));
    expect(art, contains('ProfessionalBeingMotion.defeat'));
    expect(art, contains('TikbalangAnimationState.defeat'));
    expect(art, contains('KapreAnimationState.defeat'));
    expect(art, contains('ManananggalAnimationState.defeat'));
  });

  test('M76.20.1 live GABA presentation remains activeEnemies', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(screen, contains('for (final enemy in _pveState.activeEnemies)'));
    expect(
      screen,
      isNot(contains(
        'for (final enemy in _pveState.enemies.values)\n'
        '                SuroyPixelCourtVisualBeing(',
      )),
    );
  });
}
