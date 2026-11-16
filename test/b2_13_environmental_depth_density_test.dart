import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.16.1 adds pointer-transparent background and midground depth layers',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('class _CourtBackgroundDepthLayer'),isTrue);
    expect(source.contains('class _CourtMidgroundDensityLayer'),isTrue);
    expect(RegExp(
      r'const Positioned\([\s\S]{0,180}child:IgnorePointer\([\s\S]{0,100}child:_CourtBackgroundDepthLayer\(\)',
    ).hasMatch(source),isTrue);
    expect(RegExp(
      r'const Positioned\([\s\S]{0,180}child:IgnorePointer\([\s\S]{0,100}child:_CourtMidgroundDensityLayer\(\)',
    ).hasMatch(source),isTrue);
    expect(source.contains('Water/Ocean background remains open'),isTrue);
  });

  test('B2.16.1 preserves unified 30-hex polygon hit detection',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('_hitGlobalHex('),isTrue);
    expect(source.contains('final localHex=mesh.hitTest(local);'),isTrue);
    expect(source.contains('ignoring:unifiedBody'),isTrue);
  });
}
