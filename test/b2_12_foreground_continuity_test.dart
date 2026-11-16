import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.16.1 adds continuous foreground transition ribbons',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('class _ForegroundRibbonPainter'),isTrue);
    expect(source.contains('Village ↔ Forest:'),isTrue);
    expect(source.contains('Forest ↔ Clearing:'),isTrue);
    expect(source.contains('Clearing ↔ Coast:'),isTrue);
    expect(source.contains('Coast → Water: wet shoreline'),isTrue);
    expect(source.contains('mode:3'),isTrue);
  });

  test('B2.16.1 preserves the approved unified polygon hit system',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('_hitGlobalHex('),isTrue);
    expect(source.contains('ignoring:unifiedBody'),isTrue);
    expect(RegExp(
      r'child:IgnorePointer\([\s\S]{0,100}child:CustomPaint\([\s\S]{0,100}painter:_UnifiedCourtSurfacePainter\(',
    ).hasMatch(source),isTrue);
    expect(source.contains('final localHex=mesh.hitTest(local);'),isTrue);
  });
}
