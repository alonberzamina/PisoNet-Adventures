import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.64 excludes rejected generated Davao landscape assets',(){
    expect(Directory('assets/biomes/davao').existsSync(),isFalse);
    final pubspec=File('pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('assets/biomes/davao/'),isFalse);
  });

  test('B2.64 excludes landscape-card and shoulder-strip renderers',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('davaoShoulder'),isFalse);
    expect(source.contains('accent_foothill_village.png'),isFalse);
    expect(source.contains('accent_tropical_rainforest.png'),isFalse);
    expect(source.contains('accent_volcanic_clearing.png'),isFalse);
    expect(source.contains('accent_mossy_highland_forest.png'),isFalse);
    expect(source.contains('accent_mountain_lake.png'),isFalse);
  });

  test('B2.64 keeps Davao inside established modular Court styling',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('class _BiomeAssetLayer'),isTrue);
    expect(source.contains('isDavao ? ['),isTrue);
    expect(source.contains('assets/biomes/siquijor/village/house_1.png'),isTrue);
    expect(source.contains('assets/biomes/siquijor/forest/broadleaf_1.png'),isTrue);
    expect(source.contains('assets/biomes/clearing/grass_1.png'),isTrue);
    expect(source.contains('assets/biomes/water/reed.png'),isTrue);
    expect(source.contains('class _DavaoIdentityLayer'),isTrue);
  });
}
