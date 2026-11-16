import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.21 derives GABA facing from projected Kapre position', () {
    final source = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_court_presentation_parity.dart',
    ).readAsStringSync();

    expect(source, contains('bool? _gabaFacingTowardKapre('));
    expect(source, contains("!being.gabaManifestation && being.beingId == 'kapre'"));
    expect(source, contains('final gabaX = geometry.centers[gabaHex].dx;'));
    expect(source, contains('final kapreX = geometry.centers[kapreHex].dx;'));
    expect(source, contains('return gabaX < kapreX;'));
  });

  test('M76.21 recalculates facing from effective current hexes', () {
    final source = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_court_presentation_parity.dart',
    ).readAsStringSync();

    expect(
      source,
      contains(
        '_visualHexOverrides[being.instanceId] ?? being.hex',
      ),
    );
    expect(source, contains('Map<String, bool> get _facesRightOverrideByInstance'));
  });

  test('M76.21 defeated GABA preserves its final Kapre-facing direction', () {
    final source = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_court_presentation_parity.dart',
    ).readAsStringSync();

    expect(
      source,
      contains(
        'facesRightOverride:\n'
        '              _gabaFacingTowardKapre(oldVisual, oldWidget.beings),',
      ),
    );
    expect(source, contains('defeatOnMount: true,'));
  });

  test('M76.21 reuses normal Dula left/right renderer', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final art = File(
      'lib/features/suroy/pixel_parity/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(court, contains('facesRightOverrideByInstance'));
    expect(court, contains('facesRightOverride:'));
    expect(
      art,
      contains(
        "widget.facesRightOverride ?? widget.ownerId == 'player_a'",
      ),
    );
  });

  test('M76.21 keeps live GABA presentation on activeEnemies', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('for (final enemy in _pveState.activeEnemies)'));
    expect(
      source,
      isNot(contains(
        'for (final enemy in _pveState.enemies.values)\n'
        '                SuroyPixelCourtVisualBeing(',
      )),
    );
  });
}
