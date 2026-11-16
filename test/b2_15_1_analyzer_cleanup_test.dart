import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.16.1 removes B2.15 unnecessary casts',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('(data[0] as double)'),isFalse);
    expect(source.contains('(data[1] as double)'),isFalse);
    expect(source.contains('(data[2] as double)'),isFalse);
    expect(source.contains('s.width*data[0]'),isTrue);
  });

  test('B2.16.1 preserves approved unified hit architecture',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('_hitGlobalHex('),isTrue);
    expect(source.contains('final localHex=mesh.hitTest(local);'),isTrue);
    expect(source.contains('ignoring:unifiedBody'),isTrue);
  });
}
