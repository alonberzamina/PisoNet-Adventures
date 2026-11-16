import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.65.2 Davao foreground uses Siquijor anchor scales',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('_DavaoFrontAccentKind.volcanic=>(.22,.86,.25)'),isTrue);
    expect(source.contains('_DavaoFrontAccentKind.mossy=>(.25,.92,.25)'),isTrue);
    expect(source.contains('_DavaoFrontAccentKind.lake=>(.24,.90,.27)'),isTrue);
    expect(source.contains('top:b.bottom-b.height*.03'),isTrue);
    expect(source.contains('assets/biomes/siquijor/forest/accent_balete.png'),isTrue);
    expect(source.contains('assets/biomes/siquijor/village/accent_village.png'),isTrue);
  });

  test('B2.65.2 volcanic foreground includes animated geyser',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('class _DavaoGeyserAccent'),isTrue);
    expect(source.contains('Duration(seconds:6)'),isTrue);
    expect(source.contains('geyserPhase'),isTrue);
    expect(source.contains('final mineral=Paint()'),isTrue);
    expect(source.contains('final droplet=Paint()'),isTrue);
  });

  test('B2.65.2 keeps rejected Davao bitmap art excluded',(){
    expect(Directory('assets/biomes/davao').existsSync(),isFalse);
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('davaoShoulder'),isFalse);
  });
}
