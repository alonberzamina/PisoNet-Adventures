import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('B2.66 adds an eight-second code-painted jumping fish cycle',(){
    expect(source.contains('class _SiquijorJumpingFishAccent'),isTrue);
    expect(source.contains('class _SiquijorJumpingFishPainter'),isTrue);
    expect(source.contains('duration:const Duration(seconds:8)'),isTrue);
    expect(source.contains('math.sin(math.pi*t)'),isTrue);
    expect(source.contains('void _splash(Canvas c,Size s,Offset center,double t)'),isTrue);
  });

  test('B2.66 fish is isolated to the Siquijor water foreground',(){
    expect('siquijorJumpingFish(b)'.allMatches(source).length,1);
    final waterBranch=source.substring(
      source.indexOf('case _BiomeKind.water:'),
      source.indexOf('enum _DavaoFrontAccentKind'),
    );
    expect(waterBranch.indexOf('siquijorJumpingFish(b)'),
        greaterThan(waterBranch.indexOf('] : [')));
    expect(waterBranch.indexOf('siquijorJumpingFish(b)'),
        greaterThan(waterBranch.indexOf('accent_reef.png')));
    expect(waterBranch.indexOf('siquijorJumpingFish(b)'),
        greaterThan(waterBranch.indexOf('_DavaoFrontAccentKind.lake')));
  });

  test('B2.66 introduces no generated Davao biome assets',(){
    expect(Directory('assets/biomes/davao').existsSync(),isFalse);
    expect(source.contains('davaoShoulder'),isFalse);
  });
}

