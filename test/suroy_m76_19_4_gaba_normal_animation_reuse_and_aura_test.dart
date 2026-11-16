import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.19.4 routes GABA into the existing normal Being animation inputs', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(screen, contains('_normalAttackAnimationIdForGaba'));
    expect(screen, contains("'duwende' => 'duwende_stone_toss'"));
    expect(screen, contains("'aswang' => 'aswang_claw'"));
    expect(screen, contains("'tiyanak' => 'tiyanak_kagat'"));
    expect(screen, contains("'tikbalang' => 'tikbalang_wild_kick'"));
    expect(screen, contains("'sirena' => 'sirena_claw'"));
    expect(screen, contains("'kapre' => 'kapre_heavy_strike'"));

    expect(screen, contains('_gabaAttackPulseById[enemy.runtimeId] ?? 0'));
    expect(screen, contains('recoilPulse: enemy.maxHp - enemy.hp'));
    expect(screen, contains('_gabaMoveSerialById[enemy.runtimeId] ?? 0'));
    expect(screen, contains('_gabaMoveFromHexById[enemy.runtimeId]'));
  });

  test('M76.21.3 live GABA rendering uses activeEnemies plus current fog sight', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(screen, contains('for (final enemy in _pveState.activeEnemies)'));
    expect(
      screen,
      contains(
        'for (final enemy in _pveState.activeEnemies)\n'
        '                if (visible.contains(enemy.hex))',
      ),
    );
  });

  test('M76.19.4 copied court reuses the existing move visual instead of new GABA animation code', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_court_presentation_parity.dart',
    ).readAsStringSync();

    expect(court, contains('final int moveSerial;'));
    expect(court, contains('final int? moveFromHex;'));
    expect(court, contains('_B258MoveVisual('));
    expect(court, contains('Timer(const Duration(milliseconds: 700)'));
  });

  test('M76.19.4 aura is larger and materially stronger at gameplay scale', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(court, contains('left: -size * .20'));
    expect(court, contains('top: -size * .18'));
    expect(court, contains('final pulse = .90 + .20'));
    expect(court, contains('Color(0xB04A126F)'));
    expect(court, contains('Color(0xFF6E238F).withValues(alpha: .78)'));
    expect(court, contains('Color(0xFFE03850).withValues(alpha: .72)'));
  });

  test('M76.19.4 does not define a separate GABA animation asset pipeline', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(screen, isNot(contains('gaba_animation_atlas')));
    expect(screen, isNot(contains('GabaAnimationRuntime')));
    expect(court, isNot(contains('gaba_animation_atlas')));
    expect(court, isNot(contains('GabaAnimationRuntime')));
  });
}
