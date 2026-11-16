import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.16.3 restores the approved pixel-matched Suroy endgame fork', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      screen,
      contains(
        "import '../pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart'",
      ),
    );
    expect(screen, contains('child: SuroyTiyanakDefeatImpact('));
    expect(screen, contains('child: SuroyPixelCombatHud('));
    expect(screen, contains('return SuroyPixelCourt('));
    expect(screen, contains('SuroyPixelCourtVisualBeing('));
    expect(screen, contains('mapAsset: _definition.assetPath'));
    expect(screen, contains('SuroyFogOfWarOverlay('));
    expect(screen, contains('terrainVeil: true'));
    expect(screen, isNot(contains("features/dula/")));
    expect(screen, isNot(contains("../dula/")));
  });

  test('M76.16.3 frozen pixel fork never imports the live Dula feature', () {
    final root = Directory('lib/features/suroy/pixel_parity');
    expect(root.existsSync(), isTrue);

    final violations = <String>[];
    for (final file in root
        .listSync(recursive: true)
        .whereType<File>()
        .where((entry) => entry.path.endsWith('.dart'))) {
      final source = file.readAsStringSync();
      if (source.contains('features/dula/') ||
          RegExp(r'''import\s+['"][^'"]*(?:\.\./)+dula/''').hasMatch(source) ||
          source.contains('ApprovedDula') ||
          source.contains('DulaCourtVisualBeing') ||
          source.contains('DulaParityCourtControls') ||
          source.contains('ApprovedCourt3x10')) {
        violations.add(file.path);
      }
    }

    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('M76.16.3 keeps the proven viewport geometry and normal zoom limit with temporary cinematic zoom', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/dula_court_presentation_parity.dart',
    ).readAsStringSync();

    for (final fragment in <String>[
      'const courtHeight=430.0;',
      'const courtWidth=1028.0;',
      'final scale=verticalScale',
      'alignment:Alignment.topLeft',
      'panAxis:_manualCameraLocked ? PanAxis.horizontal : PanAxis.free',
      'scaleEnabled:!_manualCameraLocked',
      'minScale:1.0',
      'maxScale:math.max(1.8, _panOrigin == null ? 1.8 : _panZoom)',
      '_SeamlessSiquijorCourt(',
    ]) {
      expect(court, contains(fragment), reason: fragment);
    }
  });
}
