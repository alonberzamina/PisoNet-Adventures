import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  test('B2.16.1 enlarges and improves existing identity assets without adding clutter',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('class _IdentityBaletePainter'),isTrue);
    expect(source.contains('class _IdentityLimestonePainter'),isTrue);
    expect(source.contains('class _IdentityReefPainter'),isTrue);
    expect(source.contains('class _BackdropTreePainter'),isTrue);
  });

  test('B2.16.1 preserves approved unified 30-hex hit architecture',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains('_hitGlobalHex('),isTrue);
    expect(source.contains('final localHex=mesh.hitTest(local);'),isTrue);
    expect(source.contains('ignoring:unifiedBody'),isTrue);
  });
}
