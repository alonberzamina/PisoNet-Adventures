import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.16.1 uses organic overlapping biome fields and irregular cliff',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('B2.10: one organic Siquijor body'),isTrue);
    expect(source.contains('Path _surface(Size s)'),isTrue);
    expect(source.contains('Path _cliff(Size s)'),isTrue);
    expect(source.contains('void _blob('),isTrue);
    expect(source.contains('No vertical boundary is used.'),isTrue);
    expect(source.contains('One natural cliff for the entire Court.'),isTrue);
  });
}
