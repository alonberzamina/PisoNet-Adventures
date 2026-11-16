import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.16.1 Siquijor biome accents exist', () {
    const accents = [
      'assets/biomes/siquijor/village/accent_village.png',
      'assets/biomes/siquijor/forest/accent_balete.png',
      'assets/biomes/siquijor/clearing/accent_healing_herbs.png',
      'assets/biomes/siquijor/coast/accent_limestone_shore.png',
      'assets/biomes/siquijor/water/accent_reef.png',
    ];
    for (final asset in accents) {
      expect(File(asset).existsSync(), isTrue, reason: asset);
    }
  });

  test('B2.16.1 removes flat background-strip assets from composition', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    for (final forbidden in [
      'background_forest.png',
      'background_village.png',
      'background_clearing.png',
      'background_coast.png',
      'background_water.png',
    ]) {
      expect(source.contains(forbidden), isFalse, reason: forbidden);
    }
  });

  test('B2.16.1 water accent remains tree-free', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    final start = source.indexOf('case _BiomeKind.water:');
    final end = source.indexOf(
      'return Stack(clipBehavior:Clip.none,children:children);',
      start,
    );
    final water = source.substring(start, end);

    for (final forbidden in ['/tree','/palm','/coconut','/broadleaf','bamboo']) {
      expect(water.contains(forbidden), isFalse, reason: forbidden);
    }
  });
}
