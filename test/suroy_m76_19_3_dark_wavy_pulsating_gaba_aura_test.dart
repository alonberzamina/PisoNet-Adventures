import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.19.3 replaces circular GABA glow with wavy pulsating aura painter', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(court, contains('_GabaCorruptionAura(size: size)'));
    expect(court, contains('class _GabaCorruptionAura extends StatefulWidget'));
    expect(court, contains('class _GabaCorruptionAuraPainter extends CustomPainter'));
    expect(court, contains('duration: const Duration(milliseconds: 2200)'));
    expect(court, contains('math.sin(a * 5 + phase)'));
    expect(court, contains('math.sin(a * 8 - phase * 1.35)'));
  });

  test('M76.19.3 uses darker purple with red highlights', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(court, contains('Color(0xB04A126F)'));
    expect(court, contains('Color(0x9930164C)'));
    expect(court, contains('Color(0xFF6E238F).withValues(alpha: .78)'));
    expect(court, contains('Color(0xFFE03850).withValues(alpha: .72)'));
    expect(court, isNot(contains('Color(0xFF7D3DB8).withValues(alpha: .50)')));
  });

  test('M76.19.3 preserves GABA marker and wrong shadow', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(court, contains("key: const Key('suroy_gaba_marker')"));
    expect(court, contains('_GabaWrongShadowPainter()'));
  });
}
