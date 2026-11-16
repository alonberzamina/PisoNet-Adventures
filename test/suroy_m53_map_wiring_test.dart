import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M53 Story Court wires Sirena skills, Water Travel and terrain display', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('SuroySirenaSkillState _sirenaSkillState'));
    expect(source, contains('_activeSirenaSkillRuntime.useBuntotHampas'));
    expect(source, contains('_activeSirenaSkillRuntime.useFlashFlood'));
    expect(source, contains('_activeSirenaSkillRuntime.useLuringSong'));
    expect(source, contains('validateWaterTravel'));
    expect(
      source,
      contains('SuroyCrossBeingInteractionRuntime().resolvePagaspasTerrain'),
    );
    expect(source, contains('terrain.flashFloodDispersed'));
    expect(source, contains("Key('m53_flash_flood')"));
    expect(source, contains("Key('m53_luring_song')"));
    expect(source, contains("Key('m53_flash_flood_hex_overlay')"));
  });
}
