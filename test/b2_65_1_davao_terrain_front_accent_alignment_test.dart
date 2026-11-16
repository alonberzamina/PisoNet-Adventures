import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.65.1 unified terrain painter is registry-biome driven',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('required this.biomes'),isTrue);
    expect(source.contains('final List<_BiomeKind> biomes'),isTrue);
    expect(source.contains('biomes:_biomes'),isTrue);
    expect(source.contains('_terrainColor(0)'),isTrue);
    expect(source.contains('_terrainColor(4)'),isTrue);
    expect(source.contains('_transitionColor(3)'),isTrue);
  });

  test('B2.65.1 volcanic foreground excludes normal clearing grass',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('assets/biomes/siquijor/clearing/foreground_grass.png'),isFalse);
    expect(source.contains('_DavaoFrontAccentKind.volcanic'),isTrue);
    expect(source.contains('final rock=Paint()'),isTrue);
    expect(source.contains('final tuft=Paint()'),isTrue);
  });

  test('B2.65.1 mountain lake has prominent freshwater foreground',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('_DavaoFrontAccentKind.lake=>(.24,.90,.27)'),isTrue);
    expect(source.contains("Color(0xFF3D8790).withValues(alpha:.18)"),isTrue);
    expect(source.contains('for(var i=0;i<4;i++)'),isTrue);
    expect(source.contains("<double>[.09,.13,.17,.21,.76,.80,.84,.88,.92]"),isTrue);
  });
}
