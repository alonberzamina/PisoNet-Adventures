import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.16.1 adds pointer-transparent Court-wide transition artwork',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('class _CourtTransitionArtLayer'),isTrue);
    expect(RegExp(
      r'const Positioned\([\s\S]{0,180}child:IgnorePointer\([\s\S]{0,100}child:_CourtTransitionArtLayer\(\)',
    ).hasMatch(source),isTrue);
    expect(source.contains('Village → Forest:'),isTrue);
    expect(source.contains('Forest → Clearing:'),isTrue);
    expect(source.contains('Clearing → Coast:'),isTrue);
    expect(source.contains('Coast → Water:'),isTrue);
  });

  test('B2.16.1 preserves unified 30-hex hit detection',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('_hitGlobalHex('),isTrue);
    expect(source.contains('for(var zoneIndex=4;zoneIndex>=0;zoneIndex--)'),isTrue);
    expect(source.contains('final localHex=mesh.hitTest(local);'),isTrue);
    expect(source.contains('ignoring:unifiedBody'),isTrue);
  });
}
