import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main(){
  test('B2.16.1 uses one Court-level exact polygon hit resolver',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('_hitGlobalHex('),isTrue);
    expect(source.contains('for(var zoneIndex=4;zoneIndex>=0;zoneIndex--)'),isTrue);
    expect(source.contains('final localHex=mesh.hitTest(local);'),isTrue);
    expect(source.contains('zoneIndex*6+localHex'),isTrue);
    expect(source.contains('ignoring:unifiedBody'),isTrue);
  });
}
