import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('zone labels remain terrain anchored and biome specific', () {
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('top:84,left:0,right:0'), isTrue);
    expect(source.contains('IgnorePointer('), isTrue);
    expect(source.contains('WATER / OCEAN'), isTrue);
    expect(source.contains('static Color _zoneAccent'), isTrue);
    expect(source.contains("const Color(0xFFC38A43)"), isTrue);
    expect(source.contains("const Color(0xFF72B85B)"), isTrue);
    expect(source.contains("const Color(0xFFD0B84E)"), isTrue);
    expect(source.contains("const Color(0xFF67BFC3)"), isTrue);
    expect(source.contains("const Color(0xFF62B8E8)"), isTrue);
  });

  test('zone labels remain attached to connected zones',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('class _ConnectedZone'),isTrue);
    expect(source.contains('label:_labels[i]'),isTrue);
    expect(source.contains('biome:_biomes[i]'),isTrue);
  });
}
