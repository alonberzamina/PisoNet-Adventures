import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('legacy regression tests do not depend on milestone title strings',(){
    final dir=Directory('test');
    for(final entity in dir.listSync()){
      if(entity is! File || !entity.path.endsWith('.dart'))continue;
      if(entity.path.endsWith('b2_16_1_stable_regression_tests_test.dart'))continue;

      final source=entity.readAsStringSync();
      expect(
        RegExp(r"expect\(source\.contains\('B2\.[^']*·").hasMatch(source),
        isFalse,
        reason:'${entity.path} still couples feature regression to a milestone title',
      );
    }
  });

  test('B2.16.1 preserves gameplay shell and unified polygon hit detection',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('class _GameplayStatusBar'),isTrue);
    expect(source.contains('_hitGlobalHex('),isTrue);
    expect(source.contains('final localHex=mesh.hitTest(local);'),isTrue);
    expect(source.contains('ignoring:unifiedBody'),isTrue);
  });
}
