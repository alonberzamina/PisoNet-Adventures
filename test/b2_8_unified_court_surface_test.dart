import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.16.1 has no connector-strip or per-Zone platform architecture',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('biome-to-biome terrain bridges'),isFalse);
    expect(source.contains('if (!unifiedBody)'),isTrue);
    expect(source.contains('painter:_UnifiedCourtSurfacePainter('),isTrue);
    expect(source.contains('biomes:_biomes'),isTrue);
    expect(source.contains('final visualProfile=LaikaAmbientDirector.profileFor(courtDefinition)'),isTrue);
    expect(source.contains('final isDavao=visualProfile.family==CourtVisualFamily.davao'),isTrue);
  });
}
