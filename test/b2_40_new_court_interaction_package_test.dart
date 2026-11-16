import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.40 Battle Tray shows ALLAN requirement orbs inside coins', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source, contains('allanCostForCoin'));
    expect(source, contains('const Color(0xFF54C7FF)'));
    expect(source, contains('children:List.generate(5,(orb)'));
    expect(source, contains(r"'${coin.name}\n×${coin.qty}'"));
  });

  test('B2.40 deployed Being uses contextual action ring', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source, contains('class _BeingActionRing'));
    expect(source, contains("_button(Icons.directions_run,'MOVE'"));
    expect(source, contains("_button(Icons.flash_on,'ATTACK'"));
    expect(source, contains("_button(Icons.info_outline,'DETAILS'"));
    expect(source, contains('onBeingLongPress:_openBeingActionRing'));
  });

  test('B2.40 movement and attack modes use legal Court highlighting', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source, contains('_legalMoveHexes()'));
    // B2.42.2+: legal Court highlighting replaces routine instruction banners.
    expect(source, isNot(contains('MOVE · CHOOSE A GLOWING EMPTY HEX')));
    expect(source, isNot(contains('ATTACK · TAP A GLOWING ENEMY')));
    expect(source, contains('class _HexStateGlowPainter'));
    expect(source, contains('onAttackTarget(being)'));
  });

  test('B2.40 occupied hex ownership glow and contained action figures are locked', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source, contains('ownerByLocal'));
    expect(source, contains("owner=='player_a'"));
    expect(source, contains('class _HexPolygonClipper'));
    expect(source, contains('ClipPath('));
    expect(source, contains('alignment:Alignment.bottomCenter'));
  });

  test('B2.40 HP bar is thin vertical and sits on figure back side', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    expect(source, contains('width: 5'));
    expect(source, contains('height: widget.size * .56'));
    expect(source, contains('left: _facesRight ? widget.size * .08 : null'));
    expect(source, contains('right: _facesRight ? null : widget.size * .08'));
    expect(source, contains('heightFactor: hpRatio'));
  });
}
