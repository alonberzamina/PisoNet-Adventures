import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.64.1 restores modular Davao front biome accents',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('assets/biomes/siquijor/village/accent_village.png'),isTrue);
    expect(source.contains('assets/biomes/siquijor/forest/accent_balete.png'),isTrue);
    expect(source.contains('assets/biomes/siquijor/clearing/foreground_grass.png'),isFalse);
    expect(source.contains('enum _DavaoFrontAccentKind { volcanic, mossy, lake }'),isTrue);
    expect(source.contains('davaoFrontAccent(b,_DavaoFrontAccentKind.volcanic)'),isTrue);
    expect(source.contains('davaoFrontAccent(b,_DavaoFrontAccentKind.mossy)'),isTrue);
    expect(source.contains('davaoFrontAccent(b,_DavaoFrontAccentKind.lake)'),isTrue);
  });

  test('B2.64.1 keeps generated Davao landscape art excluded',(){
    expect(Directory('assets/biomes/davao').existsSync(),isFalse);
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('davaoShoulder'),isFalse);
    expect(source.contains('accent_mountain_lake.png'),isFalse);
  });

  test('B2.64.1 forwards Zone index for distinct mossy forest treatment',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('zoneIndex:index'),isTrue);
    expect(source.contains('if(zoneIndex==4)'),isTrue);
  });
}
