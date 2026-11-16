import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.16.1 keeps one unified Court body and exact playable meshes',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('class _UnifiedCourtSurfacePainter'),isTrue);
    expect(source.contains('unifiedBody:true'),isTrue);
    expect(source.contains("key:const ValueKey('b1-shared-vertex-mesh')"),isTrue);
    expect(source.contains('for(final hexIndex in const [0,1])'),isTrue);
  });
}
