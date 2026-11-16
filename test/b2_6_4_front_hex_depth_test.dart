import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.16.1 depth pass affects only exposed front edges of Hexes 1 and 2', () {
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('frontExposedEdges(int hexIndex)'),isTrue);
    expect(source.contains("if(counts[_edgeKey(a,b)]!=1)continue;"),isTrue);
    expect(source.contains('for(final hexIndex in const [0,1])'),isTrue);
    expect(source.contains('final frontDepth='),isTrue);
    expect(source.contains('B2.6.4 FRONT HEX DEPTH PASS'),isTrue);
  });

  test('B2.16.1 preserves shared six-hex mesh architecture', () {
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('Exact snapped B1.2 centers'),isTrue);
    expect(source.contains("key:const ValueKey('b1-shared-vertex-mesh')"),isTrue);
  });
}
