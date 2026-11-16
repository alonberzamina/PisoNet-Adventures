import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.16.1 strict biome asset isolation', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    String branch(String start, String end) {
      final a = source.indexOf(start);
      final b = source.indexOf(end, a + start.length);
      expect(a, greaterThanOrEqualTo(0));
      expect(b, greaterThan(a));
      return source.substring(a, b);
    }

    final clearing = branch('case _BiomeKind.clearing:', 'case _BiomeKind.coast:');
    final coast = branch('case _BiomeKind.coast:', 'case _BiomeKind.water:');

    final waterStart = source.indexOf('case _BiomeKind.water:');
    final waterEnd = source.indexOf(
      'return Stack(clipBehavior:Clip.none,children:children);',
      waterStart,
    );
    final water = source.substring(waterStart, waterEnd);

    for (final forbidden in [
      'assets/forest/',
      'assets/biomes/siquijor/forest/',
      'assets/biomes/coast/',
      'assets/biomes/siquijor/coast/',
      'assets/biomes/water/',
      'assets/biomes/siquijor/water/',
      'assets/biomes/village/',
    ]) {
      expect(clearing.contains(forbidden), isFalse, reason: 'clearing: $forbidden');
    }

    for (final forbidden in [
      'assets/forest/',
      'assets/biomes/siquijor/forest/',
      'assets/biomes/clearing/',
      'assets/biomes/siquijor/clearing/',
      'assets/biomes/water/',
      'assets/biomes/siquijor/water/',
      'assets/biomes/village/',
    ]) {
      expect(coast.contains(forbidden), isFalse, reason: 'coast: $forbidden');
    }

    for (final forbidden in [
      '/tree',
      '/palm',
      '/coconut',
      '/broadleaf',
      '/bamboo',
      'assets/forest/',
      'assets/biomes/coast/',
      'assets/biomes/siquijor/coast/',
      'assets/biomes/clearing/',
      'assets/biomes/siquijor/clearing/',
      'assets/biomes/village/',
      'assets/biomes/siquijor/village/',
    ]) {
      expect(water.contains(forbidden), isFalse, reason: 'water: $forbidden');
    }

    expect(
      source.contains('Scenery uses the EXTRA terrain around the grid.'),
      isFalse,
    );
  });
}
