import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main(){
  test('B2.16.1 adds pointer-transparent biome identity cues',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('class _SiquijorIdentityLayer'),isTrue);
    expect(source.contains('class _IdentityFencePainter'),isTrue);
    expect(source.contains('class _IdentityBaletePainter'),isTrue);
    expect(source.contains('class _IdentityLimestonePainter'),isTrue);
    expect(source.contains('class _IdentityReefPainter'),isTrue);
    expect(source.contains('Water/Ocean: shallow reef/coral cue only — zero trees.'),isTrue);
  });
  test('B2.16.1 preserves unified 30-hex hit detection',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('_hitGlobalHex('),isTrue);
    expect(source.contains('final localHex=mesh.hitTest(local);'),isTrue);
    expect(source.contains('ignoring:unifiedBody'),isTrue);
  });
}
