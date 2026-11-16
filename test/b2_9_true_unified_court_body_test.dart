import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.16.1 connected zones delegate visible body to parent Court',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('this.unifiedBody=false'),isTrue);
    expect(source.contains('required this.unifiedBody'),isTrue);
    expect(source.contains('if (!unifiedBody)'),isTrue);
    expect(source.contains('unifiedBody:true'),isTrue);
  });
}
