import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.55 zoom lock preserves horizontal biome navigation', () {
    final src = File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(src.contains('panEnabled:true'), isTrue);
    expect(src.contains('panAxis:_manualCameraLocked ? PanAxis.horizontal : PanAxis.free'), isTrue);
    expect(src.contains('scaleEnabled:!_manualCameraLocked'), isTrue);
    expect(src.contains("tooltip:cameraLocked?'Unlock zoom':'Lock zoom'"), isTrue);
  });
}
