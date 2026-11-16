import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.19.2 applies 50 percent desaturation to GABA creature layer only', () {
    final art = File(
      'lib/features/suroy/pixel_parity/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(art, contains('colorFilter: widget.gabaManifestation'));
    expect(art, contains('0.6063, 0.3576, 0.0361'));
    expect(art, contains('0.1063, 0.8576, 0.0361'));
    expect(art, contains('0.1063, 0.3576, 0.5361'));
  });

  test('M76.19.2 uses purple aura with red highlights at 50 percent intensity', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(court, contains('Color(0xFF6E238F).withValues(alpha: .78)'));
    expect(court, contains('Color(0xFFE03850).withValues(alpha: .72)'));
    expect(court, contains('Color(0xB04A126F)'));
    expect(court, isNot(contains('Color(0xFF7D3DB8).withValues(alpha: .50)')));
  });

  test('M76.19.2 keeps GABA marker and wrong shadow', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(court, contains("key: const Key('suroy_gaba_marker')"));
    expect(court, contains('_GabaWrongShadowPainter()'));
  });
}
